#version 450
// A ribbon built from a quadratic Bezier along 'u' and a width 'v'.
layout(quads, equal_spacing, cw) in;

// Match locations coming from TCS
layout(location = 0) in  vec4 v0_in[];
layout(location = 1) in  vec4 v1_in[];
layout(location = 2) in  vec4 v2_in[];
layout(location = 3) in  vec4 up_in[];

// Outputs to the fragment shader
layout(location = 0) out vec3 fsNormal;
layout(location = 1) out vec3 fsWorldPos;

// UBOs
layout(set = 0, binding = 0) uniform CameraUBO {
    mat4 view;
    mat4 proj;
    vec4 camPos;
} cameraUBO;

layout(set = 1, binding = 0) uniform ModelUBO {
    mat4 model;
} modelUBO;

vec3 bezier2(vec3 p0, vec3 p1, vec3 p2, float t) {
    vec3 a = mix(p0, p1, t);
    vec3 b = mix(p1, p2, t);
    return mix(a, b, t);
}

void main()
{
    // One control point per patch.
    vec4 V0 = v0_in[0];
    vec4 V1 = v1_in[0];
    vec4 V2 = v2_in[0];
    vec4 UP = up_in[0];

    float height = V1.w;
    float width  = V2.w;
    float angle  = V0.w;

    // Local frame from stored attributes
    vec3 up    = normalize(UP.xyz);
    vec3 dir   = normalize(vec3(cos(angle), 0.0, sin(angle)));
    vec3 right = normalize(cross(up, dir + 1e-5));

    // Quadratic bezier along blade axis (slight forward bend using 'dir' & stiffness).
    float stiffness = max(UP.w, 1.0);
    vec3 p0 = V0.xyz;
    vec3 p1 = p0 + up * (0.5 * height) + dir * (0.15 * height / stiffness);
    vec3 p2 = p0 + up * height;

    float u = gl_TessCoord.x;             // along height  [0..1]
    float v = gl_TessCoord.y;             // across width  [0..1] -> [-1..+1]
    float side = (v - 0.5) * 2.0;

    // Center of the ribbon at this (u)
    vec3 center = bezier2(p0, p1, p2, u);

    // Taper toward tip
    float w = width * (1.0 - u);

    vec3 objectPos = center + right * (side * w);

    // Derivatives for a reasonable normal
    const float eps = 1e-3;
    vec3 du = bezier2(p0, p1, p2, clamp(u + eps, 0.0, 1.0)) -
              bezier2(p0, p1, p2, clamp(u - eps, 0.0, 1.0));
    vec3 dv = right * width;
    vec3 n  = normalize(cross(du, dv));

    // To world
    vec4 world = modelUBO.model * vec4(objectPos, 1.0);
    fsWorldPos = world.xyz;
    fsNormal   = normalize(mat3(modelUBO.model) * n);

    gl_Position = cameraUBO.proj * cameraUBO.view * world;
}
