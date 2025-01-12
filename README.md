<h1 align="center">Vulkan Grass Rendering </h1>
==================================

**University of Pennsylvania, CIS 565: GPU Programming and Architecture, Project 5**

* Nadine Adnane
* Tested on: (TODO) Windows 22, i7-2222 @ 2.22GHz 22GB, GTX 222 222MB (Moore 2222 Lab)

## Introduction
This project is my first exploration of the Vulkan API. Vulkan is a graphics and compute API that allows for high-efficiency, cross-platform access to GPUs. Vulkan is currently the industry's only open standard modern GPU API, allowing developers to write applications that are portable to a wide variety of platforms, and it includes the latest graphics technologies such as ray tracing.

In this project, I set out to implement a grass simulator and renderer using Vulkan. The basic idea is to use compute shaders to perform physics calculations on Bezier curves, which are used to represent the individual grass blades of the final scene.

## Build Instructions
<details><summary> 
Click here for details on how to run this project.
</summary>
    

This project was developed using Vulkan SDK version 1.3.296 and Visual Studio 2019, and was tested on a laptop with the following specs:

* **Machine:** ASUS ROG Zephyrus M16 
* **OS:** Windows 11
* **Processor:** 12th Gen Intel(R) Core(TM) i9-12900H, 2500 Mhz, 14 Core(s), 20 Logical Processor(s) 
* **GPU:** NVIDIA GeForce RTX 3070 Ti Laptop GPU

The project can be built using CMake 3.30.3. 
1. Set the source code path to the root folder of the project, "Project5-Vulkan-Grass-Rendering". 
2. Then, create a new folder in the root folder of the project called "build". 
3. Set the build path to the folder you've just created, "Project5-Vulkan-Grass-Rendering/build"
    <p align="center"><img src="img/cmake.png" width=500>
    </p>
4. Press "Configure". Select "Visual Studio 16 2019" as the project generator. Then, press "Finish":
    <p align="center"><img src="img/cmake2.png" width=500>
</p>

5. Press "Generate". If CMake was successful, you should now see a Visual Studio project, "cis565_project5_vulkan_grass_rendering.sln" in the build folder you created.
    <p align="center"><img src="img/cmake3.png" width=300>
    </p>
    
</details>


## Grass

## Force Simulation

## Grass Blade Culling

## Tessellation

## Performance

### Baseline

### With Tessellation

## References
* [Vulkan.org](https://www.vulkan.org/) 
* [NVIDIA Developer - Vulkan](https://developer.nvidia.com/vulkan)
* [IBM - Open Standard vs. Open Source](https://www.ibm.com/think/topics/open-standards-vs-open-source-explanation)