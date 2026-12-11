shader_type spatial;
render_mode cull_disabled;
void fragment(){
	float w=sin(UV.x*6.283185*136.0)*sin(UV.y*6.283185*132.);
	float stitch=(1.-smoothstep(.002,.005,abs(UV.y-.071)))*step(.37,fract(UV.x*72.));
	ALBEDO=mix(vec3(.016,.020,.025)*(.92+.17*w),vec3(.15,.11,.083),stitch);
	ROUGHNESS=.77;
	RIM=.17;
	RIM_TINT=.72;
}