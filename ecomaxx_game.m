function ecomaxx_game()

    % Project paths

    projectPath = fileparts(mfilename('fullpath'));
    addpath(fullfile(projectPath, 'locations'));

    % Location Initialization
    
    [locations, spawns] = ecomaxx_locations();
    currentLocation = 'apartment';
    activeMap = locations.(currentLocation);
    % DEBUGGING disp(activeMap);
    [mapHeight, mapWidth] = size(activeMap.floorMap);
    

    playerState = spawns.(currentLocation);
    playerState.speed = 1;

    % Graphics 

    gameWindow = figure(Name = "Ecomaxx|Prototype");
    
    mainAx = axes(Parent=gameWindow);
    hold(mainAx, 'on');
    disableDefaultInteractivity(mainAx);
    
    axis(mainAx, "equal");
    axis(mainAx, [0 mapWidth 0 mapHeight]);
    mainAx.YDir = "reverse";
    % axis(mainAx, "off");
    
    ecomaxx_render_map(mainAx, activeMap);

    player = rectangle(mainAx, ...
        Position = playerPosition(), ...
        FaceColor=[0.85 0.33 0.1], ...
        EdgeColor='black');
        
    % Player Input 
    gameWindow.KeyPressFcn = @onKeyPress;

    function onKeyPress(~, keyPress)
        [nextState, moved] = ecomaxx_playerMovement(playerState, keyPress.Key,activeMap.collisionMap);
        if moved
            playerState = nextState;
            player.Position = playerPosition;
        end
        player.Position(1:2) = [playerState.col, playerState.row]; 
    end
    
    function position = playerPosition()
        position = [playerState.col - 1, playerState.row - 1, 1, 1];
    end

end 