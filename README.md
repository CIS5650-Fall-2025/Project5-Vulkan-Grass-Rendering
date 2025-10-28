Vulkan Grass Rendering
==================================

**University of Pennsylvania, CIS 565: GPU Programming and Architecture, Project 5**

* Yuning Wen
* Tested on: Windows 11, i9-12900H @ 2.50GHz 16GB, NVIDIA GeForce RTX 3060 Laptop GPU (Personal Laptop)

### README

#### **Intro**

This project is an implementation of the paper, [Responsive Real-Time Grass Rendering for General 3D Scenes](https://www.cg.tuwien.ac.at/research/publications/2017/JAHRMANN-2017-RRTG/JAHRMANN-2017-RRTG-draft.pdf).

![result](./results/result.gif)

It is just a simple implementation with the following features:

* Representing Grass as Bezier Curves with three control points

* Simulating Forces including Gravity, Recovery of the grass, and Wind

* Culling Tests for three cases: orientation culling; view-frustum culling; distance culling

* LOD or different Level of Detail, which means grass has different level of tessellation details based on the distance from camera

#### **Features Incrementation**

* **Basic grass rendering with no simulating forces and no culling tests**

    ![basic](./results/basic.gif)

    This is the basic grass rendered by Vulkan using bezier curve with three control points. Currently no forces or culling tests are applied to the grass.

* **With simulating forces**

    ![force](./results/force.gif)

    In this stage, in total three forces are applied to the grass: gravity, recovery that is trying to drag the grass back to origin, and the wind that disturb the gras

* **Orientation culling**

    ![orientation](./results/orientation.gif)

    By adding orientation culling test, very thin blades that are perpendicular to the view vector will be culled out and not rendered.

    Only orientation culling test added to this gif among all three tests.

* **View-frustum culling**

    ![frustum](./results/frustum.gif)

    By adding view-frustum culling test, if the blade has all it's three control points outside of the view-frustum, it will be culled out and not rendered. A tolerance of 0.01 is also added as a "white space" of the frustum at the edge of the window.

    Only view-frustum culling test added to this gif among all three tests.

* **Distance culling**

    ![distance](./results/distance.gif)

    By adding distance culling test, if the blades are too far away from the camera, they will be partially culled out and not rendered. The "partially" part is done by calculating a floor threshold based on number of groups and the blades' distance, and then remove blades with rule `idx % numGroup >= threshold`.

    Only distance culling test added to this gif among all three tests.

* **LOD**

    ![LOD](./results/LOD.gif)

    By using levels of detail, blades closer to the camera may have a higher level of detail, while those farther away have a lower level of detail. In my application, this means a larger number of tessellation levels in the vertical direction, or the $u$ direction, for blades near the camera, and a smaller number for those farther away.

    In this gif, a modified version with less blades and smaller parameters are used to show the result of LOD. Not the final version. Also, none of the three culling tests are applied.

* **Final result**

    ![final](./results/final.gif)

    This is the final result with all forces and culling tests added and also LOD applied to the basic grass rendering. Only a simple directional light is applied to this scene, with small modification made to make the blades brighter at the middle and darker around the edges.

#### **Performance Analysis**

* **Varying numbers of grass blades**

    In order to reduce random influences, I perform similar zoom-in and zoom-out operations from one corner of the square, using a consistent upward angle and zooming speed. Therefore, the only variable is the number of grass blades. The chart below records the average FPS in relation to the number of blades:

    ![fps](./results/numBlades.png)

    Here I have all three culling tests applied at all the time and also with LOD applied. Within this case, as the number of blades increases, the average frame per seconds decreases.

* **Improvement with culling tests**

    Similar to the analysis part above, I still perform similar zoom-in and zoom-out operations from one corner of the square, using a consistent upward angle and zooming speed. This time, I'll fix the number of blades to a certain amount, and then record the average FPS with different settings of the culling tests. The chart below records the average FPS when applying different culling tests:

    ![culling](./results/cullingTests.png)

    From this chart, we may see that all three tests more or less have some improvements compare to the one with no culling test. And with all three perform together, the result average frame per second is the highest, which we may assume to be the best among all.