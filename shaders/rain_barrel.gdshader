shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled, blend_mix;
// The coins sit on the floor of the crock, under two moving bands
// of light reflected from the window. The breath parts the reflection.
uniform float travel = 0.;
uniform float blow = 0.;
uniform vec2 centre = vec2(0.,-.24);
void fragment(){
	vec2 p=2.*UV-1.;
	float edge=length(p);
	if(edge>1.){discard;}
	float d=distance(p,centre);
	float wave=cos(d*37.-travel*8.)*blow*(1.-smoothstep(.11,1.13,d));
	float drift=.012*sin(17.*p.x+2.*travel)+.007*cos(21.*p.y-travel)+.018*wave;
	vec2 f=p+drift+vec2(.19*p.y,-.14*p.x);
	float panes=(1.-smoothstep(.087,.155,abs(f.x+.273))+.88*(1.-smoothstep(.193,.255,abs(f.x-.096))));
	panes*=1.-smoothstep(.517,.603,abs(f.y+.132));
	float clear=1.-smoothstep(.053,.414,d);
	float lit=blow*clear;
	float rim=smoothstep(.723,.923,edge);
	float stripe=blow*smoothstep(.77,.976,wave);
	vec3 tint=mix(vec3(.273,.359,.311),vec3(.724,.746,.649),panes);
	tint+=.05*wave+.114*stripe+.069*drift;
	tint=mix(tint,vec3(.226,.187,.121),rim);
	ALBEDO=OUTPUT_IS_SRGB ? tint : pow(max(tint,vec3(.0)),vec3(2.2));
	ALPHA=clamp(.321+.391*panes+.39*rim-.19*clear-.65*lit+.389*stripe,.057,.936);
}
