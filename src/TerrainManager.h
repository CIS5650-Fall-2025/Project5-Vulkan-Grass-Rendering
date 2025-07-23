#pragma once

#include <vector>
#include "Terrain.h"
#include "Scene.h"


struct TerrainToDelete {
    Terrain* terrain;
    int framesRemaining;
};


class TerrainManager {
public:
    float GetHeightAt(float x, float z) const;
    float GetTileSize();

    TerrainManager(float tileSize, int resolution);
    ~TerrainManager();

    void Update(Device* device, VkCommandPool commandPool, Scene* scene, VkImage texture, float cameraX, float cameraZ);
    void RemoveDistantTiles(Scene* scene, float cameraX, float cameraZ);
    
    void GeneratePendingTilesPerFrame(Device* device, VkCommandPool commandPool, Scene* scene, VkImage texture, int tilesPerFrame);

    void CleanupDeletedTiles();

private:
    //std::vector<Terrain*> terrainTiles; //a list of pointers to all the Terrain tiles we generated

    //Stores the tiles that are already generated.
    std::unordered_map<std::pair<int, int>, Terrain*, pair_hash> terrainTiles;

    //Controls the order in which tiles will be generated: spread the generation across frames to avoid stuttering.
    std::queue<std::pair<int, int>> pendingTileQueue;              // For order

    //Quickly check if a tile is already scheduled to be generated.
    //Enable using .find()
    std::unordered_set<std::pair<int, int>, pair_hash> pendingTileQueue_set; // For fast lookup

    std::vector<std::pair<std::pair<int, int>, TerrainToDelete>> deletionQueue;

    int prevChunkX = INT32_MAX;
    int prevChunkZ = INT32_MAX;
    // Generates a square grid of tiles centered on the camera (size: (2 * activeRadius + 1)^2)
    int activeRadius = 1;
    // → we want to generate terrain tiles in a 7×7 area around the camera (49 tiles total).

    // The terrain update only happens when the camera crosses a boundary of this size
    int chunkSize = 1;
    // → we only check/update the scene when the camera crosses into a *new 3×3 tile block*.

    float tileSize; //how big each square terrain tile
    int resolution; // how many subdivisions per tile
};
