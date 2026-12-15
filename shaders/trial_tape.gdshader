shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D monitor: source_color, filter_linear;
uniform float flutter=0.;
void fragment(){
	vec2 st=UV-.5;
	vec2 uv=.5+st*(1.+dot(st,st)*.087);
	uv.x+=sin(uv.y*61.4+flutter*8.)*.0016;
	vec3 tape=texture(monitor,clamp(uv,vec2(.0),vec2(1.))).rgb;
	float y=dot(tape,vec3(.29,.59,.12));
	float edge=1.-smoothstep(.474,.505,max(abs(uv.x-.5),abs(uv.y-.5)));
	float tube=.934+.066*sin(uv.y*263.*6.283185);
	vec3 rgb=(.083+mix(vec3(y),tape,.225)*vec3(.889,1.025,1.07))*tube;
	ALBEDO=mix(vec3(.067,.102,.097),rgb*(1.-.63*dot(st,st)),edge);
}
