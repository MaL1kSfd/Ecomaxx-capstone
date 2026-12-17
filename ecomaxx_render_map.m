function overlays = ecomaxx_render_map(ax, map)
    [height, width] = size(map.floorMap);
    asset = fullfile(fileparts(mfilename('fullpath')), 'assets', 'maps', 'apartmentPXL.png');
    overlays.foreground = [];
    if isfile(asset)
        [rgb, ~, alpha] = imread(asset);
        % Image XData/YData locate pixel centers, not outside edges.
        pixel = width / size(rgb, 2);
        assert(height / size(rgb, 1) == pixel, 'Artwork and map aspect ratios differ.');
        background = image(ax, 'XData', [pixel/2, width-pixel/2], ...
            'YData', [pixel/2, height-pixel/2], 'CData', rgb);
        % The sofa crest projects up to 15 pixels into the otherwise clear
        % lane above it. Keep those painted pixels visible over the player.
        crest = false(size(rgb, 1), size(rgb, 2));
        crest(826:835, 1136:1175) = true;
        crest(836:840, 1131:1185) = true;
        overlays.foreground = image(ax, 'XData', background.XData, ...
            'YData', background.YData, 'CData', rgb, 'AlphaData', double(crest));
        if ~isempty(alpha)
            background.AlphaData = double(alpha) / double(intmax(class(alpha)));
        end
    else
        drawFallback(ax, map);
    end
    ax.Color = [0 0 0];

    % Create overlays once, before the player, and toggle their visibility.
    cols = 0:width;
    rows = 0:height;
    x = [cols; cols; nan(size(cols))];
    y = [zeros(size(cols)); height*ones(size(cols)); nan(size(cols))];
    u = [zeros(size(rows)); width*ones(size(rows)); nan(size(rows))];
    v = [rows; rows; nan(size(rows))];
    overlays.grid = line(ax, [x(:); u(:)], [y(:); v(:)], ...
        'Color', [0.65 0.65 0.65], 'LineWidth', 0.5, 'Visible', 'off');
    overlays.collision = maskImage(ax, map.collisionMap, [240 65 65]);
    overlays.interaction = maskImage(ax, map.interactionMap ~= 0, [25 225 210]);
end

function h = maskImage(ax, mask, color)
    [height, width] = size(mask);
    rgb = repmat(reshape(uint8(color), 1, 1, 3), height, width);
    h = image(ax, 'XData', [0.5 width-0.5], 'YData', [0.5 height-0.5], ...
        'CData', rgb, 'AlphaData', 0.4 * double(mask), 'Visible', 'off');
end

function drawFallback(ax, map)
    % RGB rows correspond to the permanent layer IDs in ecomaxx_ids, plus one.
    floors = uint8([37 46 50;       % outside
                    201 168 127;    % wood
                    178 207 205;    % tile
                    117 151 129;    % carpet
                    229 193 113]);  % threshold
    objects = uint8([0 0 0;         % transparent
                     70 78 86;      % wall
                     117 144 190;   % bed
                     60 122 112;     % sofa
                     144 96 64;     % table
                     211 222 230;   % fridge
                     95 100 112;    % stove
                     104 171 197;   % sink
                     133 193 213;   % shower
                     139 155 180;   % washer
                     44 53 70;      % TV
                     243 205 105;    % lamp
                     116 85 72;     % computer desk
                     215 210 197;   % toilet
                     164 151 157;   % microwave
                     92 82 88;      % oven
                     211 179 114;   % entrance
                     158 99 86;     % chair
                     160 153 146]); % counter
    [height, width] = size(map.floorMap);
    x = [0.5, width - 0.5];
    y = [0.5, height - 0.5];
    image(ax, 'XData', x, 'YData', y, 'CData', tileColors(map.floorMap, floors));
    image(ax, 'XData', x, 'YData', y, 'CData', tileColors(map.objectMap, objects), ...
          'AlphaData', map.objectMap ~= 0);
end

function rgb = tileColors(layer, palette)
    [height, width] = size(layer);
    rgb = reshape(palette(double(layer(:)) + 1, :), height, width, 3);
end