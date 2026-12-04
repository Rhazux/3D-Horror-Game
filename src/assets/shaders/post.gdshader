shader_type canvas_item;
// Post-processing: vinětace, filmové zrno, mírná chromatická aberace a odbarvení.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vignette = 0.62;
uniform float grain = 0.055;
uniform float aberration = 0.004;
uniform float desaturate = 0.22;
uniform float flash = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - 0.5;
	float r = texture(screen_tex, uv + d * aberration).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, uv - d * aberration).b;
	vec3 c = vec3(r, g, b);
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(c, vec3(l), desaturate);
	float v = smoothstep(0.95, 0.25, length(d * vec2(1.25, 1.0)));
	c *= mix(1.0 - vignette, 1.0, v);
	float n = hash(uv * 900.0 + fract(TIME * 7.13) * 100.0);
	c += (n - 0.5) * grain;
	c += vec3(flash);
	COLOR = vec4(c, 1.0);
}
