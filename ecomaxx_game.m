function ecomaxx_game()

    % Project paths

    projectPath = fileparts(mfilename('fullpath'));
    addpath(fullfile(projectPath, 'locations'));

    % Location Initialization
    
    locations = ecomaxx_locations();
    currentLocation = 'apartment';
    activeMap = locations.(currentLocation);
    % DEBUGGING disp(activeMap);
    [mapHeight, mapWidth] = size(activeMap.floorMap);
    

    playerState = struct('row', 5, 'col', 5, 'speed', 1);

    % Graphics 

    gameWindow = figure(Name = "Ecomaxx|Prototype");
    
    mainAx = axes(Parent=gameWindow);
    hold(mainAx, 'on');
    disableDefaultInteractivity(mainAx);
    
    axis(mainAx, "equal");
    axis(mainAx, [0 mapWidth 0 mapHeight]);
    mainAx.YDir = "reverse";
    % axis(mainAx, "off");
    
    % Render floorMap

    imagesc(mainAx, ...
        activeMap.floorMap, ...
        XData = [0.5 mapWidth - 0.5], ...
        YData = [0.5 mapHeight - 0.5]);

    % Render objectMap

    imagesc(mainAx, ...
        activeMap.objectMap, ...
        XData = [0.5 mapWidth - 0.5], ...
        YData = [0.5 mapHeight - 0.5], ...
        AlphaData = activeMap.objectMap  ~= 0);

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