shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back;
uniform sampler2D phosphor : filter_nearest, repeat_disable, source_color;
uniform float light = .87;
uniform vec3 tone : source_color = vec3(1.,1.,1.);
uniform float rim = .0;
void fragment() {
	vec2 plane=UV-.5;
	vec2 q=plane*(1.0+.059*dot(plane,plane));
	float border=max(abs(q.x),abs(q.y));
	vec2 inset=max(abs(q)-vec2(.463,.45),vec2(.0));
	float a=(1.-smoothstep(.494,.5,border))*(1.-smoothstep(.042,.046,length(inset)));
	vec3 pixels=texture(phosphor,clamp(q+.5,.0,1.)).rgb;
	float row=cos(6.2831853*q.y*144.)*.03+.97;
	vec3 reflected=vec3(.024,.033,.028)*max(.0,.29-q.x-q.y)*rim;
	ALBEDO=mix(vec3(.059,.091,.086),pixels*row*tone*light+reflected,a)*(1.-.24*dot(plane,plane));
}
