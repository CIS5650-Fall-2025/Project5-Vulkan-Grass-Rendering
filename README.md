<h1 align="center">Vulkan Grass Rendering </h1>

<p align="center"><small><b>University of Pennsylvania, CIS 565: GPU Programming and Architecture, Project 5</small></b></p>

---

<p align="center"><img src="img/pretty_result.gif" width=500>
</p>

<!--#### Nadine Adnane-->
<!-- * [LinkedIn](https://www.linkedin.com/in/nadnane/)-->
 
<!--* tested on a laptop with the following specs: -->

<!--* **Machine:** ASUS ROG Zephyrus M16 -->
<!--* **OS:** Windows 11-->
<!--* **Processor:** 12th Gen Intel(R) Core(TM) i9-12900H, 2500 Mhz, 14 Core(s), 20 Logical Processor(s) -->
<!--* **GPU:** NVIDIA GeForce RTX 3070 Ti Laptop GPU-->

## Introduction
This project is my first exploration of the Vulkan API. Vulkan is a graphics and compute API that allows for high-efficiency, cross-platform access to GPUs. Vulkan is currently the industry's only open standard modern GPU API, allowing developers to write applications that are portable to a wide variety of platforms, and it includes the latest graphics technologies such as ray tracing.

In this project, I set out to implement a grass simulator and renderer using Vulkan. The basic idea is to use compute shaders to perform physics calculations on Bezier curves, which are used to represent the individual grass blades of the final scene. This project is an implementation of the paper, [Responsive Real-Time Grass Rendering for General 3D Scenes](https://www.cg.tuwien.ac.at/research/publications/2017/JAHRMANN-2017-RRTG/JAHRMANN-2017-RRTG-draft.pdf) by Klemens Jahrmann and Michael Wimmer. Culling and tessellation techniques are employed to optimize the performance of the simulation. Culling is performed on grass blades which are not visible to the camera and thus would be a waste of resources to render. The rest of the blades are rendered by the graphics pipeline, complete with vertex, fragment and tessellation shaders. The vertex shader transforms Bezier control points, the tessellation shaders dynamically create the grass geometry from the Bezier curves, and the fragment shader is used to shade the grass blades.

## Build Instructions
<details open><summary> 
Click here for details on how to build and run this project.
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
6. Open the project in Visual Studio 2019.
7. In the Solution Explorer, set "vulkan_grass_rendering" as the startup project by right-clicking the project and selecting "Set as Startup Project", as shown below:
    <p align="center"><img src="img/visual_studio.png" width=600>
</p>
8. Set the build mode to "Release" and press the green arrow to run the project.
    <p align="center"><img src="img/visual_studio2.png" width=300>
</p>
  

</details>


## Grass Rendering

## Force Simulation
* Gravity
* Recovery 
* Wind 
* Total Force 

## Culling
* Orientation culling
* View-frustum culling
* Distance culling

## Tessellation
Distance-based LOD Tessellation

## Performance Analysis
The performance analysis is where you will investigate how...

Your renderer handles varying numbers of grass blades
The improvement you get by culling using each of the three culling tests

### Baseline

### Culling

### Tessellation

## Bloopers, Extras, & Final Thoughts
Overall, I really enjoyed implementing this project. 


## Meet the Dev! :wave:
<p align="center">
<img src="img/nadine.png" width=200px>

<p align="center">Hi, I'm Nadine! :)</br>
Questions? Comments? Just want to say hi back?</br>
Contact me here: </br>
<a href="nadnane@seas.upenn.edu">Email </a>  | 
<a href="https://www.linkedin.com/in/nadnane/"> LinkedIn </a>
</p>

## References
* [Vulkan.org](https://www.vulkan.org/) 
* [NVIDIA Developer - Vulkan](https://developer.nvidia.com/vulkan)
* [IBM - Open Standard vs. Open Source](https://www.ibm.com/think/topics/open-standards-vs-open-source-explanation)
* [Responsive Real-Time Grass Rendering for General 3D Scenes](https://www.cg.tuwien.ac.at/research/publications/2017/JAHRMANN-2017-RRTG/JAHRMANN-2017-RRTG-draft.pdf) 
* [Official Vulkan documentation](https://www.khronos.org/registry/vulkan/)
* [Tessellation tutorial](https://ogldev.org/www/tutorial30/tutorial30.html)