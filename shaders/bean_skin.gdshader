shader_type spatial;
render_mode cull_disabled, specular_disabled;
// The fold follows the bamboo. Only the part clear of the liquid contracts.
uniform float rod_x = 0.;
uniform float height = 0.;
uniform float breath = 0.;
uniform float held = 0.;
varying vec2 skin;
varying float lightness;
void vertex(){
	skin = VERTEX.xz;
	float dx = VERTEX.x - rod_x;
	float d = abs(dx);
	float z = VERTEX.z;
	float edge = smoothstep(.211,.291,length(skin));
	float wave = sin(57.*z+dx*8.) + .57*sin(114.*z+dx*14.5+2.36) + .44*sin(166.*z+dx*19.8);
	float h = max(0.,height + .002*held + .0065*edge*held*wave);
	float free = min(d,h*1.09);
	float tip = free * (.191 + .039*wave);
	float neck = .012 * (1.-exp(-d*71.)) * held;
	VERTEX.x = rod_x + sign(dx)*(tip+neck+d-free);
	VERTEX.x += held*.007*min(1.,free*8.)*sin(breath*5.1+17.*z+31.*dx);
	float drop = max(0.,free-neck*.86);
	VERTEX.y += max(0.,h-drop*.951) + .0019*edge*wave + .0021*held*sin(z*31.+breath*6.);
	VERTEX.z += .005*held*wave*smoothstep(.0,.218,d);
	NORMAL = normalize(vec3(sign(dx)*smoothstep(.0,.024,d)*smoothstep(d-.024,d+.013,h),mix(1.,.21,smoothstep(d-.033,d+.03,h)),.138*wave));
	lightness = .9 + .044*wave + .105*smoothstep(.013,.037,d) + .122*edge - .183*held*smoothstep(.012,.264,abs(dx));
}
void fragment(){
	float hairline = sin(301.*skin.y+sin(68.*skin.x))*sin(487.*skin.x+sin(83.*skin.y));
	float thinner = smoothstep(.132,.278,length(skin));
	vec3 cream = mix(vec3(.879,.648,.302),vec3(.951,.814,.511),thinner);
	ALBEDO = cream * (lightness+hairline*.031);
	EMISSION = cream * (.081 + thinner*.031);
	ROUGHNESS = .934;
}
