#version 450
#extension GL_ARB_separate_shader_objects : enable

layout(set = 0, binding = 0) uniform CameraBufferObject {
    mat4 view;
    mat4 proj;
} camera;

// TODO: Declare fragment shader inputs
layout(location = 0) in vec3 fragNormal;
layout(location = 1) in vec3 fragPos;
layout(location = 2) in vec2 fragUV;

layout(location = 0) out vec4 outColor;

void main() {
    // TODO: Compute fragment color
    vec3 lightDir = normalize(vec3(0.2, 0.5, 0.3));
    float lighting = dot(normalize(fragNormal), lightDir);
    lighting = clamp(lighting, 0.1, 1.0);

    vec3 bottomColor = vec3(0.2, 0.6, 0.2);
    vec3 topColor = vec3(0.4, 0.9, 0.4);
    vec3 baseColor = mix(bottomColor, topColor, fragUV.x); // change from bottom to top using u
    float edgeFactor = 1.0 - abs(fragUV.y - 0.5) * 2.0; // middle bright and edge dark using v, result value range [0.0, 1.0]
    edgeFactor = edgeFactor * 0.5 + 0.5; // change range to [0.5, 1.0]

    outColor = vec4(baseColor * edgeFactor * lighting, 1.0);
}
