#version 450
#extension GL_ARB_separate_shader_objects : enable

layout(quads, equal_spacing, ccw) in;

layout(set = 0, binding = 0) uniform CameraBufferObject {
    mat4 view;
    mat4 proj;
} camera;

// TODO: Declare tessellation evaluation shader inputs and outputs
layout(location = 0) in vec4 in_v0[];
layout(location = 1) in vec4 in_v1[];
layout(location = 2) in vec4 in_v2[];
layout(location = 3) in vec4 in_up[];

layout(location = 0) out vec3 fragNormal;
layout(location = 1) out vec3 fragPos;
layout(location = 2) out vec2 fragUV;

float computeT(float u, float v) {
    // change to different equations mentioned in section 6.3 in the paper
    return u + v / 2.0 - u * v;
}

void main() {
    float u = gl_TessCoord.x;
    float v = gl_TessCoord.y;

	// TODO: Use u and v to parameterize along the grass blade and output positions for each vertex of the grass blade
    vec4 v0 = in_v0[0];
    vec4 v1 = in_v1[0];
    vec4 v2 = in_v2[0];
    vec4 up = in_up[0];

    float orientation = v0.w;
    float width = v2.w;
    fragUV = gl_TessCoord.xy;

    // De Casteljau¡¯s Algorithm
    // Bezier interpolation
    vec3 a = mix(v0.xyz, v1.xyz, u);
    vec3 b = mix(v1.xyz, v2.xyz, u);
    vec3 c = mix(a, b, u);

    // calculate t1 (front) first before calculating c0 and c1
    vec3 t1 = normalize(cross(up.xyz, vec3(cos(orientation), 0.0, sin(orientation))));
    vec3 c0 = c - width * t1;
    vec3 c1 = c + width * t1;

    vec3 t0 = normalize(b - a);
    fragNormal = normalize(cross(t0, t1));
    float t = computeT(u, v);
    fragPos = mix(c0, c1, t);
    gl_Position = camera.proj * camera.view * vec4(fragPos, 1.0);
}
