// a pretend shader, long lines and all: `coulisse src scene.glsl --func sky`
#define HAZE 0.35
vec3 sky(vec3 dir, vec3 sun) { float up = clamp(dir.y, 0.0, 1.0); vec3 c = mix(vec3(0.90, 0.62, 0.40), vec3(0.24, 0.36, 0.66), pow(up, 0.6)); float s = max(dot(dir, sun), 0.0); c += vec3(1.0, 0.8, 0.5) * (pow(s, 600.0) * 4.0 + pow(s, 8.0) * HAZE); return c; }
vec3 ground(vec2 p) { return mix(vec3(0.36, 0.25, 0.14), vec3(0.55, 0.42, 0.22), fract(sin(dot(p, vec2(12.9, 78.2))) * 43758.5)); }
