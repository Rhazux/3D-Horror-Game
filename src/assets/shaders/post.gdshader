shader_type canvas_item;
// Post-processing: vinětace, filmové zrno, chromatická aberace, odbarvení
// a efekty strachu (pulzující vinětace, vlnění obrazu, záblesk).

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vignette = 0.62;
uniform float grain = 0.055;
uniform float aberration = 0.004;
uniform float desaturate = 0.22;
uniform float flash = 0.0;
uniform float fear = 0.0;
uniform float distortion = 0.0;
uniform float blackout = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	// vlnění při jumpscaru
	uv.x += sin(uv.y * 40.0 + TIME * 30.0) * 0.006 * distortion;
	uv.y += sin(uv.x * 25.0 + TIME * 22.0) * 0.004 * distortion;
	vec2 d = uv - 0.5;
	float ab = aberration + distortion * 0.03 + fear * 0.004;
	float r = texture(screen_tex, uv + d * ab).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, uv - d * ab).b;
	vec3 c = vec3(r, g, b);
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(l), clamp(desaturate + fear * 0.3, 0.0, 1.0));
	float pulse = 0.5 + 0.5 * sin(TIME * mix(4.0, 9.0, fear));
	float vig = vignette + fear * (0.18 + 0.1 * pulse);
	float v = smoothstep(0.95, 0.25 - fear * 0.1, length(d * vec2(1.25, 1.0)));
	c *= mix(1.0 - vig, 1.0, v);
	c = mix(c, c * vec3(1.15, 0.85, 0.85), fear * 0.25 * (1.0 - v));
	float n = hash(uv * 900.0 + fract(TIME * 7.13) * 100.0);
	c += (n - 0.5) * (grain + distortion * 0.15 + fear * 0.03);
	c += vec3(flash);
	c *= 1.0 - blackout;
	COLOR = vec4(c, 1.0);
}
