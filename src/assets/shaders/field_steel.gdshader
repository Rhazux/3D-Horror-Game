shader_type spatial;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	float line=sin(local.y*11800.+sin(local.z*4600.));
	float fade=1.-smoothstep(.00022,.00087,fwidth(local.y));
	float edge=smoothstep(.0031,.00399,abs(local.z));
	float groove=smoothstep(.36,.68,sin(local.y*1870.))*step(local.y,.012)*step(-.021,local.y);
	float glint=pow(max(0.,1.-abs(dot(NORMAL,VIEW))),2.);
	ALBEDO=vec3(.34,.38,.39)*(.87+.055*line*fade+.32*edge-.23*groove);
	ROUGHNESS=.28+.065*groove;
	METALLIC=.73;
	EMISSION=vec3(.28,.325,.35)*(.17+.58*edge+.55*glint+.18*sin(VERTEX.y*65.+VERTEX.x*22.));
}