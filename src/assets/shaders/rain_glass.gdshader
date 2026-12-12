shader_type spatial;
// Water on a window pane: slow running streaks and small beads, seen from inside.
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;

const float density = 26.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	// each pane differs by where it hangs, no per-material parameter needed
	vec2 uv = UV + fract(NODE_POSITION_WORLD.xz * 0.731);
	float col = floor(uv.x * density);
	float r = hash(vec2(col, 1.0));
	float speed = 0.04 + 0.12 * r;
	float y = fract(uv.y * (0.6 + r) - TIME * speed - r * 7.0);
	float cx = fract(uv.x * density) - 0.5 + 0.18 * sin(uv.y * 9.0 + r * 30.0);
	float streak = smoothstep(0.08, 0.0, abs(cx)) * smoothstep(0.0, 0.6, y) * step(0.55, r);
	float head = smoothstep(0.16, 0.0, length(vec2(cx, (y - 0.97) * 3.0))) * step(0.55, r);
	vec2 cell = floor(uv * vec2(density * 1.6, density * 1.1));
	vec2 f = fract(uv * vec2(density * 1.6, density * 1.1)) - 0.5;
	float bead = smoothstep(0.17, 0.05, length(f + (vec2(hash(cell), hash(cell + 3.0)) - 0.5) * 0.5)) * step(0.82, hash(cell + 9.0));
	float water = clamp(streak * 0.55 + head + bead * 0.8, 0.0, 1.0);
	// Dry parts of this transparent, depth-write-disabled overlay contribute no colour.
	if (water == 0.0) { discard; }
	ALBEDO = vec3(0.55, 0.62, 0.7);
	ROUGHNESS = 0.05;
	SPECULAR = 0.9;
	ALPHA = water * 0.32;
}
