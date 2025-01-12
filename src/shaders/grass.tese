#version 450
#extension GL_ARB_separate_shader_objects : enable

layout(quads, equal_spacing, ccw) in;

layout(set = 0, binding = 0) uniform CameraBufferObject {
    mat4 view;
    mat4 proj;
} camera;

// DONE: Declare tessellation evaluation shader inputs and outputs
layout(location = 0) in vec4 in_v0[];
layout(location = 1) in vec4 in_v1[];
layout(location = 2) in vec4 in_v2[];
layout(location = 3) in vec4 in_up[];

layout(location = 0) out vec3 fsNor;
layout(location = 1) out float fsPosY;

void main() {
    float u = gl_TessCoord.x;
    float v = gl_TessCoord.y;

	// DONE: Use u and v to parameterize along the grass blade and output positions for each vertex of the grass blade
    vec3 v0 = in_v0[0].xyz;
    vec3 v1 = in_v1[0].xyz;
    vec3 v2 = in_v2[0].xyz;

    float direction = in_v0[0].w;
    float width = in_v2[0].w;
    
    // Calculate De Casteljau's Algorithm
    vec3 t1 = vec3(cos(direction), 0.0, -sin(direction)); 
    vec3 a = v0 + v * (v1 - v0); 
    vec3 b = v1 + v * (v2 - v1); 
    vec3 c = a + v * (b - a); 
    vec3 c0 = c - width * t1;
    vec3 c1 = c + width * t1;
    vec3 t0 = normalize(b - a); 

    float t;
    vec3 pos;
    float threshold = 0.0;
    t = 0.5 + (u - 0.5) * (1 - (max(v - threshold, 0) / (1 - threshold)));
    pos = (1 - t) * c0 + t * c1;

    fsNor = normalize(cross(t0, t1));
    fsPosY = pos.y;
    gl_Position = camera.proj * camera.view * vec4(pos, 1.0);
}
