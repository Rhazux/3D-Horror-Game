shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
uniform sampler2D pattern : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float key;
uniform float age;
uniform float soak;
vec2 hash2(vec2 a) {
	vec3 p=fract(vec3(a.xyx)*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.xx+p.yz)*p.zy);
}
float specks(vec2 p,float scale,float density){
	vec2 t=p*scale;
	vec2 h=hash2(floor(t)+key);
	float r=length((fract(t)-.18-h*.64)*vec2(.73,1.));
	return (1.-smoothstep(.067*h.x,.083*h.x+.012,r))*step(h.y,density);
}
void fragment(){
	vec2 p=UV-.5;
	float edge=1.-smoothstep(.415,.495,max(abs(p.x),abs(p.y)));
	vec2 skew=vec2(p.x,p.y+p.x*.18*sin(key));
	vec4 base=texture(pattern,skew*1.14+.5);
	vec2 d=skew*vec2(.9,1.4);
	float falloff=1.-smoothstep(.07,.53,length(d));
	float drops=specks(skew,19.,.46)*.84+specks(skew,49.,.32)*.65;
	float pool=1.-smoothstep(.04,.118,length(d)+.011*sin(p.x*117.+key)+.009*cos(p.y*165.));
	float wear=hash2(floor(UV*440.)+key).x;
	float coverage=max(base.a,max(drops*falloff,pool*.83))*edge;
	if(coverage<.009)discard;
	vec3 aged=mix(vec3(.092,.012,.008),vec3(.048,.014,.009),age);
	ALBEDO=mix(aged,base.rgb,.29*base.a)*(.64+.4*wear);
	ROUGHNESS=.57+.28*soak+.12*age;
	SPECULAR=.13;
	ALPHA=min(.91,coverage*(.96-.19*soak+wear*.13));
}
