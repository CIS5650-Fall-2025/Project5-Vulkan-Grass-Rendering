Vulkan Grass Rendering
==================================

**University of Pennsylvania, CIS 565: GPU Programming and Architecture, Project 5**

* Jefferson Koumba Moussadji Lu
* Tested on: Personal Laptop, Windows 11 Home, Intel® Core™ i9-14900HX @ 2.22GHz (24 Cores), 32GB RAM, Nvidia GeForce RTX 4090 (16GB, SM 8.9)

<p align="center">
  <img src="img/grass_render1.png" />
  <h1 align="center"><b>Grass rendering</b></h1>
</p>

<p align="center">
  <img src="img/grass_render2.png" />
  <h1 align="center"><b></b></h1>
</p>

<p align="center">
  <img src="img/grass.gif" />
  <h1 align="center"><b></b></h1>
</p>

<p align="center">
  <img src="img/grass2.gif" />
  <h1 align="center"><b></b></h1>
</p>

<p align="center">
  <img src="img/grass_basic.gif" />
  <h1 align="center"><b></b></h1>
</p>

### Overview

This project simulates and renders an animated field of grass in real time using Vulkan. Each grass blade is modeled as a thin Bezier curve that can bend and sway under forces like wind and gravity. The entire simulation and rendering are performed on the GPU using modern Vulkan features – including compute shaders for physics and tessellation shaders for smoothly rendering curved blades. The result is a lively patch of grass that moves realistically with physics, entirely driven by GPU computation.

What makes this project exciting is how it leverages GPU-driven techniques to achieve dynamic, interactive visuals. The grass blades respond to a virtual wind and gravity, all computed in a Vulkan compute shader each frame. The geometry of the blades is generated on-the-fly with tessellation, meaning we don't store tons of vertices for each blade – the GPU fills in the curved shape for us. We also use GPU culling and indirect drawing, so the CPU doesn’t have to issue draw calls for every blade. All these pieces come together to create a complex animation that runs efficiently by harnessing Vulkan’s low-level control and parallelism.

### Features Implemented

- Dynamic Bezier-based blade generation: Each grass blade is defined by a few control points (e.g. base, middle, tip), forming a cubic Bezier curve. This compact representation allows the blade to curve naturally. The Tessellation shaders use these control points to generate a smooth curved surface for each blade at render time, so blades appear rounded and bend smoothly.

- Compute shader physics simulation: A Vulkan compute shader updates the grass animation entirely on the GPU. Every frame, it applies physical forces to each blade’s control points:

* Gravity: pulls blades downward and slightly towards the ground.

* Recovery (stiffness): a spring-like force that pulls blades back toward their upright rest position, so they don't just flop over.

* Wind: a procedurally generated force that varies over time (simulating gusts). Wind causes oscillation and fluttering of the grass. It’s often implemented with a sine wave over time and a bit of Perlin noise to make movement irregular.

These forces are summed to update each blade’s shape and orientation each frame. Because this is in a compute shader, thousands of blades are updated in parallel, and no CPU intervention is needed for the physics.

- GPU-driven indirect drawing: We utilize indirect draw calls (vkCmdDrawIndirect) so that the GPU decides how many grass blades to draw each frame. The compute shader writes the actual number of visible blades (and their data) into a buffer. The graphics pipeline then reads that and draws that many blades without the CPU having to issue a new draw call for each blade or each frame. This keeps the rendering fully GPU-driven and efficient, especially when culling is performed (see next point).

- Grass culling (distance, frustum, orientation): To maintain high performance with tens of thousands of blades, the compute shader also performs culling to skip rendering blades that would hardly be visible:

* Distance culling: Blades far away from the camera can be thinned out or not drawn at all, since distant grass contributes less to the scene detail. We bucket blades by distance and cull a percentage of them in far distance ranges.

* Frustum culling: Blades outside the camera’s view frustum are removed entirely from the draw. The compute shader transforms blade positions to camera space and flags those outside the view volume so they won’t be drawn.

* Orientation culling: Blades that are nearly edge-on to the camera (e.g. the blade’s thin side is facing the viewer) are also culled because a blade seen from the side has negligible visible area. By removing blades with unfavorable orientation relative to the view, we save work with little visual impact.

These culling steps dramatically reduce the number of blades that the fragment shader and tessellation have to process, especially in large scenes. The compute shader updates the indirect draw count accordingly, so only the remaining blades are rendered.

- GPU tessellation for blade geometry: Rather than modeling each blade as a mesh of many vertices, we take advantage of Vulkan’s tessellation shaders. The Tessellation Control Shader (TCS) and Tessellation Evaluation Shader (TES) work together to subdivide each blade’s Bezier curve into a set of triangles on the fly. The TCS can decide how many segments to split the curve into (we used a fixed tessellation level, e.g. 8–10, for a nicely smooth curve), and the TES computes the interpolated positions along the Bezier curve for those segments. This means we get detailed curved geometry for each blade without storing it in memory; the GPU computes it procedurally each frame. Tessellation also allows adjusting level of detail if needed (we could tessellate less for far blades, etc., though we used a constant level in this project for simplicity).

- Fragment shading for grass appearance: In the fragment shader, each blade is given a simple green color with basic lighting. We implemented a diffuse Lambertian shading model: using the blade’s normal, a light direction, and a base grass color to compute the lit color. This gives the grass some variation in brightness (brighter on surfaces facing light, darker otherwise) and helps individual blades stand out. The overall color is a lush green that makes the scene look like a grassy field. While simple, this shading is enough to convey the look of grass. We also discard fragments appropriately to ensure the triangular blades look thin (if using alpha to simulate thin blade tips, though in our case the tessellated geometry itself shapes the blade).

- Vulkan pipeline setup (compute & graphics): We created a specialized Vulkan compute pipeline for the physics simulation and a graphics pipeline for rendering the grass. This involved setting up descriptor set layouts for passing data:

* A storage buffer holds all the grass blade data (control points and per-blade parameters) and is bound to the compute shader for reading/writing.

* A uniform buffer holds camera parameters (for culling and for the vertex shader transformations).

* The compute shader writes results (including the updated blade data and the draw count) to buffers that are then consumed by the graphics pipeline.

* The graphics pipeline uses vertex input from a shader storage buffer (via the VK_BUFFER_USAGE_VERTEX_BUFFER_BIT with an empty vertex layout, since our “vertices” are generated in the tessellation stage from the control points data).

We carefully synchronized the compute and graphics pipelines using memory barriers. For example, after the compute shader finishes updating blade data and the indirect draw command buffer, a barrier ensures the GPU flushes those writes so that the graphics pipeline (which runs next) sees the updated data before drawing. This setup was one of the more challenging parts of the project but is essential for correct and efficient rendering.

- Interactive orbit camera: To view the grass from different angles, the application includes an interactive camera (controlled via mouse/keyboard). You can orbit around the scene, zoom in/out, and adjust the view to see the grass from above or at ground level. This helps in observing how the grass moves and how culling works from various viewpoints. The camera feeds its view-projection matrix to the shaders via a uniform buffer, and all culling and rendering responds in real-time as you move the camera.

### Performance Analysis

We benchmarked the application with different numbers of grass blades to see how well it scales. All tests were done with all optimizations enabled (compute culling and indirect draw on). The table below shows the average frame rates achieved for various scene sizes:

| Number of Grass Blades | Frame Rate (FPS) (RTX 4090) |
| ---------------------- | --------------------------: |
| 1,000 blades           |                    ~980 FPS |
| 5,000 blades           |                    ~550 FPS |
| 10,000 blades          |                    ~320 FPS |
| 50,000 blades          |                    ~120 FPS |

Even with 50k blades being simulated and rendered, the system achieves around 100+ FPS on a high-end GPU. The performance generally scales as expected: more blades lead to lower FPS since the GPU has more work (roughly linear decrease in this range). A few key observations:

- GPU-driven culling helps: Without culling, rendering tens of thousands of blades would be much slower. By removing off-screen or distant blades, we save a lot of vertex/tessellation and fragment shading work. This is why even at 50k nominal blades, the effective drawn count is much lower for any given camera view, keeping the frame rate reasonable. In our tests, distance culling provided the biggest boost in crowded scenes (since far-away grass contributes the most to the count).

- Compute shader efficiency: The compute physics and culling pass is very fast, thanks to parallelism. Updating 50k blades’ physics and deciding culling took only a fraction of the frame time. The bottleneck tended to be the rendering (tessellation + fragment shading) rather than the compute step.

- Tessellation cost: Tessellating each blade into curved geometry is the heaviest part of rendering the grass. We used a fixed tessellation level (10 segments per blade), which gives a nice smooth look but means ~10 triangles per blade. At 50k blades that's theoretically up to ~500k small triangles each frame just for grass. The RTX 4090 can handle this, but on weaker GPUs, we might want to reduce tessellation levels or employ level-of-detail scaling (e.g. fewer segments for far blades). Still, the fixed tessellation was acceptable here, and our culling ensured not all blades are drawn at full detail if they’re far away.

Overall, the project demonstrates that GPU-driven approaches can handle a large amount of geometry and simulation. By keeping the CPU out of the per-frame loop and exploiting Vulkan features (compute, tessellation, indirect draw), we maintain high performance even as the scene complexity grows.