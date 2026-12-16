function result = ecomaxx_interact(nearby)
    % Dispatch only detected objects. No selection means no activity.
    result = [];
    if isempty(nearby)
        return
    end
    activities = arrayfun(@ecomaxx_activity, nearby);
    index = 1;
    if numel(activities) > 1
        [index, ok] = listdlg('Name', 'Nearby objects', ...
            'PromptString', 'Choose an object', 'SelectionMode', 'single', ...
            'ListString', {activities.name});
        if ~ok
            return
        end
    end

    activity = activities(index);
    result = ecomaxx_activity_result(activity, []);
    if isempty(activity.options)
        uiwait(msgbox('In development', activity.name, 'modal'));
        return
    end

    labels = cell(size(activity.options));
    for k = 1:numel(labels)
        labels{k} = sprintf('%s (%d min)', activity.options{k}, activity.minutes(k));
    end
    [choice, ok] = listdlg('Name', activity.name, ...
        'PromptString', 'Choose a duration', 'SelectionMode', 'single', ...
        'ListString', labels, 'ListSize', [240 90]);
    if ~ok
        return
    end
    result = ecomaxx_activity_result(activity, choice);
    summary = sprintf('%s (%d min)', result.option, result.durationMinutes);
    uiwait(msgbox({summary, 'Engineering results: In development'}, ...
        activity.name, 'modal'));
end