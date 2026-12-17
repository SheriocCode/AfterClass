shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;

uniform vec2 first;
uniform vec2 second;
uniform float glint;
varying vec3 p;

void vertex() {
	p = VERTEX;
}

float occlude(vec2 offset, float width) {
	vec2 roll = offset / vec2(width,width*.73);
	vec2 away = roll - vec2(.34,-.66);
	return .58*exp(-dot(roll,roll)*1.61)+.29*exp(-dot(away,away)*.56);
}

void fragment() {
	float halo=1.-smoothstep(.03,1.34,length((p.xy - vec2(-.14,1.26))*vec2(.72,.95)));
	float bias=dot(p.xz,vec2(.7,.08));
	float sway=.03*sin(bias*16.)+.026*sin(bias*37.+.2*p.y)+.007*sin(bias*212.);
	vec3 stain=mix(vec3(.186,.298,.368),vec3(.298,.488,.589),halo);
	stain+=vec3(sway+.014*glint);
	float ao=max(occlude(p.xz-first,.079),occlude(p.xz-second,.069));
	stain*=1.-ao;
	ALBEDO=OUTPUT_IS_SRGB ? stain : pow(stain,vec3(2.2));
	ROUGHNESS=.97;
}
