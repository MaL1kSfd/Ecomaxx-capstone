function ecomaxx_game()

    playerState = struct('x', 5, 'y', 5, 'speed', 1);

    % Graphics 

    gameWindow = figure(Name = "Ecomaxx|Prototype", KeyPressFcn=@onKeyPress);
    
    mainAx = axes(Parent=gameWindow);
    hold(mainAx, 'on');
    disableDefaultInteractivity(mainAx);
    
    axis(mainAx, "equal");
    axis(mainAx, [0 16 0 12]);
    % axis(mainAx, "off");

    worldMap = [
        
        2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2;
        2 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2;
        2 1 1 1 2 2 2 1 1 1 1 1 1 1 1 2;
        2 1 1 1 2 1 1 1 1 2 2 2 1 1 1 2;
        2 1 1 1 2 1 1 1 1 2 1 1 1 1 1 2;
        2 1 1 1 2 1 1 1 1 2 1 1 1 1 1 2;
        2 1 1 1 2 1 1 1 1 2 1 1 1 1 1 2;
        2 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2;
        2 1 1 1 2 2 2 2 1 1 1 2 2 2 2 2;
        2 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2;
        2 1 1 1 1 1 1 1 1 1 1 1 1 1 1 2;
        2 2 2 2 2 2 2 2 2 2 2 2 2 2 2 2;
        
        ];

    imagesc(mainAx, worldMap, XData = [0.5 15.5], YData = [0.5 11.5]);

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