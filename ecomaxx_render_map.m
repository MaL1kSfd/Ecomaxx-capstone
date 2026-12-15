function ecomaxx_render_map(ax, map)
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
                     243 205 105]); % lamp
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