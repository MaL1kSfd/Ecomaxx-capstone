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
    

    playerState = struct('x', 5, 'y', 5, 'speed', 1);

    % Graphics 

    gameWindow = figure(Name = "Ecomaxx|Prototype", KeyPressFcn=@onKeyPress);
    
    mainAx = axes(Parent=gameWindow);
    hold(mainAx, 'on');
    disableDefaultInteractivity(mainAx);
    
    axis(mainAx, "equal");
    axis(mainAx, [0 mapWidth 0 mapHeight]);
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

    player = rectangle(mainAx, Position=[playerState.x,playerState.y,1,1], ...
                               FaceColor=[0.85 0.33 0.1], ...
                               EdgeColor='black');
        

    % Player Input 

    function onKeyPress(~, keyPress)
        switch keyPress.Key
            case {'d', 'rightarrow'}
                playerState.x = playerState.x + playerState.speed;
            case {'a', 'leftarrow'}
                playerState.x = playerState.x - playerState.speed;
            case {'w', 'uparrow'}
                playerState.y = playerState.y + playerState.speed;
            case {'s', 'downarrow'}
                playerState.y = playerState.y - playerState.speed;
        end
        player.Position(1:2) = [playerState.x, playerState.y]; 
    end

end