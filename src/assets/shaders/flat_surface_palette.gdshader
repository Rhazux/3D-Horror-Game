shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 surface_colors[64];
uniform vec2 surface_response[64];
varying flat vec4 color_metallic;
varying flat vec2 roughness_specular;
varying vec3 surface_point;
varying float contact;

void vertex() {
	surface_point = VERTEX;
	contact = 1.0 - UV.y;
	int material_index = int(UV.x);
	color_metallic = surface_colors[material_index];
	roughness_specular = surface_response[material_index];
}
void fragment() {
	// Static geometry only. Two soft bands at the scale of rolled stock
	// and brushed hardware. Vanish before a band reaches the Nyquist limit.
	float fade=1.-smoothstep(.001,.006,length(fwidth(surface_point)));
	float fine=sin(dot(surface_point,vec3(317.,229.,-181.)))*sin(dot(surface_point,vec3(211.,-497.,164.)));
	float grain=fine*fade;
	ALBEDO = color_metallic.rgb * (contact + grain*.042);
	METALLIC = color_metallic.a;
	ROUGHNESS = clamp(roughness_specular.x+.036*grain,0.,1.);
	SPECULAR = roughness_specular.y;
}
