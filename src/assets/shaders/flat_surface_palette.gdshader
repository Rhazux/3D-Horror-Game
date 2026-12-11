shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 surface_colors[64];
uniform vec2 surface_response[64];
varying flat vec4 color_metallic;
varying flat vec2 roughness_specular;

void vertex() {
	int material_index = int(UV.x);
	color_metallic = surface_colors[material_index];
	roughness_specular = surface_response[material_index];
}
void fragment() {
	ALBEDO = color_metallic.rgb;
	METALLIC = color_metallic.a;
	ROUGHNESS = roughness_specular.x;
	SPECULAR = roughness_specular.y;
}
