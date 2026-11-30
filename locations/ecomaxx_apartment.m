function apartment = ecomaxx_apartment()
    
    % Tilemap dimensions
    mapWidth = 18;
    mapHeight = 24;
    
    % Tilemap Layers
    apartment.floorMap = zeros(mapHeight, mapWidth);
    apartment.objectMap = zeros(mapHeight, mapWidth);
    apartment.collisionMap = false(mapHeight, mapWidth);
    apartment.interactionMap = zeros(mapHeight, mapWidth);
    apartment.roomMap = zeros(mapHeight, mapWidth);

    apartment.name = "Apartment";

end