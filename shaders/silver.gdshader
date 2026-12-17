shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled;

uniform sampler2D exposed : source_color, filter_linear;
uniform vec2 bath;
uniform float tide;
uniform float tilt;

float salt(vec2 p) {
	vec3 a = fract(p.xyx * .1031);
	a += dot(a, a.yzx + 33.33);
	return fract((a.x+a.y)*a.z);
}

void fragment() {
	vec2 p = (UV - vec2(.5)) * vec2(1.99,1.173) + vec2(.5);
	float line = sin(p.y*28.1+p.x*18.4-tide*2.58);
	float bend = cos(p.x*15.3-p.y*14.5+tide*3.927);
	float front = sin(p.x*8.5+tilt*2.61+tide*4.1);
	p += vec2(tilt*.022+line*.0021,bend*.0013+front*.0027) * (.34+abs(tilt));
	float grain = salt(floor(UV * vec2(662.,505.)))-.5;
	float side = smoothstep(.12,.87,p.x+.032*line+.021*bend);
	float time_in = mix(bath.x, bath.y, side);
	vec2 by = min(p,1.-p);
	float frame = min(by.x*.8,by.y);
	vec2 uv = (p-vec2(.044,.035))/vec2(.912,.93);
	vec3 dye = texture(exposed,clamp(uv,.0,1.)).rgb;
	float silver = dot(dye,vec3(.299,.587,.114));
	if (!OUTPUT_IS_SRGB) silver=pow(max(.0,silver),.4545);
	float progress = smoothstep(.036,.884,time_in-.067*silver+grain*.078+.016*(line+bend));
	float dark = (.201+.799*smoothstep(.0,.51,side)) * smoothstep(.0,.92,time_in);
	float value = mix(.917,.044+smoothstep(.051,.92,silver)*.884,progress*smoothstep(.032,.034,frame));
	value += grain*.047+.012*dark;
	vec3 tint = vec3(.914,.339,.216);
	vec3 water = vec3(.249,.085,.058);
	water += grain*.033 + .025*sin(p.x*65.);
	vec3 rgb = mix(water,tint*value,smoothstep(.0,.0037,frame));
	float ripple = .013*(bend+line)+.025*smoothstep(.877,.996,front)*abs(tilt);
	rgb += ripple + smoothstep(.978,1.,max(abs(2.*UV.x-1.),abs(2.*UV.y-1.)))*.104;
	ALBEDO = OUTPUT_IS_SRGB ? rgb : pow(max(vec3(.0),rgb),vec3(2.2));
}
