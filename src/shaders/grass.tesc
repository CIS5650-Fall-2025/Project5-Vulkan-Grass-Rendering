#version 450
#extension GL_ARB_separate_shader_objects : enable

layout(vertices = 1) out;

layout(set = 0, binding = 0) uniform CameraBufferObject {
    mat4 view;
    mat4 proj;
} camera;

// DONE: Declare tessellation control shader inputs and outputs

layout(location = 0) in vec4[] in_v0;
layout(location = 1) in vec4[] in_v1;
layout(location = 2) in vec4[] in_v2;
layout(location = 3) in vec4[] in_up;

layout(location = 0) out vec4[] out_v0;
layout(location = 1) out vec4[] out_v1;
layout(location = 2) out vec4[] out_v2;
layout(location = 3) out vec4[] out_up;

void main() {
	// Don't move the origin location of the patch
    gl_out[gl_InvocationID].gl_Position = gl_in[gl_InvocationID].gl_Position;

	// DONE: Write any shader outputs

    out_v0[gl_InvocationID] = in_v0[gl_InvocationID];
    out_v1[gl_InvocationID] = in_v1[gl_InvocationID];
    out_v2[gl_InvocationID] = in_v2[gl_InvocationID];
    out_up[gl_InvocationID] = in_up[gl_InvocationID];

    // Calculate the distance from the camera to the current grass blade
    vec3 bladePos = vec3(gl_in[gl_InvocationID].gl_Position);
    vec3 cameraPos = vec3(inverse(camera.view)[3]); 
    float dist = length(bladePos - cameraPos);

    // Tessellate - determine level of detail depending on distance
    float tessLevel;
    if (dist < 10.0) {
        // Blades closer to the camera have a higher value = smoother curve
        tessLevel = 20.0; 
    } else if (dist < 20.0) {
        // Blades slightly farther have a lower tessellation value = rougher curve
        tessLevel = 10.0; 
    } else {
        // Blades farthest from the camera have the lowest value = roughest curve
        tessLevel = 5.0; 
    }

    // DONE: Set level of tesselation
    gl_TessLevelInner[0] = tessLevel;
    gl_TessLevelInner[1] = tessLevel;

    gl_TessLevelOuter[0] = tessLevel;
    gl_TessLevelOuter[1] = tessLevel;
    gl_TessLevelOuter[2] = tessLevel;
    gl_TessLevelOuter[3] = tessLevel;
}
