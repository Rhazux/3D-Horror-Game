shader_type canvas_item;
void fragment(){
	vec2 p=UV;
	float side=min(UV.x,1.-UV.x);
	if(side<.114 && UV.y>.46){
		if(side<.055 && (UV.y<.885 || side<.052))discard;
		if(UV.y<.885)p.y=.39+.047*fract((UV.y-.46)*9.);
	}
	COLOR=texture(TEXTURE,p)*vec4(.90,.91,.92,1.);
}