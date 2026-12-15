function test_ecomaxx_apartment()
    [locations, spawns] = ecomaxx_locations();
    map = locations.apartment;
    ids = ecomaxx_ids();
    layers = {'floorMap', 'objectMap', 'collisionMap', 'interactionMap'};
    for k = 1:numel(layers)
        assert(isequal(size(map.(layers{k})), [24, 18]));
    end
    assert(all(ismember(map.floorMap(:), cell2mat(struct2cell(ids.floor)))));
    assert(all(ismember(map.objectMap(:), cell2mat(struct2cell(ids.object)))));
    assert(all(ismember(map.interactionMap(:), cell2mat(struct2cell(ids.interaction)))));
    blocked = map.collisionMap;
    assert(islogical(blocked));
    assert(isequal(blocked, map.floorMap == ids.floor.outside | map.objectMap ~= ids.object.empty));
    assert(all(all(blocked([1 end], :))) && all(all(blocked(:, [1 end]))));

    start = [spawns.apartment.row, spawns.apartment.col];
    assert(start(1) >= 3 && start(1) <= 9 && start(2) >= 3 && start(2) <= 9);
    assert(~blocked(start(1), start(2)));
    reachable = flood(blocked, start);
    assert(isequal(reachable, ~blocked));
    assert(reachable(5, 13) && reachable(12, 9) && reachable(19, 11));
    assert(reachable(19, 17) && map.floorMap(19, 17) == ids.floor.threshold);
    assert(reachable(19, 16) && blocked(19, 18));

    % Seal each opening in memory. Its two sides must then disconnect.
    shut = blocked;
    shut(10, 7) = true;
    bedroom = flood(shut, start);
    assert(~any(any(bedroom(10:end, :))) && ~any(any(bedroom(:, 10:end))));
    shut = blocked;
    shut(10, 13) = true;
    bathroom = flood(shut, [5, 13]);
    assert(~any(any(bathroom(10:end, :))) && ~any(any(bathroom(:, 1:10))));
    shut = blocked;
    shut(14, 8:10) = true;
    north = flood(shut, start);
    assert(north(5, 13) && north(12, 9) && ~any(any(north(15:end, :))));

    % Each interactive footprint has a reachable orthogonal approach.
    adjacent = conv2(double(reachable), [0 1 0; 1 0 1; 0 1 0], 'same') > 0;
    expected = zeros(size(blocked));
    fixtures = {'lamp', 'sink', 'shower', 'washer', 'tv', 'fridge', 'stove'};
    for k = 1:numel(fixtures)
        key = fixtures{k};
        footprint = map.objectMap == ids.object.(key);
        assert(any(footprint(:) & adjacent(:)));
        expected(footprint) = ids.interaction.(key);
    end
    assert(isequal(map.interactionMap, expected));
    disp('Apartment layout, collision, connectivity and accessibility tests passed.');
end

function seen = flood(blocked, start)
    seen = false(size(blocked));
    seen(start(1), start(2)) = true;
    % Grow by one cardinal movement per iteration until no new tile is reachable.
    neighbors = [0 1 0; 1 1 1; 0 1 0];
    while true
        expanded = ~blocked & conv2(double(seen), neighbors, 'same') > 0;
        if isequal(expanded, seen)
            return
        end
        seen = expanded;
    end
end