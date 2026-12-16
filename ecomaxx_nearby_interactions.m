function nearby = ecomaxx_nearby_interactions(interactionMap, row, col)
    % Keep first occurrence in current, up, down, left, right order.
    [height, width] = size(interactionMap);
    rows = row + [0 -1 1 0 0];
    cols = col + [0 0 0 -1 1];
    valid = rows >= 1 & rows <= height & cols >= 1 & cols <= width;
    cells = sub2ind([height width], rows(valid), cols(valid));
    values = interactionMap(cells);
    nearby = unique(values(values ~= 0), 'stable');
    nearby = nearby(:).';
end