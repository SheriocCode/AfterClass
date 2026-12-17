shader_type spatial;
render_mode cull_disabled, blend_mix, specular_disabled;

// Local coordinates keep the small waves stable at the far end of the map.
// Only the scene clock moves this water, including the waves from footsteps.
uniform float river_time;
uniform vec3 minnow = vec3(0.);
uniform vec3 step_a = vec3(0., 0., 2.);
uniform vec3 step_b = vec3(0., 0., 2.);
uniform vec3 leaf = vec3(0., 0., 2.);
varying vec2 pos;

float dice(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}
float grain(vec2 q) {
	vec2 i = floor(q), u = fract(q);
	u = u * u * (3.0 - 2.0 * u);
	return mix(mix(dice(i), dice(i + vec2(1,0)), u.x),
		mix(dice(i + vec2(0,1)), dice(i + vec2(1,1)), u.x),u.y);
}
float rings(vec3 center) {
	float r = length(center.xy - pos);
	float d = (r - center.z*0.71);
	return (1.-smoothstep(0.025,0.10,abs(d))) * (1.-smoothstep(.05,1.13,center.z)) * (.5 + .5*cos(d*120.));
}

void vertex() {
	pos = VERTEX.xz;
}

void fragment() {
	float t = river_time;
	vec2 p = pos * vec2(1.3, 7.8);
	float wave = grain(p + vec2(t*.74,0.));
	float sun = grain(vec2(pos.x+.07*t,pos.y*1.7)+wave*.49);
	float crest = grain(p*1.81 + wave*1.51 + vec2(t*.94,0.));
	float wash = smoothstep(.735,.845,crest+.09*wave);
	float light = rings(step_a) + rings(step_b) + rings(leaf)*.61;
	if (minnow.z > 0.) {
		// The little V and wavelets are in metres, even at hand distance.
		vec2 q=pos-minnow.xy;
		float ribbon=grain(pos*vec2(18.,46.)+vec2(t*2.48,.1)+wave*2.);
		float r=length(q*vec2(1.,.85))+.002*ribbon;
		float rim=(1.-smoothstep(.046,.145,r))*smoothstep(.012,.03,r);
		float fan=smoothstep(.776,.974,cos(322.*r-t*8.41+3.14*ribbon));
		float glints=smoothstep(.724,.846,ribbon)*smoothstep(.466,.582,wave);
		light+=minnow.z*(.309*fan*rim+.295*glints);
	}
	float white = clamp(wash*.42 + light*.61,0.,1.);
	vec3 green = mix(vec3(.059,.149,.122),vec3(.293,.403,.331),smoothstep(.175,.87,sun));
	ALBEDO = mix(green,vec3(.91,.91,.72),white);
	EMISSION = vec3(.033,.073,.069) * sun + vec3(.22,.244,.178)*white;
	ROUGHNESS = .94;
	ALPHA = .31 + .18*wave + white*.38;
}
