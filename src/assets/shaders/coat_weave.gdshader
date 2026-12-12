shader_type spatial;
render_mode cull_disabled;
uniform mat3 upper=mat3(1.);
uniform float fold=0.;
void vertex(){
	vec3 joint=vec3(.01317,-.26344,.05642);
	float t=smoothstep(.204,.318,-VERTEX.y);
	float crease=smoothstep(.12,.245,-VERTEX.y)*(1.-smoothstep(.26,.39,-VERTEX.y));
	float wave=sin(UV.y*187.+sin(UV.x*12.566)*2.);
	VERTEX+=NORMAL*crease*fold*wave*.0052;
	vec3 offset=VERTEX-joint;
	VERTEX=joint+mix(offset,upper*offset,t);
	NORMAL=normalize(mix(NORMAL,upper*NORMAL,t));
}
void fragment(){
	float w=sin(UV.x*6.283185*136.0)*sin(UV.y*6.283185*132.);
	w*=1.-smoothstep(.003,.01,length(fwidth(UV)));
	float stitch=(1.-smoothstep(.002,.005,abs(UV.y-.071)))*step(.37,fract(UV.x*72.));
	ALBEDO=mix(vec3(.021,.026,.031)*(.92+.17*w+.07*sin(UV.y*172.+sin(UV.x*12.566))),vec3(.15,.11,.083),stitch);
	ROUGHNESS=.77;
	RIM=.17;
	RIM_TINT=.72;
}