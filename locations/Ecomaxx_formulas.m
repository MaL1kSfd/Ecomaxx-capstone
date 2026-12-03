function M = me2_water_models(runDemo)
%ME2_WATER_MODELS ME2 Water & Lifecycle Models - capstone handoff for SE1/SE2.
%
%   M = me2_water_models()       returns model struct M (no printing).
%   me2_water_models()           with no output: runs the demonstration.
%   M = me2_water_models(true)   returns M and runs the demonstration.
%
%   Volumes are litres (L), flow rates L/min, times minutes, and masses kg
%   unless a variable name ends in _g.
%
%   DIRECT household water and LIFECYCLE (virtual) water remain separate.
%   Only DIRECT water feeds the Low / Moderate / High tier score.
%
%   Main entry points:
%     M.shower(p), M.dishwashing(p), M.cooking(p)
%     M.foodprep(p), M.hotdrink(p), M.daily(plan)
%     M.classify(totalL), M.feedback(dailyResult), M.lifecycle(meal)
%
%   Use M.scenario.low, M.scenario.typical, or M.scenario.high as presets.
%   Any parameter omitted from an activity struct uses M.defaults.

    if nargin < 1
        runDemo = (nargout == 0);
    end

    C = me2_constants();
    M.const = C;
    M.defaults = me2_defaults(C);
    M.scenario = me2_scenarios(C);
    M.tiers = me2_tiers(C);
    M.recs = me2_recommendations();
    M.lifecycleTable = me2_lifecycle_table();

    M.shower = @(p) calc_shower(p, M.defaults.shower);
    M.dishwashing = @(p) calc_dishwashing(p, M.defaults.dishwashing);
    M.cooking = @(p) calc_cooking(p, M.defaults.cooking);
    M.foodprep = @(p) calc_foodprep(p, M.defaults.foodprep);
    M.hotdrink = @(p) calc_hotdrink(p, M.defaults.hotdrink);
    M.classify = @(totalL) classify_total(totalL, M.tiers);
    M.lifecycle = @(meal) calc_lifecycle(meal, M.lifecycleTable);
    M.daily = @(plan) calc_daily(plan, M);
    M.feedback = @(dailyResult) get_feedback(dailyResult, M);

    if runDemo
        me2_demo(M);
    end
    if nargout == 0
        clear M;
    end
end

%% 1. CONSTANTS
function C = me2_constants()
    C.L_per_USgal = 3.785411784;

    % Showering
    C.shower_flow_efficient_Lmin = 7.6;
    C.shower_flow_average_Lmin = 7.9;
    C.shower_flow_max_Lmin = 9.5;
    C.shower_dur_low_min = 5;
    C.shower_dur_avg_min = 7.8;
    C.shower_dur_high_min = 15;

    % Kitchen taps
    C.tap_flow_open_Lmin = 9.5;
    C.tap_flow_inuse_Lmin = 3.8;

    % Dishwashing (12 place settings per session)
    C.dish_place_settings_ref = 12;
    C.dish_bonn_mean_L = 103;
    C.dish_t_running_min = 15;
    C.dish_t_tapoff_open_min = 4;
    C.sink_capacity_L = 30;
    C.basin_fill_fraction = 0.5;

    % Cooking
    C.pasta_water_Lper_kg = 10;
    C.pasta_serving_g = 85;
    C.rice_serving_g = 75;
    C.rice_cup_dry_g = 185;
    C.rice_cup_L = 0.25;
    C.rice_ratio_absorb = 2.0;
    C.pot_fill_pasta_L = 3.0;
    C.pot_fill_rice_L = 2.0;
    C.pot_fill_boiled_L = 2.5;
    C.boiled_cover_L = 1.0;

    % Food preparation
    C.prep_t_continuous_min = 5;
    C.prep_t_intermittent_min = 1.5;
    C.prep_basin_L = 5;

    % Tea and coffee
    C.kettle_capacity_L = 1.7;
    C.kettle_min_fill_L = 0.25;
    C.cup_tea_L = 0.25;
    C.cup_coffee_L = 0.125;
    C.kettle_overfill_ratio = 2.34;

    % Tier method
    C.tier_low_margin = 1.25;
    C.tier_round_L = 5;
    C.round_length_days = 1;
end

%% 2. DEFAULT PARAMETERS
function D = me2_defaults(C)
    D.shower = struct('flow_Lmin', C.shower_flow_average_Lmin, ...
        'duration_min', C.shower_dur_avg_min, 'showers_per_day', 1);

    D.dishwashing = struct('method', 'tap_off', ...
        'tap_flow_Lmin', C.tap_flow_open_Lmin, ...
        'time_open_min', C.dish_t_tapoff_open_min, ...
        'basin_capacity_L', C.sink_capacity_L, ...
        'basin_fill_fraction', C.basin_fill_fraction, ...
        'n_wash_basins', 1, 'n_rinse_basins', 1, ...
        'place_settings', C.dish_place_settings_ref, 'sessions_per_day', 1);

    D.cooking = struct('food', 'pasta', 'method', 'recommended', ...
        'servings', 2, 'serving_g', NaN, 'meals_per_day', 1);

    D.foodprep = struct('method', 'basin', ...
        'tap_flow_Lmin', C.tap_flow_open_Lmin, ...
        'time_open_min', C.prep_t_intermittent_min, ...
        'basin_volume_L', C.prep_basin_L, 'sessions_per_day', 1);

    D.hotdrink = struct('drink', 'tea', 'cups', 1, 'boiled_L', NaN, ...
        'kettle_min_fill_L', C.kettle_min_fill_L, ...
        'kettle_capacity_L', C.kettle_capacity_L, 'events_per_day', 4);
end

%% 3. ACTIVITY MODELS
function R = calc_shower(p, d)
    p = merge_params(d, p);
    chk_nonneg(p.flow_Lmin, 'shower.flow_Lmin');
    chk_nonneg(p.duration_min, 'shower.duration_min');
    chk_nonneg(p.showers_per_day, 'shower.showers_per_day');
    R.per_shower_L = p.flow_Lmin * p.duration_min;
    R.litres = R.per_shower_L * p.showers_per_day;
    R.weekly_L = 7 * R.litres;
    R.flow_Lmin = p.flow_Lmin;
    R.duration_min = p.duration_min;
    R.activity = 'shower';
end

function R = calc_dishwashing(p, d)
    p = merge_params(d, p);
    chk_nonneg(p.place_settings, 'dishwashing.place_settings');
    chk_nonneg(p.sessions_per_day, 'dishwashing.sessions_per_day');
    switch lower(p.method)
        case {'running', 'tap_off'}
            chk_nonneg(p.tap_flow_Lmin, 'dishwashing.tap_flow_Lmin');
            chk_nonneg(p.time_open_min, 'dishwashing.time_open_min');
            per_session = p.tap_flow_Lmin * p.time_open_min;
        case 'basin'
            chk_nonneg(p.basin_capacity_L, 'dishwashing.basin_capacity_L');
            chk_fraction(p.basin_fill_fraction, 'dishwashing.basin_fill_fraction');
            chk_nonneg(p.n_wash_basins, 'dishwashing.n_wash_basins');
            chk_nonneg(p.n_rinse_basins, 'dishwashing.n_rinse_basins');
            per_session = p.basin_capacity_L * p.basin_fill_fraction * ...
                (p.n_wash_basins + p.n_rinse_basins);
        otherwise
            error('me2:badInput', ...
                'dishwashing.method must be running, tap_off or basin.');
    end
    R.per_session_L = per_session;
    R.per_place_setting_L = per_session / max(p.place_settings, 1);
    R.litres = per_session * p.sessions_per_day;
    R.method = p.method;
    R.activity = 'dishwashing';
end

function R = calc_cooking(p, d)
    C = me2_constants();
    p = merge_params(d, p);
    chk_nonneg(p.servings, 'cooking.servings');
    if isnan(p.serving_g)
        if strcmpi(p.food, 'rice')
            p.serving_g = C.rice_serving_g;
        else
            p.serving_g = C.pasta_serving_g;
        end
    end
    chk_nonneg(p.serving_g, 'cooking.serving_g');
    chk_nonneg(p.meals_per_day, 'cooking.meals_per_day');
    m_dry_kg = p.servings * p.serving_g / 1000;

    switch lower(p.food)
        case 'pasta'
            required_L = C.pasta_water_Lper_kg * m_dry_kg;
            pot_L = C.pot_fill_pasta_L;
        case 'rice'
            cups_rice = (m_dry_kg * 1000) / C.rice_cup_dry_g;
            required_L = C.rice_ratio_absorb * cups_rice * C.rice_cup_L;
            pot_L = C.pot_fill_rice_L;
        case 'boiled'
            required_L = C.boiled_cover_L;
            pot_L = C.pot_fill_boiled_L;
        otherwise
            error('me2:badInput', ...
                'cooking.food must be pasta, rice or boiled.');
    end

    switch lower(p.method)
        case 'recommended'
            batch_L = required_L;
        case 'excess_pot'
            batch_L = max(pot_L, required_L);
        otherwise
            error('me2:badInput', ...
                'cooking.method must be recommended or excess_pot.');
    end

    R.required_L = required_L;
    R.batch_L = batch_L;
    R.excess_L = max(0, batch_L - required_L);
    R.per_serving_L = batch_L / max(p.servings, 1);
    R.litres = batch_L * p.meals_per_day;
    R.food = lower(p.food);
    R.activity = 'cooking';
end

function R = calc_foodprep(p, d)
    p = merge_params(d, p);
    chk_nonneg(p.sessions_per_day, 'foodprep.sessions_per_day');
    switch lower(p.method)
        case 'basin'
            chk_nonneg(p.basin_volume_L, 'foodprep.basin_volume_L');
            per_session = p.basin_volume_L;
        case {'intermittent', 'running'}
            chk_nonneg(p.tap_flow_Lmin, 'foodprep.tap_flow_Lmin');
            chk_nonneg(p.time_open_min, 'foodprep.time_open_min');
            per_session = p.tap_flow_Lmin * p.time_open_min;
        otherwise
            error('me2:badInput', ...
                'foodprep.method must be basin, intermittent or running.');
    end
    R.per_session_L = per_session;
    R.litres = per_session * p.sessions_per_day;
    R.method = lower(p.method);
    R.activity = 'foodprep';
end

function R = calc_hotdrink(p, d)
    p = merge_params(d, p);
    chk_nonneg(p.cups, 'hotdrink.cups');
    chk_nonneg(p.events_per_day, 'hotdrink.events_per_day');
    switch lower(p.drink)
        case 'tea'
            cup_L = C_cup_size('tea');
        case 'coffee'
            cup_L = C_cup_size('coffee');
        otherwise
            error('me2:badInput', 'hotdrink.drink must be tea or coffee.');
    end
    used_L = p.cups * cup_L;
    if ~isnan(p.boiled_L)
        chk_nonneg(p.boiled_L, 'hotdrink.boiled_L');
    end
    if isnan(p.boiled_L)
        boiled_L = max(used_L, p.kettle_min_fill_L);
    else
        boiled_L = p.boiled_L;
    end
    if boiled_L > p.kettle_capacity_L + 1e-9
        error('me2:badInput', 'Boiled volume exceeds kettle capacity.');
    end
    boiled_L = max(boiled_L, used_L);
    R.used_L = used_L;
    R.boiled_L = boiled_L;
    R.excess_L = boiled_L - used_L;
    R.litres = boiled_L * p.events_per_day;
    R.excess_day_L = R.excess_L * p.events_per_day;
    R.activity = 'hotdrink';
end

function cup_L = C_cup_size(kind)
    C = me2_constants();
    if strcmp(kind, 'tea')
        cup_L = C.cup_tea_L;
    else
        cup_L = C.cup_coffee_L;
    end
end

%% 4. DAILY / ROUND TOTAL
function T = calc_daily(plan, M)
    acts = {'shower', 'dishwashing', 'cooking', 'foodprep', 'hotdrink'};
    T.byActivity = struct();
    T.results = struct();
    total = 0;
    for k = 1:numel(acts)
        a = acts{k};
        if isfield(plan, a)
            p = plan.(a);
        else
            p = struct();
        end
        r = M.(a)(p);
        T.results.(a) = r;
        T.byActivity.(a) = r.litres;
        total = total + r.litres;
    end
    T.direct_day_L = total;
    T.direct_round_L = total * M.const.round_length_days;
    T.tier = M.classify(T.direct_day_L);
end

%% 5. SCENARIOS AND TIERS
function S = me2_scenarios(C)
    S.low.shower = struct('flow_Lmin', C.shower_flow_efficient_Lmin, ...
        'duration_min', C.shower_dur_low_min);
    S.low.dishwashing = struct('method', 'basin');
    S.low.cooking = struct('food', 'pasta', 'method', 'recommended');
    S.low.foodprep = struct('method', 'basin');
    S.low.hotdrink = struct('boiled_L', NaN);

    S.typical.shower = struct('flow_Lmin', C.shower_flow_average_Lmin, ...
        'duration_min', C.shower_dur_avg_min);
    S.typical.dishwashing = struct('method', 'basin', ...
        'basin_capacity_L', C.dish_bonn_mean_L, ...
        'basin_fill_fraction', 1, 'n_wash_basins', 1, 'n_rinse_basins', 0);
    S.typical.cooking = struct('food', 'pasta', 'method', 'recommended');
    S.typical.foodprep = struct('method', 'intermittent');
    S.typical.hotdrink = struct('boiled_L', C.kettle_overfill_ratio * C.cup_tea_L);

    S.high.shower = struct('flow_Lmin', C.shower_flow_max_Lmin, ...
        'duration_min', C.shower_dur_high_min);
    S.high.dishwashing = struct('method', 'running', ...
        'time_open_min', C.dish_t_running_min);
    S.high.cooking = struct('food', 'pasta', 'method', 'excess_pot');
    S.high.foodprep = struct('method', 'running', ...
        'time_open_min', C.prep_t_continuous_min);
    S.high.hotdrink = struct('boiled_L', C.kettle_capacity_L);
end

function Tr = me2_tiers(C)
    D = me2_defaults(C);
    Sc = me2_scenarios(C);
    low_total = 0;
    typ_total = 0;
    acts = {'shower', 'dishwashing', 'cooking', 'foodprep', 'hotdrink'};
    fh = {@calc_shower, @calc_dishwashing, @calc_cooking, ...
        @calc_foodprep, @calc_hotdrink};
    for k = 1:numel(acts)
        low_total = low_total + fh{k}(Sc.low.(acts{k}), D.(acts{k})).litres;
        typ_total = typ_total + fh{k}(Sc.typical.(acts{k}), D.(acts{k})).litres;
    end
    Tr.best_practice_day_L = low_total;
    Tr.typical_day_L = typ_total;
    Tr.low_max_L = round((C.tier_low_margin * low_total) / C.tier_round_L) ...
        * C.tier_round_L;
    Tr.moderate_max_L = round(typ_total / C.tier_round_L) * C.tier_round_L;
end

function label = classify_total(totalL, Tr)
    if ~isnumeric(totalL) || ~isscalar(totalL) || isnan(totalL) || ...
            isinf(totalL) || totalL < 0
        error('me2:badInput', 'Total water must be a non-negative number.');
    end
    if totalL <= Tr.low_max_L
        label = 'Low';
    elseif totalL <= Tr.moderate_max_L
        label = 'Moderate';
    else
        label = 'High';
    end
end

%% 6. LIFECYCLE (VIRTUAL) WATER
function LT = me2_lifecycle_table()
    LT.rice = struct('factor', 3400, 'unit', 'L/kg', ...
        'src', 'Hoekstra 2010 (WFN global avg)');
    LT.rice_alt = struct('factor', 2497, 'unit', 'L/kg', ...
        'src', 'WFN gallery value quoted in secondary sources - verify');
    LT.pasta = struct('factor', 1900, 'unit', 'L/kg', ...
        'src', 'Hoekstra 2010 (dry pasta)');
    LT.pasta_alt = struct('factor', 1849, 'unit', 'L/kg', ...
        'src', 'WFN gallery value quoted in secondary sources - verify');
    LT.potato = struct('factor', 250, 'unit', 'L/kg', 'src', 'Hoekstra 2010');
    LT.tomato = struct('factor', 180, 'unit', 'L/kg', 'src', 'Hoekstra 2010');
    LT.cabbage = struct('factor', 200, 'unit', 'L/kg', 'src', 'Hoekstra 2010');
    LT.vegetables = struct('factor', 300, 'unit', 'L/kg', ...
        'src', 'Mekonnen & Hoekstra 2011 (global avg, vegetables)');
    LT.cereals = struct('factor', 1600, 'unit', 'L/kg', ...
        'src', 'Mekonnen & Hoekstra 2011 (global avg, cereals)');
    LT.tea_cup = struct('factor', 30, 'unit', 'L/cup(250 mL)', ...
        'src', 'Hoekstra 2010');
    LT.coffee_cup = struct('factor', 140, 'unit', 'L/cup(125 mL)', ...
        'src', 'Hoekstra 2010');
end

function R = calc_lifecycle(meal, LT)
    if ~isstruct(meal)
        error('me2:badInput', 'meal must be a struct array.');
    end
    R.items = cell(numel(meal), 1);
    R.litres = zeros(numel(meal), 1);
    for k = 1:numel(meal)
        key = meal(k).item;
        if ~isfield(LT, key)
            error('me2:badInput', ['Unknown lifecycle item: ' key]);
        end
        chk_nonneg(meal(k).amount, ['lifecycle.' key]);
        R.items{k} = key;
        R.litres(k) = meal(k).amount * LT.(key).factor;
    end
    R.total_L = sum(R.litres);
    R.note = 'Lifecycle (virtual) water. Not included in direct tier score.';
end

%% 7. RECOMMENDATIONS
function R = me2_recommendations()
    R = struct('id', {}, 'activity', {}, 'trigger', {}, 'reason', {}, ...
        'action', {}, 'message', {}, 'benefit', {});
    R(end+1) = rec('SH-1', 'shower', 'shower_duration_min > 7.8', ...
        'Long showers: volume rises linearly with time (V = Q*t).', ...
        'Cut shower time to 5 minutes; use a timer or shower playlist.', ...
        'Your shower ran long. Trimming it to 5 minutes could save about 22 L each time.', ...
        'about 22 L per shower at 7.9 L/min (7.8 -> 5 min)');
    R(end+1) = rec('SH-2', 'shower', 'shower_flow_Lmin > 7.6', ...
        'Showerhead flow above the WaterSense 7.6 L/min limit.', ...
        'Fit a WaterSense-type showerhead (7.6 L/min or lower).', ...
        'A water-saving showerhead cuts flow to 7.6 L/min with no change in routine.', ...
        'about 1.9 L per minute of showering (9.5 -> 7.6 L/min)');
    R(end+1) = rec('DW-1', 'dishwashing', 'method == running', ...
        'Tap left running for the whole session.', ...
        'Turn the tap off while scrubbing; open it only to wet and rinse.', ...
        'The tap ran the whole time. Turn it off while scrubbing and you could save over 100 L.', ...
        'about 104.5 L per session (142.5 -> 38 L, model assumptions)');
    R(end+1) = rec('DW-2', 'dishwashing', 'method == tap_off', ...
        'Tap open longer than needed for wetting and rinsing.', ...
        'Rinse in a second basin instead of under the tap.', ...
        'Rinsing in a basin instead of under the tap can save a further 8 L.', ...
        'about 8 L per session (38 -> 30 L, model assumptions)');
    R(end+1) = rec('CK-1', 'cooking', 'excess_L > 0.25', ...
        'Pot filled beyond the 1 L per 100 g pasta guideline.', ...
        'Measure water for the amount of pasta; use a lid.', ...
        'You boiled more water than the pasta needed. Measure about 1 L per 100 g.', ...
        'about 1.3 L per 2-serving batch (3.0 -> 1.7 L)');
    R(end+1) = rec('CK-2', 'cooking', 'food == rice and excess_L > 0.25', ...
        'Rice boiled in a large pot instead of measured absorption method.', ...
        'Use 2 parts water to 1 part rice by volume in a lidded pan.', ...
        'Rice needs only about twice its volume in water when cooked with a lid.', ...
        'about 1.6 L per 2-serving batch (2.0 -> 0.41 L)');
    R(end+1) = rec('FP-1', 'foodprep', 'method == running', ...
        'Tap running while washing vegetables.', ...
        'Wash produce in a bowl or filled basin; reuse the water on plants.', ...
        'Washing vegetables under a running tap used a lot of water. Use a bowl instead.', ...
        'about 42.5 L per session (47.5 -> 5 L, model assumptions)');
    R(end+1) = rec('FP-2', 'foodprep', 'method == intermittent', ...
        'Tap opened repeatedly for rinses.', ...
        'Fill a bowl once and rinse everything in it.', ...
        'Rinsing in a single bowl uses less than opening the tap repeatedly.', ...
        'about 9.25 L per session (14.25 -> 5 L, model assumptions)');
    R(end+1) = rec('TC-1', 'hotdrink', 'excess_L >= 0.25', ...
        'Kettle filled beyond the volume actually drunk.', ...
        'Fill the mug with water first and pour it into the kettle.', ...
        'You boiled water you did not use. Measure with your mug to boil just what you need.', ...
        'up to 1.45 L per drink (1.7 -> 0.25 L, full-kettle case)');
end

function r = rec(id, activity, trigger, reason, action, message, benefit)
    r = struct('id', id, 'activity', activity, 'trigger', trigger, ...
        'reason', reason, 'action', action, 'message', message, 'benefit', benefit);
end

function F = get_feedback(D, M)
    F = struct('id', {}, 'activity', {}, 'message', {}, 'action', {}, 'benefit', {});
    fire = {};
    s = D.results.shower;
    if s.duration_min > M.const.shower_dur_avg_min + 1e-9
        fire{end+1} = 'SH-1';
    end
    if s.flow_Lmin > M.const.shower_flow_efficient_Lmin + 1e-9
        fire{end+1} = 'SH-2';
    end
    d = D.results.dishwashing;
    if strcmp(d.method, 'running')
        fire{end+1} = 'DW-1';
    end
    if strcmp(d.method, 'tap_off')
        fire{end+1} = 'DW-2';
    end
    c = D.results.cooking;
    if c.excess_L > 0.25
        if strcmp(c.food, 'rice')
            fire{end+1} = 'CK-2';
        else
            fire{end+1} = 'CK-1';
        end
    end
    f = D.results.foodprep;
    if strcmp(f.method, 'running')
        fire{end+1} = 'FP-1';
    end
    if strcmp(f.method, 'intermittent')
        fire{end+1} = 'FP-2';
    end
    h = D.results.hotdrink;
    if h.excess_L >= 0.25 - 1e-9
        fire{end+1} = 'TC-1';
    end
    for k = 1:numel(fire)
        idx = find(strcmp({M.recs.id}, fire{k}), 1);
        F(end+1) = struct('id', M.recs(idx).id, ...
            'activity', M.recs(idx).activity, ...
            'message', M.recs(idx).message, ...
            'action', M.recs(idx).action, ...
            'benefit', M.recs(idx).benefit);
    end
end

%% 8. VALIDATION HELPERS
function p = merge_params(d, p)
    if ~isstruct(p)
        error('me2:badInput', 'Parameters must be a struct.');
    end
    f = fieldnames(d);
    for k = 1:numel(f)
        if ~isfield(p, f{k})
            p.(f{k}) = d.(f{k});
        end
    end
end

function chk_nonneg(x, name)
    if ~isnumeric(x) || ~isscalar(x) || isnan(x) || isinf(x) || x < 0
        error('me2:badInput', ...
            '%s must be a finite non-negative number.', name);
    end
end

function chk_fraction(x, name)
    if ~isnumeric(x) || ~isscalar(x) || isnan(x) || x < 0 || x > 1
        error('me2:badInput', '%s must be between 0 and 1.', name);
    end
end

%% 9. DEMONSTRATION
function me2_demo(M)
    names = {'low', 'typical', 'high'};
    fprintf('\nME2 WATER MODELS - DEMONSTRATION (all values in litres)\n');
    fprintf('Tier cut-offs: Low <= %d L | Moderate <= %d L | High > %d L (per day)\n\n', ...
        M.tiers.low_max_L, M.tiers.moderate_max_L, M.tiers.moderate_max_L);
    fprintf('%-9s %8s %8s %8s %8s %8s | %8s     %s\n', ...
        'Scenario', 'Shower', 'Dishes', 'Cooking', 'FoodPrep', ...
        'HotDrink', 'Total', 'Tier');
    for k = 1:numel(names)
        D = M.daily(M.scenario.(names{k}));
        b = D.byActivity;
        fprintf('%-9s %8.2f %8.2f %8.2f %8.2f %8.2f | %8.2f   %s\n', ...
            names{k}, b.shower, b.dishwashing, b.cooking, ...
            b.foodprep, b.hotdrink, D.direct_day_L, D.tier);
    end

    fprintf('\nKettle example (1 tea, 0.25 L): ');
    h = M.hotdrink(struct('cups', 1, 'boiled_L', 1.7, 'events_per_day', 1));
    fprintf('boiled %.2f L, used %.2f L, excess %.2f L\n', ...
        h.boiled_L, h.used_L, h.excess_L);

    fprintf('\nLIFECYCLE (separate from direct water):\n');
    meal1 = struct('item', {'pasta', 'tomato'}, 'amount', {0.085, 0.150});
    L1 = M.lifecycle(meal1);
    fprintf('    Pasta 85 g + tomato 150 g : %.1f L\n', L1.total_L);
    meal2 = struct('item', {'rice', 'vegetables'}, 'amount', {0.075, 0.150});
    L2 = M.lifecycle(meal2);
    fprintf('    Rice 75 g + vegetables 150 g : %.1f L\n', L2.total_L);

    fprintf('\nFEEDBACK for the HIGH day:\n');
    F = M.feedback(M.daily(M.scenario.high));
    for k = 1:numel(F)
        fprintf('   [%s] %s\n', F(k).id, F(k).message);
    end
    fprintf('\n');
end
