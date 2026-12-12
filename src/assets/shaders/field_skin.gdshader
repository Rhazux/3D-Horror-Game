shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D map_diffuse:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D map_NRM:hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D map_SPEC:filter_linear_mipmap;
uniform bool on_terminal=false;
varying vec3 local_space;
void vertex(){local_space=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float grain(vec2 v){
	vec3 p=fract(vec3(v.xyx)*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float nail(vec2 p,vec2 center,vec2 direction,vec2 radius){
	vec2 local=vec2(dot(p-center,vec2(direction.y,-direction.x)),dot(p-center,direction))/radius;
	return length(pow(abs(local),vec2(1.48)));
}
void fragment(){
	if(on_terminal && local_space.z<-.009 && local_space.x<.012)discard;
	vec2 p=UV*vec2(528.,428.);
	vec3 skin=texture(map_diffuse,UV).rgb;
	float spec=texture(map_SPEC,UV).r;
	// The five nail islands are disjoint in this UV atlas. Beyond 16 texels
	// both masks are exactly zero, including the outer cuticle transition.
	float d = 2.0;
	if (p.y > 245.0 && p.y < 418.0) {
		if (p.x > 367.0 && p.x < 400.0) {
			d = nail(p,vec2(383.3,311.),vec2(.63,.78),vec2(6.3,8.0));
		} else if (p.x > 293.0 && p.x < 325.0) {
			d = nail(p,vec2(309.,395.5),vec2(.2,.98),vec2(5.4,7.7));
		} else if (p.x > 176.0 && p.x < 208.0) {
			d = nail(p,vec2(192.,401.),vec2(-.42,.91),vec2(5.1,7.6));
		} else if (p.x > 102.0 && p.x < 145.0) {
			d = p.y > 299.0
				? nail(p,vec2(128.,336.),vec2(-.8,.6),vec2(4.6,6.9))
				: nail(p,vec2(119.,261.),vec2(-.94,.33),vec2(4.2,5.6));
		}
	}
	float nail_mask=1.-smoothstep(.83,1.08,d);
	float cuticle=1.-smoothstep(.04,.24,abs(d-1.02));
	vec2 cell=floor(p*2.7);
	float pore=(grain(cell)-.5)*.054;
	float fade=1.-smoothstep(.48,1.65,length(fwidth(p)));
	skin*=vec3(.79,.65,.62);
	skin=mix(skin,mix(skin,vec3(.55,.292,.207),.47),nail_mask);
	ALBEDO=skin*(1.-.22*cuticle+pore*fade);
	vec3 n=texture(map_NRM,UV).xyz;
	n.xy+=vec2(pore,grain(cell+.91)*.052-.026)*fade*(1.-nail_mask);
	NORMAL_MAP=n;
	NORMAL_MAP_DEPTH=.95;
	ROUGHNESS=mix(.55-spec*.17,.32,nail_mask);
	SPECULAR=mix(.26,.36,nail_mask);
	BACKLIGHT=vec3(.075,.021,.009);
}