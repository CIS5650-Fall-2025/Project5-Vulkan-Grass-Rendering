#version 450

// Per-blade vertex attributes; locations (0..3) match Blade::getAttributeDescriptions().
layout(location = 0) in vec4 in_v0; // xyz = base pos, w = direction angle
layout(location = 1) in vec4 in_v1; // xyz = bezier mid, w = height
layout(location = 2) in vec4 in_v2; // xyz = guide,      w = width
layout(location = 3) in vec4 in_up; // xyz = up vec,     w = stiffness

// Pass-through to tessellation control; Vulkan requires explicit locations.
layout(location = 0) out vec4 v0;
layout(location = 1) out vec4 v1;
layout(location = 2) out vec4 v2;
layout(location = 3) out vec4 up;

// Camera & model UBOs — same layout as your graphics pipeline.
layout(set = 0, binding = 0) uniform CameraUBO {
    mat4 view;
    mat4 proj;
    vec4 camPos;
} cameraUBO;

layout(set = 1, binding = 0) uniform ModelUBO {
    mat4 model;
} modelUBO;

void main()
{
    // Forward attributes (TCS sees arrays of these).
    v0 = in_v0;
    v1 = in_v1;
    v2 = in_v2;
    up = in_up;

    // gl_Position is not used by tessellation, but define it to be well-formed.
    gl_Position = cameraUBO.proj * cameraUBO.view * modelUBO.model
                * vec4(in_v0.xyz, 1.0);
}
