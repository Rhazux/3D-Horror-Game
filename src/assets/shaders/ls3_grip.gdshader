shader_type spatial;
void fragment(){
	vec2 p=UV*vec2(47.,61.);
	float pattern=abs(sin((p.x+p.y)*3.14159)*sin((p.x-p.y)*3.14159));
	ALBEDO=vec3(.009,.012,.014)*(.65+pattern*.8);
	ROUGHNESS=.58+pattern*.16;
	NORMAL_MAP=vec3(.5+.09*pattern,.5+.09*cos(p.x*6.283),1.);
}