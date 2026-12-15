function [apartment, spawn] = ecomaxx_apartment()
    ids = ecomaxx_ids();
    f = ids.floor;
    o = ids.object;
    floorMap = repmat(f.outside, 24, 18);
    objectMap = repmat(o.empty, size(floorMap));
     % An outside border surrounds the exterior walls on rows 2/23 and columns 2/17.
    floorMap(2:23, 2:17) = f.wood;
    objectMap([2, 23], 2:17) = o.wall;
    objectMap(2:23, [2, 17]) = o.wall;

    % Bedroom (left) and bathroom (right), opening onto a common corridor.
    floorMap(3:9, 11:16) = f.tile;
    floorMap(5:7, 5:7) = f.carpet;
    objectMap(3:9, 10) = o.wall;
    objectMap(10, 3:16) = o.wall;
    objectMap(10, [7, 13]) = o.empty;
    floorMap(10, [7, 13]) = f.threshold;
    objectMap(3:5, 3:4) = o.bed;
    objectMap(3, 5) = o.lamp;
    objectMap(3:4, 15:16) = o.shower;
    objectMap(3, 11) = o.sink;
    objectMap(8, 16) = o.washer;

    % Wide corridor opening into the living room, with an east-facing entrance.
    objectMap(14, [3:7, 11:16]) = o.wall;
    floorMap(14, 8:10) = f.threshold;
    objectMap(19, 17) = o.empty;
    floorMap(19, 17) = f.threshold;
    floorMap(17:20, 6:11) = f.carpet;
    objectMap(17:19, 4) = o.sofa;
    objectMap(18, 8:9) = o.table;
    objectMap(17, 12) = o.tv;
    objectMap(22, 13) = o.fridge;
    objectMap(22, 15) = o.stove;

    spawn = struct('row', 5, 'col', 5);
    apartment.name = "Apartment";
    apartment.floorMap = floorMap;
    apartment.objectMap = objectMap;
    apartment.collisionMap = floorMap == f.outside | objectMap ~= o.empty;
    apartment.interactionMap = zeros(size(floorMap));
    fixtures = fieldnames(ids.interaction);
    for k = 1:numel(fixtures)
        fixture = fixtures{k};
        if ~strcmp(fixture, 'none')
            apartment.interactionMap(objectMap == o.(fixture)) = ids.interaction.(fixture);
        end
    end
end