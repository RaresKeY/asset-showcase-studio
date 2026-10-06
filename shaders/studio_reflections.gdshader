shader_type sky;

// Softboxes affect reflections; the visible sky is a quiet charcoal gradient.
uniform float intensity : hint_range(0.0, 4.0) = 0.7;

float softbox(vec3 direction, vec3 normal, vec2 extent) {
	vec3 horizontal = normalize(cross(vec3(0.0, 1.0, 0.0), normal));
	vec3 vertical = cross(normal, horizontal);
	float depth = dot(direction, normal);
	vec2 panel = abs(vec2(dot(direction, horizontal), dot(direction, vertical))) / max(depth, 0.001);
	vec2 edge = smoothstep(extent, extent + vec2(0.035), panel);
	return (1.0 - edge.x) * (1.0 - edge.y) * step(0.0, depth);
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	vec3 base = mix(vec3(0.035, 0.045, 0.06), vec3(0.13, 0.15, 0.18), smoothstep(-0.3, 0.8, direction.y));
	float key = softbox(direction, normalize(vec3(-3.8, 3.0, 3.0)), vec2(0.36, 0.48));
	float fill = softbox(direction, normalize(vec3(4.0, 1.6, 2.0)), vec2(0.25, 0.42));
	float rim = softbox(direction, normalize(vec3(-1.0, 2.0, -3.0)), vec2(0.12, 0.48));
	if (AT_CUBEMAP_PASS) {
		COLOR = (base + key * vec3(2.4, 2.25, 2.05) + fill * vec3(1.1, 1.2, 1.35) + rim * vec3(2.0, 2.1, 2.3)) * intensity;
	} else {
		COLOR = mix(vec3(0.0025, 0.003, 0.004), vec3(0.006, 0.008, 0.012), smoothstep(-0.1, 0.6, direction.y));
	}
}
