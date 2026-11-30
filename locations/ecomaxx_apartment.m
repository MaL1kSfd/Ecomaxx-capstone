function apartment = ecomaxx_apartment()
    % Tilemap dimensions
    mapHeight = 24;
    mapWidth = 18;
    
    % Tilemap Layers
    floorMap = zeros(mapHeight, mapWidth);
    objectMap = zeros(mapHeight, mapWidth);
    collisionMap = false(mapHeight, mapWidth);
    interactionMap = zeros(mapHeight, mapWidth);
    roomMap = zeros(mapHeight, mapWidth);

    apartment.name = "Apartment";

end