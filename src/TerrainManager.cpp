#include "TerrainManager.h"
#include "Image.h"


void TerrainManager::Update(Device* device, VkCommandPool commandPool, Scene* scene, VkImage texture, float cameraX, float cameraZ) {
    int tileX = static_cast<int>(std::round(cameraX / tileSize));
    int tileZ = static_cast<int>(std::round(cameraZ / tileSize));

    int chunkX = tileX / chunkSize;
    int chunkZ = tileZ / chunkSize;

    if (chunkX == prevChunkX && chunkZ == prevChunkZ)
        return;

    printf("Moved into new chunk: (%d, %d), queuing terrain generation...\n", chunkX, chunkZ);
    prevChunkX = chunkX;
    prevChunkZ = chunkZ;

    for (int dz = -activeRadius; dz <= activeRadius; dz++) {
        for (int dx = -activeRadius; dx <= activeRadius; dx++) {
            int currentX = tileX + dx;
            int currentZ = tileZ + dz;
            std::pair<int, int> key = { currentX, currentZ };

            if (terrainTiles.find(key) == terrainTiles.end() && pendingTileQueue_set.find(key) == pendingTileQueue_set.end()) {
                pendingTileQueue_set.insert(key);  // mark as queued
                pendingTileQueue.push(key);   // actually queue
            }
        }
    }
}



void TerrainManager::GeneratePendingTilesPerFrame(Device* device, VkCommandPool commandPool, Scene* scene, VkImage texture, int tilesPerFrame) {
    for (int i = 0; i < tilesPerFrame && !pendingTileQueue.empty(); i++) {
        auto key = pendingTileQueue.front();
        pendingTileQueue.pop();
        pendingTileQueue_set.erase(key);

        int x = key.first;
        int z = key.second;
        float worldX = x * tileSize;
        float worldZ = z * tileSize;



        Terrain* tile = new Terrain(device, commandPool, tileSize, resolution, worldX, worldZ);
        tile->SetTexture(texture);

        for (const auto& pair : terrainTiles) {
            if (pair.second == tile) {
                printf("DUPLICATE terrain pointer being inserted!");
            }
        }

        terrainTiles[key] = tile;
        scene->AddModelAt(key, tile);


        Blades* blades = new Blades(device, commandPool, tileSize, worldX, worldZ);
        scene->AddBladesAt(key, blades);
    }

}




void TerrainManager::CleanupDeletedTiles() {

    for (auto it = deletionQueue.begin(); it != deletionQueue.end(); ) {
        it->second.framesRemaining--;
        if (it->second.framesRemaining <= 0) {
            if (it->second.terrain != nullptr) {

                delete it->second.terrain;
                it->second.terrain = nullptr;  
            }
            
            it = deletionQueue.erase(it);
        }
        else {
            ++it;
        }
    }
}





void TerrainManager::RemoveDistantTiles(Scene* scene, float cameraX, float cameraZ) {
    int camTileX = static_cast<int>(std::round(cameraX / tileSize));
    int camTileZ = static_cast<int>(std::round(cameraZ / tileSize));

    std::vector<std::pair<int, int>> keysToRemove;

    for (const auto& pair : terrainTiles) {
        int dx = pair.first.first - camTileX;
        int dz = pair.first.second - camTileZ;

        if (std::abs(dx) > activeRadius || std::abs(dz) > activeRadius) {
            keysToRemove.push_back(pair.first);
        }
    }

    for (const auto& key : keysToRemove) {
        auto it = terrainTiles.find(key);
        if (it != terrainTiles.end()) {
            scene->RemoveModelAt(key);
            scene->RemoveBladesAt(key);


            deletionQueue.push_back({ key, {it->second, 2} });  // Delay actual delete by 2 frames
            terrainTiles.erase(it);
        }
    }

}




float TerrainManager::GetHeightAt(float x, float z) const {
    for (const auto& pair : terrainTiles) {
        Terrain* tile = pair.second;
        if (tile->Contains(x, z)) {
            return tile->GetHeightAt(x, z);
        }
    }
    return 0.0f;
}


float TerrainManager::GetTileSize() {
    return tileSize;
}



TerrainManager::TerrainManager(float tileSize, int resolution)
    : tileSize(tileSize), resolution(resolution) {}




TerrainManager::~TerrainManager() {
    for (const auto& pair : terrainTiles) {
        delete pair.second;
    }
    terrainTiles.clear();
}

