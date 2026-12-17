shader_type spatial;
render_mode cull_disabled, specular_disabled;
// The four sleeve corners stay up while the body stretches underneath a fruit.
uniform float swing;
uniform float pulse;
uniform float clock;
uniform vec2 dimple;
uniform vec4 rests[5];
varying vec2 weave;
varying float wrinkle;
varying float stain;

float stretch(vec2 p) {
	vec2 edge = p / vec2(.369, .479);
	float bow = max(.0, 1. - dot(edge * edge, vec2(.58,.42)));
	float x = p.x;
	float z = p.y;
	float pleat = .009*sin(28.*z-8.*x) + .004*cos(66.*z+12.*x+2.3);
	float rim = .058*pow(abs(edge.y),4.) + .033*pow(abs(edge.x),5.);
	float ripple = .006*sin(22.*length(p-dimple)-clock*19.)*pulse;
	float hit = -.083*exp(-dot(p-dimple,p-dimple)*51.)*pulse;
	float dent = .0;
	for(int i=0;i<5;i++){
		vec2 q = p-rests[i].xy;
		dent -= .028*exp(-dot(q,q)*149.)*rests[i].z;
	}
	return -.131*bow + rim + dent + pleat*(.22+1.-bow) + hit + ripple -
		.051*edge.y*swing + .014*cos(2.*clock + .45*edge.x);
}

void vertex(){
	weave = VERTEX.xz;
	float h = stretch(weave);
	float dx = stretch(weave+vec2(.004,.0))-stretch(weave-vec2(.004,.0));
	float dz = stretch(weave+vec2(.0,.004))-stretch(weave-vec2(.0,.004));
	VERTEX.y += h;
	VERTEX.x -= .107*smoothstep(.247,.391,weave.x)*smoothstep(.358,.473,abs(weave.y));
	NORMAL = normalize(vec3(-dx,.008,-dz));
	wrinkle = .94 + .193*h + .011*cos(85.*weave.x+4.*weave.y);
	stain = .0;
	for(int i=0;i<5;i++){
		vec2 q=weave-rests[i].xy;
		stain += (1.-smoothstep(.017,.083,length(q)))*rests[i].z;
	}
}
void fragment(){
	float x=weave.x;
	float z=weave.y;
	// Navy twill, double stripes, an old school zip, pilled stitching at the hem.
	float across=abs(z)-.391+.007*sin(x*9.);
	vec3 ink = mix(vec3(.041,.066,.111),vec3(.066,.097,.141),step(.0,x));
	ink = mix(ink,vec3(.53,.513,.382),1.-smoothstep(.009,.011,abs(abs(across)-.019)));
	ink *= 1.-.29*smoothstep(.451,.466,abs(z));
	ink *= 1.-.31*smoothstep(.328,.341,abs(x));
	float zip = abs(x+.017+.006*cos(6.1*z));
	ink = mix(ink,vec3(.099,.117,.115),1.-smoothstep(.009,.012,zip));
	ink += vec3(.17,.148,.103)*(1.-smoothstep(.003,.005,zip))*(.5+.5*cos(534.*z));
	ink += vec3(.065,.036,.012)*stain;
	float grain = .99+.022*cos(548.*x-516.*z);
	ALBEDO = ink * wrinkle * grain;
	EMISSION = ink * .154;
	ROUGHNESS = 1.;
}
