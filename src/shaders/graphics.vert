#version 450

layout(location = 0) in vec3 fsNormal;
layout(location = 1) in vec3 fsWorldPos;

layout(location = 0) out vec4 outColor;

void main()
{
    vec3 N = normalize(fsNormal);
    vec3 L = normalize(vec3(0.3, 1.0, 0.2));
    float ndotl = max(dot(N, L), 0.0);

    vec3 grassBase = vec3(0.12, 0.42, 0.12);
    vec3 color = grassBase * (0.35 + 0.65 * ndotl);

    outColor = vec4(color, 1.0);
}
