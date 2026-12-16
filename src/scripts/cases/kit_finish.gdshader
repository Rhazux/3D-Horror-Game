shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// The mesh coordinates are those of the original component, in millimetres.
// No camera-space grain, lighting overrides, lens changes or vertex displacement.
uniform vec3 body : source_color;
uniform vec3 grip : source_color;
uniform vec3 trim : source_color;
uniform int piece;
uniform int item;
uniform int series;
varying vec3 millimetres;

void vertex() {
	millimetres = VERTEX * 1000.0;
}

float fleck(vec3 v) {
	vec3 p = fract(v * vec3(0.1031,0.11369,0.13787));
	p += dot(p,p.yzx+37.719);
	return fract((p.x+p.y)*p.z);
}

float strip(float x, float width, float feather) {
	return 1.0-smoothstep(width,width+feather,abs(x));
}

void fragment() {
	vec3 p = millimetres;
	float footprint = length(fwidth(p));
	float fine = 1.0-smoothstep(0.35,1.3,footprint);
	float feather = clamp(footprint*0.52,0.08,1.1);
	float d = p.x + 0.63*p.z;
	float band = 0.0;
	float y = p.y;
	bool rubber = piece==1;
	bool rim = piece==2;
	bool inset = piece==3;
	bool wood = (series==4 && rubber && (item==0 || item==3 || item==6 || item==7));
	if (item==0) {
		// Torch. Raised gasket, switch collar, and engraved double tail stripe.
		band = max(strip(y-44.25,1.18,feather),strip(y+52.7,1.12,feather));
		if (series==2) {
			band = max(band, max(strip(y-28.0,1.18,feather),strip(y-84.1,1.23,feather)));
		}
		if (series==3) {
			band = max(band, step(81.0,y)*step(y,102.2)*float(piece==0));
		}
		wood = wood && (y<26.0 && y>-46.0 && abs(p.x)<11.0);
	} else if (item==3) {
		// Camera. Film door piping and front focus scale, clear of the optics.
		band = max(strip(abs(y+2.0)-23.9,0.6,feather)*step(18.9,p.z),strip(p.z+37.5,0.82,feather));
		if (series==2) {
			band = max(band,strip(abs(y+2.0)-21.0,0.63,feather)*step(18.9,p.z));
		}
		wood = wood && p.x>25.0 && abs(y)<29.0;
	} else if (item>=6) {
		// Keep the enamel under the engraved legend light even on a dark edition.
		band = strip(abs(p.x)-157.5,0.93,feather)*float(inset);
		if (series==2) {
			band=max(band,strip(abs(p.x)-161.0,0.77,feather)*float(inset));
		}
		wood = wood && abs(p.x)>165.0 && abs(y)<66.0;
		if (item==6 && abs(p.x)>143.0 && abs(p.x)<161.0 && abs(y-49.0)<12.0 && p.z>25.5) {
			band = 1.0;
		}
	} else {
		float span = item==1 ? 12.0 : (item==2 ? 35.0 : 20.0);
		band = strip(abs(y)-span,0.77,feather);
		if (series==2) {
			band = max(band,strip(abs(y)-span+3.1,0.61,feather));
		}
	}
	float grain = (fleck(floor(p*2.35))-0.5)*fine;
	float cut = sin((d+0.69*y)*3.11);
	float ridge = (series==2 ? cut*sin((d-0.64*y)*3.1) : cut)*fine;
	float brush = sin((p.y+0.21*p.x)*7.5+0.42*sin(d))*fine;
	vec3 pigment = rubber ? grip : body;
	float rough = rubber ? 0.74 : 0.40;
	float metal = rubber ? 0.03 : 0.53;
	if (rubber) {
		pigment *= 1.0+0.18*ridge;
		rough -= ridge*0.10;
	}
	if (wood) {
		float veins = sin(1.71*d+1.35*sin(y*0.1)+0.49*sin(0.08*y+2.0*d));
		pigment = mix(vec3(0.075,0.025,0.010),vec3(0.33,0.135,0.042),0.51+0.34*veins+0.14*ridge);
		rough = 0.49;
	}
	if (inset) {
		pigment = mix(vec3(0.69,0.62,0.48),body,0.21);
		rough = 0.53;
		metal = 0.23;
	}
	// Differentiate the cleanable grips even with most of the
	// shank obscured by the glove. Metal markings remain on fixed parts.
	if (item==1 && piece==0) {
		band = max(band,strip(y+13.5,0.83,feather));
		if (series==2) { band=max(band,strip(y-9.0,1.22,feather)); }
	}
	if (item==4 && rubber) {
		if (series==1) {
			pigment=mix(pigment,body,0.74);
			band=strip(y-5.0,0.88,feather);
		} else if (series==2) {
			pigment=mix(pigment,body,0.87);
			band=max(strip(y-9.0,1.0,feather),strip(y-5.0,1.0,feather));
		} else if (series==3) {
			pigment=mix(pigment,body,0.94);
			band=max(strip(abs(y)-28.0,0.8,feather),strip(abs(p.z)-3.4,0.35,feather));
			metal=.52;
			rough=.43;
		} else {
			pigment=mix(pigment,body,0.96);
			band=strip(p.z,0.46,feather);
		}
	}
	if (item==5 && piece==0) {
		band = strip(abs(p.x)-11.0,0.96,feather);
		if (series==2) { band=max(band,strip(abs(p.x)-7.7,.85,feather)); }
		if (series==3) { band=max(band,strip(p.y,0.54,feather)); }
	}
	// The AP-2 speaker perforations sit only on the enamel below
	// the lower left of the glass, clear of the LS-3 legend.
	if (item==6 && inset && p.z>17.0 && abs(p.x+88.0)<25.2 && abs(p.y+94.0)<4.0) {
		vec2 hole=mod(p.xy+vec2(88.0,94.0)+1.2,2.4)-1.2;
		float port=strip(length(hole),.52,feather);
		pigment=mix(pigment,vec3(.012,.009,.006),port);
		rough=mix(rough,.83,port);
	}
	float accent = rim ? 1.0 : band;
	float scuff = series==3 ? 0.11*sin(p.y*0.76)*sin(p.x*0.52) : 0.0;
	pigment = mix(pigment,trim*(1.0+scuff+0.105*brush),accent);
	rough = mix(rough,series==2 ? 0.51 : 0.34,accent);
	metal = mix(metal,series==2 ? 0.13 : 0.62,accent);
	ALBEDO = pigment*(1.0+grain*0.13);
	METALLIC = metal;
	ROUGHNESS = clamp(rough+grain*0.17+brush*0.035,0.20,0.9);
	SPECULAR = 0.37;
}
