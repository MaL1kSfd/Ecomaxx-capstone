function [playerState, moved] = ecomaxx_playerMovement(playerState, key, collisionMap)
    moved = false;
    row = playerState.row;
    col = playerState.col;
    
    switch key
        case {'w', 'uparrow'}
            row = row - playerState.speed;
        case {'s', 'downarrow'}
            row = row + playerState.speed;
        case {'a', 'leftarrow'}
            col = col - playerState.speed;
        case {'d', 'rightarrow'}
            col = col + playerState.speed;
        otherwise
            return
    end

    [height, width] = size(collisionMap);
    if row < 1 || row > height || col < 1 || col > width
        return
    end

    if collisionMap(row, col)
        return
    end

    playerState.row = row;
    playerState.col = col;
    moved = true;
end