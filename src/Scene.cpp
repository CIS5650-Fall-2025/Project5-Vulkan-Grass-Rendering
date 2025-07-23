#include "Scene.h"
#include "BufferUtils.h"

Scene::Scene(Device* device) : device(device) {
    BufferUtils::CreateBuffer(device, sizeof(Time), VK_BUFFER_USAGE_UNIFORM_BUFFER_BIT, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT, timeBuffer, timeBufferMemory);
    vkMapMemory(device->GetVkDevice(), timeBufferMemory, 0, sizeof(Time), 0, &mappedData);
    memcpy(mappedData, &time, sizeof(Time));
}



const std::vector<Model*>& Scene::GetModels() const {
    return models;
}

const std::vector<Blades*>& Scene::GetBlades() const {
  return blades;
}

void Scene::AddModel(Model* model) {
    models.push_back(model);
}

void Scene::AddBlades(Blades* blades) {
  this->blades.push_back(blades);
}


void Scene::AddModelAt(const std::pair<int, int>& key, Model* model) {
    modelMap[key] = model;
    models.push_back(model);
}

void Scene::AddBladesAt(const std::pair<int, int>& key, Blades* bladesPtr) {
    bladesMap[key] = bladesPtr;
    blades.push_back(bladesPtr);
}

void Scene::RemoveModelAt(const std::pair<int, int>& key) {
    if (modelMap.count(key)) {
        Model* model = modelMap[key];
        models.erase(std::remove(models.begin(), models.end(), model), models.end());
        //delete model;
        modelMap.erase(key);
    }
}

void Scene::RemoveBladesAt(const std::pair<int, int>& key) {
    if (bladesMap.count(key)) {
        Blades* b = bladesMap[key];
        blades.erase(std::remove(blades.begin(), blades.end(), b), blades.end());
        delete b;
        bladesMap.erase(key);
    }
}




float Scene::GetFPS() const { return fps; }

const Time& Scene::GetTime() const { return time; }


void Scene::UpdateTime() {
    high_resolution_clock::time_point currentTime = high_resolution_clock::now();
    duration<float> nextDeltaTime = duration_cast<duration<float>>(currentTime - startTime);
    startTime = currentTime;

    time.deltaTime = nextDeltaTime.count();
    time.totalTime += time.deltaTime;

    memcpy(mappedData, &time, sizeof(Time));


    // FPS calculation
    frameCounter++;
    timeAccumulator += time.deltaTime;

    if (timeAccumulator >= 0.5f) {
        fps = frameCounter / timeAccumulator;
        frameCounter = 0;
        timeAccumulator = 0.0f;
    }
}

VkBuffer Scene::GetTimeBuffer() const {
    return timeBuffer;
}

Scene::~Scene() {
    vkUnmapMemory(device->GetVkDevice(), timeBufferMemory);
    vkDestroyBuffer(device->GetVkDevice(), timeBuffer, nullptr);
    vkFreeMemory(device->GetVkDevice(), timeBufferMemory, nullptr);
}
