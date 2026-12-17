shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D sketch : filter_linear_mipmap, repeat_disable;
uniform float wake = 0.;
uniform float hot = 0.;
uniform float seed = 0.;
uniform float offset_glass = 0.;
uniform float aspect = 1.35;
uniform float hold = 0.;
float noise2(vec2 p) {
	return fract(sin(dot(p + seed,vec2(78.15,21.956))) * 4321.23);
}
void fragment() {
	vec2 q=UV-.5;
	q.x+=.034*sin(q.y*4.+seed);
	q.y*=aspect;
	vec2 pos=q+.5;
	float t=noise2(floor(pos*213.));
	float s=noise2(floor(pos*423.));
	float patch=length(q*vec2(1.27,1.+.08*sin(seed+13.*q.x)));
	float cloud=1.-smoothstep(.34,.661,patch+.038*t+.027*sin(15.*q.y+seed)+.014*sin(31.*q.x));
	cloud*=smoothstep(.0,.12,min(1.-UV.x,UV.x));
	vec2 hand=q*1.395+.5+vec2(.004*sin(q.y*31.+seed),s*.008);
	float ink=texture(sketch,hand).a;
	if(offset_glass>0.001){
		// A little oval of old glass, on the right pane alone. The
		// player's drawing on the middle pane is never sampled here.
		vec2 shift=offset_glass*vec2(.102,-.019);
		ink=max(texture(sketch,hand+shift*.86).a,.84*texture(sketch,hand-shift).a);
	}
	ink*=1.-smoothstep(.454,.506,length(hand-.5));
	float drip=texture(sketch,hand-vec2(.0,.033+.073*t)).a*smoothstep(.776,.954,noise2(vec2(floor(224.*q.x),seed)));
	float streak=.069*pow(.5+.5*sin(640.*q.x+.61*sin(4.*q.y)),7.);
	float wind=sin(11.*q.y+7.*q.x+seed);
	float light=.53+.14*s+.099*wind-.07*hot;
	float trace=ink*smoothstep(-.2,.23,wake*1.3-hand.x+.047*t);
	float grain=trace*(.89+.09*t+.024*s);
	float shown=smoothstep(.0,.82,wake);
	vec3 glass=mix(vec3(.44,.535,.506),vec3(.59,.623,.574),s);
	ALBEDO=mix(glass,vec3(.021,.054,.077),clamp(grain+.29*drip,0.,1.))+.084*hold;
	ALPHA=clamp((cloud*(light+streak+.24*hot)+grain*.28)*(.34+.66*shown),0.,.96);
}
