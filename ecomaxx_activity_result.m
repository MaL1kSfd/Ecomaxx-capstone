function result = ecomaxx_activity_result(activity, choice)
    % An empty choice means no confirmed activity.
    result = struct('activityId', activity.id, 'option', '', ...
                    'durationMinutes', [], 'confirmed', false);
    if ~isempty(choice)
        result.option = activity.options{choice};
        result.durationMinutes = activity.minutes(choice);
        result.confirmed = true;
    end
end