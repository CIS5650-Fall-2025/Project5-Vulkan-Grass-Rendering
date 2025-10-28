#version 450
#extension GL_ARB_separate_shader_objects : enable

layout(vertices = 1) out;

layout(set = 0, binding = 0) uniform CameraBufferObject {
    mat4 view;
    mat4 proj;
} camera;

// TODO: Declare tessellation control shader inputs and outputs
layout(location = 0) in vec4 in_v0[];
layout(location = 1) in vec4 in_v1[];
layout(location = 2) in vec4 in_v2[];
layout(location = 3) in vec4 in_up[];

layout(location = 0) out vec4 out_v0[];
layout(location = 1) out vec4 out_v1[];
layout(location = 2) out vec4 out_v2[];
layout(location = 3) out vec4 out_up[];

void main() {
	// Don't move the origin location of the patch
    gl_out[gl_InvocationID].gl_Position = gl_in[gl_InvocationID].gl_Position;

	// TODO: Write any shader outputs
    out_v0[gl_InvocationID] = in_v0[gl_InvocationID];
    out_v1[gl_InvocationID] = in_v1[gl_InvocationID];
    out_v2[gl_InvocationID] = in_v2[gl_InvocationID];
    out_up[gl_InvocationID] = in_up[gl_InvocationID];

	// TODO: Set level of tesselation

    // LOD, calculate tesselation based on distance, so the Level Of Detail varies
    // Setup
    vec3 camPos = inverse(camera.view)[3].xyz;
    vec3 v0 = in_v0[0].xyz;
    float dist = length(v0 - camPos);
    float range = 50.0;
    float minTess = 4.0;
    float maxTess = 16.0;

    // calculate
    float level = clamp(dist / range, 0.0, 1.0); // range [0.0, 1.0], smaller means closer
    float detail = maxTess - (maxTess - minTess) * level; // closer with more details

    gl_TessLevelInner[0] = detail;
    gl_TessLevelInner[1] = 4.0;
    gl_TessLevelOuter[0] = detail;
    gl_TessLevelOuter[1] = 4.0;
    gl_TessLevelOuter[2] = detail;
    gl_TessLevelOuter[3] = 4.0;
}
