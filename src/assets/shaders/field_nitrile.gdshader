shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
varying vec3 dye;
void vertex() {
	p = VERTEX * 1000.;
	dye = pow(COLOR.rgb, vec3(2.2));
}
float grain(vec3 v) {
	v = fract(v * .1031);
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}
void fragment() {
	// Wrinkles follow the opposition of the thumb and the bend of the wrist.
	float joint = p.y + .54 * p.x - .2 * p.z;
	float flex = p.y - .27 * p.x + .12 * p.z;
	float a = exp(-.026 * pow(abs(joint + 25.), 2.));
	float b = exp(-.007 * pow(abs(flex + 91.), 2.));
	float c = exp(-.06 * pow(abs(flex + 22.), 2.));
	float crease = (.58 * a + .47 * b + .32 * c) * (1. - smoothstep(.45,1.,abs(sin(1.36*joint + .12*p.z + .55*sin(p.x*.48)))));
	float fine = grain(floor(p*3.))-.5;
	float ao = 1.-.29*exp(-.008*dot(p-vec3(13.,-31.,12.),p-vec3(13.,-31.,12.)));
	ALBEDO = dye * ao * (1. + .094*fine - .28*crease);
	ROUGHNESS = clamp(.51 + .14*fine + .22*crease + .24*step(p.y,-96.), .38, .9);
	SPECULAR = .35;
	float slope = (.052*a+.065*b+.041*c)*sin(2.72*joint + .24*p.z + 1.1*sin(p.x*.48));
	NORMAL = normalize(NORMAL + vec3(.028*fine+slope*.4,slope+.027*fine,0.));
}
