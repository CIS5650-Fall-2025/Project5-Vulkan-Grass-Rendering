#version 450
#extension GL_ARB_separate_shader_objects : enable

layout(set = 0, binding = 0) uniform CameraBufferObject {
    mat4 view;
    mat4 proj;
} camera;

// DONE: Declare fragment shader inputs
layout(location = 0) in vec3 fsNor;
layout(location = 1) in float fsPosY;

layout(location = 0) out vec4 outColor;

void main() {
    // DONE: Compute fragment color
    vec3 light = vec3(0.0, 1.0, 0.0);
    float diffuseTerm = dot(normalize(fsNor), normalize(light));

    vec3 green1;
    vec3 green2;

    // More blue-green at the blade base
    green1 = vec3(0.047f, 0.412f, 0.471f);

    // Lighter green at the blade tip
    green2 = vec3(0.302f, 0.851f, 0.451f);

    vec3 green = mix(green1, green2, fsPosY);

    outColor = vec4(green * (1.f + diffuseTerm), 1.0);
}
