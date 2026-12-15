shader_type spatial;
render_mode specular_disabled;
uniform float advance=0.;
uniform bool faded=false;
varying vec3 pos;
void vertex() {pos=VERTEX;}
void fragment(){
	float phi=atan(pos.x,pos.z)/6.283185;
	float t=fract(phi-pos.y*1.63+advance);
	vec3 paint=t<0.27 ? vec3(.52,.068,.037) : t<.5 || t>.78 ? vec3(.75,.679,.502) : vec3(.059,.16,.294);
	ALBEDO=mix(paint,vec3(.433,.341,.255),faded ? .39 : .11);
	ROUGHNESS=.92;
	EMISSION=ALBEDO*(faded ? .081 : .188);
}
