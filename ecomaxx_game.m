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
    
    overlays = ecomaxx_render_map(mainAx, activeMap);

    player = rectangle(mainAx, ...
        Position = playerPosition(), ...
        FaceColor=[0.85 0.33 0.1], ...
        EdgeColor='black');
        

    if ~isempty(overlays.foreground)
        children = mainAx.Children;
        mainAx.Children = [overlays.foreground; children(children ~= overlays.foreground)];
    end

    % Player Input 
    gameWindow.KeyPressFcn = @onKeyPress;

    function onKeyPress(window, keyPress)
        if isappdata(window, 'EcomaxxDialogOpen')
            return
        end
        if strcmp(keyPress.Key, 'e')
            nearby = ecomaxx_nearby_interactions(activeMap.interactionMap, ...
                playerState.row, playerState.col);
            if ~isempty(nearby)
                cleanup = onCleanup(@() restoreInput(window));
                setappdata(window, 'EcomaxxDialogOpen', true);
                ecomaxx_interact(nearby);
            end
            return
        end

        modes = {'f1', 'f2', 'f3', 'f4'};
        mode = find(strcmp(keyPress.Key, modes), 1);
        if ~isempty(mode)
            visibility = {'off', 'on'};
            overlays.grid.Visible = visibility{1 + (mode == 2)};
            overlays.collision.Visible = visibility{1 + (mode == 3)};
            overlays.interaction.Visible = visibility{1 + (mode == 4)};
            return
        end
        [nextState, moved] = ecomaxx_playerMovement(playerState, keyPress.Key, activeMap.collisionMap);
        if moved
            playerState = nextState;
            player.Position = playerPosition();
        end
    end

    function position = playerPosition()
        position = [playerState.col - 1, playerState.row - 1, 1, 1];
    end

end

function restoreInput(window)
    if isgraphics(window)
        % Drain queued keys while locked, even if the dialog raised an error.
        unlock = onCleanup(@() releaseDialogLock(window));
        figure(window);
        drawnow
    end
end

function releaseDialogLock(window)
    if isgraphics(window) && isappdata(window, 'EcomaxxDialogOpen')
        rmappdata(window, 'EcomaxxDialogOpen');
    end
end