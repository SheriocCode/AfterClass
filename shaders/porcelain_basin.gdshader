shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// The trees and awning only show between the small pieces of chaff.
// A glint arrives before the reflection follows the wooden handle.
uniform float seconds;
uniform vec2 hand=vec2(0.132,-0.023);
uniform float evening;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 p;
void vertex(){
	p=VERTEX.xz;
}
void fragment(){
	float r=length(p);
	vec2 q=p;
	float d=distance(q,hand);
	float wake=sin(158.*d-seconds*6.7)*exp(-d*11.4);
	q+=vec2(.006,.008)*wake;
	q+=.006*vec2(sin(27.*q.y+seconds*1.67),cos(21.*q.x+seconds*.836));
	vec2 uv=q*.433+vec2(.76,.364);
	float swaying=texture(grain,uv).r;
	float green=smoothstep(.102,.28,q.y-.44*q.x+(swaying-.5)*.37);
	float wire=1.-smoothstep(.0,.005,abs(q.y-.43*q.x+.077));
	float roof=1.-smoothstep(-.204,-.183,q.y+.134*q.x+.014*swaying);
	float sky=.75+.083*sin(43.*q.y+seconds)-.26*wire-.41*roof-.23*green;
	vec3 tea=mix(vec3(.067,.132,.082),vec3(.584,.742,.687),sky);
	float rim=1.-smoothstep(.0,.007,abs(r-.229));
	float glint=(.5+.5*sin(107.*q.x+31.*q.y+seconds*1.31));
	float shine=pow(glint,7.)*smoothstep(.68,.856,swaying);
	tea+=vec3(.36,.31,.161)*(.64*rim+.45*shine+.31*wake);
	tea=mix(tea,tea*vec3(.857,.63,.491),evening*.64);
	ALBEDO=tea;
	ALPHA=clamp(.28+.138*wire+.19*green+.323*roof+.271*shine+.509*rim,.11,.84);
}
