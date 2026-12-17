shader_type canvas_item;
// Before the first 3D frame there is only reflected light on the bus window.
void fragment(){
	vec2 uv=UV;
	vec2 p=(uv-.5)*vec2(1.66,1.);
	float lamp=exp(-6.4*length(p-vec2(.25,-.58)));
	float road=exp(-5.1*length(p-vec2(.99,.04)));
	float distant=exp(-8.2*length(p-vec2(.042,.115)));
	float mist=exp(-2.*length(p));
	float grain=fract(52.982*fract(dot(floor(FRAGCOORD.xy)+floor(TIME*6.),vec2(.06711,.00584))));
	vec3 shade=vec3(.067,.061,.068)+mist*vec3(.06,.046,.035);
	shade+=lamp*vec3(.52,.46,.32)+road*vec3(.47,.243,.107);
	shade+=distant*vec3(.075,.048,.026)+.033*(grain-.5);
	COLOR=vec4(shade,COLOR.a);
}
