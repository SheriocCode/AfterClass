shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float lit=0.;
varying vec3 tone;
varying vec3 spot;

void vertex(){
	tone=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
	spot=VERTEX;
}

void fragment(){
	// Dirt stays opaque. Rotate the shell in the light as much as you like.
	// No outline of a chick is hidden on the other side.
	float thin=pow(clamp(dot(NORMAL,VIEW),.0,1.),.54);
	float chalk=smoothstep(.45,.85,tone.r);
	float speck=fract(sin(dot(floor(spot.xy*911.),vec2(61.669,78.65)))*4823.137);
	float glow=lit*thin*chalk;
	ALBEDO=tone*(.97+speck*.041)*(1.-glow*.43);
	ROUGHNESS=.91;
	SPECULAR=.033;
	EMISSION=vec3(.936,.361,.089)*glow*(.812+.18*smoothstep(-.027,.032,spot.y));
}
