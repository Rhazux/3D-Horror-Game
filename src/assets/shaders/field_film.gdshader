shader_type spatial;
render_mode cull_disabled, blend_mix;
void fragment(){
	float f=pow(1.-abs(dot(NORMAL,VIEW)),2.);
	float line=sin(VERTEX.y*485.+sin(VERTEX.x*183.)*2.3);
	ALBEDO=mix(vec3(.36,.44,.43),vec3(.61,.66,.64),.5+.18*line);
	ALPHA=.57+.28*f;
	ROUGHNESS=.25;
	SPECULAR=.65;
}