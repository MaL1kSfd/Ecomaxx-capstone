function activity = ecomaxx_activity(id)
    % One entry per interaction ID. Empty options indicate pending activities.
    ids = ecomaxx_ids();
    i = ids.interaction;
    names{i.fridge} = 'Refrigerator';
    names{i.stove} = 'Stove';
    names{i.sink} = 'Bathroom sink';
    names{i.shower} = 'Shower';
    names{i.washer} = 'Washing machine';
    names{i.tv} = 'Television';
    names{i.lamp} = 'Lamp';
    names{i.bed} = 'Bed';
    names{i.computer} = 'Computer';
    names{i.toilet} = 'Toilet';
    names{i.microwave} = 'Microwave';
    names{i.oven} = 'Oven';
    names{i.entrance} = 'Main entrance';
    names{i.kitchenSink} = 'Kitchen sink';

    activity.id = id;
    activity.name = names{id};
    activity.options = {};
    activity.minutes = [];
    switch id
        case i.shower
            activity.options = {'Short', 'Medium', 'Long'};
            activity.minutes = [5 10 20];
        case i.microwave
            activity.options = {'Short warming', 'Medium warming', 'Long warming'};
            activity.minutes = [1 3 5];
    end
end