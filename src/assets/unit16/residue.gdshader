shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
uniform sampler2D pattern : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D transfer : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform int family;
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
	float near_surface=1.-smoothstep(.0012,.0042,length(fwidth(UV)));
	float wear=mix(.5,hash2(floor(UV*440.)+key).x,near_surface);
	// Distinct material transfer fields, baked patterns, satellite islands and
	// separate dry edges in a single depth-tested pass. No second plane.
	vec2 loc=hash2(vec2(key,2.4))-.5;
	vec2 offset=vec2(.21*sign(loc.x),.24*loc.y);
	vec2 q=(p-offset).yx;
	float contact=1.-smoothstep(.21,.45,length(p));
	vec2 drag=vec2(.82,2.45);
	if(family==1) drag=vec2(1.9,1.3);
	if(family==2) drag=vec2(3.1,.94);
	if(family==3) drag=vec2(1.54,2.85);
	if(family==4) drag=vec2(3.45,3.8);
	vec2 pos=q*drag;
	pos.y+=sin(q.x*63.+key)*.012;
	float ghost=texture(transfer,pos+.5).a*(1.-smoothstep(.41,.5,max(abs(pos.x),abs(pos.y))));
	float islands=max(base.a*(family==4?.43:.94),ghost*(.73+.24*contact));
	float wet=family==0?pool*.8:(family==2?pool*.42:0.);
	float coverage=max(islands,max(drops*falloff,wet))*edge;
	if(coverage<.009)discard;
	vec3 aged=mix(vec3(.092,.012,.008),vec3(.048,.014,.009),age);
	ALBEDO=mix(aged,base.rgb,.29*base.a)*(.64+.4*wear);
	float rim=(1.-smoothstep(.04,.19,coverage))*smoothstep(.0,.067,coverage);
	float dense=smoothstep(.46,.93,coverage)*(1.-soak);
	ALBEDO*=1.-.24*rim;
	ROUGHNESS=clamp(.565+.29*soak+.115*age+.07*rim-.11*dense,.4,.974);
	SPECULAR=.126+.079*dense;
	ALPHA=min(.91,coverage*(.96-.19*soak+wear*.13));
}
