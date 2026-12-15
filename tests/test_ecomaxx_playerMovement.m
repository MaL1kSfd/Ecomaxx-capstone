function test_ecomaxx_playerMovement()
    % Run from the repository root with the tests and locations folders on the path.
    locations = ecomaxx_locations();
    apartment = locations.apartment;
    layers = {'floorMap', 'objectMap', 'collisionMap', 'interactionMap'};
    assert(isequal(sort(fieldnames(apartment)), sort([layers, {'name'}]')));
    for k = 1:numel(layers)
        assert(isequal(size(apartment.(layers{k})), [24, 18]));
    end
    assert(islogical(apartment.collisionMap));

    map = false(3, 5);
    start = struct('row', 2, 'col', 3, 'speed', 1);
    directions = {'w', 'uparrow',    1, 3;
                  's', 'downarrow',  3, 3;
                  'a', 'leftarrow',  2, 2;
                  'd', 'rightarrow', 2, 4};
    for k = 1:size(directions, 1)
        target = start;
        target.row = directions{k, 3};
        target.col = directions{k, 4};
        blockedMap = map;
        blockedMap(target.row, target.col) = true;
        for alias = 1:2
            key = directions{k, alias};
            [actual, moved] = ecomaxx_playerMovement(start, key, map);
            assert(moved && isequal(actual, target));
            assertRejected(start, key, blockedMap);
        end
    end

    edges = {'w', 1, 3; 's', 3, 3; 'a', 2, 1; 'd', 2, 5};
    for k = 1:size(edges, 1)
        edge = start;
        edge.row = edges{k, 2};
        edge.col = edges{k, 3};
        assertRejected(edge, edges{k, 1}, map);
    end
    assertRejected(start, 'space', map);
    disp('Movement and apartment map tests passed.');
end

function assertRejected(start, key, map)
    [actual, moved] = ecomaxx_playerMovement(start, key, map);
    assert(~moved && isequal(actual, start));
end