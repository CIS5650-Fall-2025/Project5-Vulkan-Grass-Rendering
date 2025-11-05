#version 450
layout(vertices = 1) out;

// Per-vertex inputs arrive as arrays in TCS; keep locations identical to VS outs.
layout(location = 0) in  vec4 v0_in[];
layout(location = 1) in  vec4 v1_in[];
layout(location = 2) in  vec4 v2_in[];
layout(location = 3) in  vec4 up_in[];

// And we must write to per-vertex outputs, indexed with gl_InvocationID.
layout(location = 0) out vec4 v0_out[];
layout(location = 1) out vec4 v1_out[];
layout(location = 2) out vec4 v2_out[];
layout(location = 3) out vec4 up_out[];

// Camera & model UBOs available for LOD decisions.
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
    // Pass-through each per-vertex attribute (one control point).
    v0_out[gl_InvocationID] = v0_in[gl_InvocationID];
    v1_out[gl_InvocationID] = v1_in[gl_InvocationID];
    v2_out[gl_InvocationID] = v2_in[gl_InvocationID];
    up_out[gl_InvocationID] = up_in[gl_InvocationID];

    // Optional: write a defined gl_out position (not used by TE, but valid).
    gl_out[gl_InvocationID].gl_Position = vec4(0.0);

    // Dynamic tessellation based on viewer distance — denser when close.
    vec4 world = modelUBO.model * vec4(v0_in[gl_InvocationID].xyz, 1.0);
    float d = distance(world.xyz, cameraUBO.camPos.xyz);

    // 6..16 segments along the blade (u), 1 segment across (v) — TE uses quads.
    float uSeg = mix(16.0, 6.0, clamp(d / 40.0, 0.0, 1.0));
    float vSeg = 1.0;

    // For quads domain we must set 4 outers + 2 inners.
    gl_TessLevelOuter[0] = uSeg; // v = 0 edge
    gl_TessLevelOuter[1] = vSeg; // u = 1 edge
    gl_TessLevelOuter[2] = uSeg; // v = 1 edge
    gl_TessLevelOuter[3] = vSeg; // u = 0 edge
    gl_TessLevelInner[0] = vSeg; // inner v segments
    gl_TessLevelInner[1] = uSeg; // inner u segments
}
