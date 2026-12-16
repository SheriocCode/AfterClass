shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D lamp : source_color,filter_linear,repeat_disable;

void fragment() {
	vec2 p = UV - .5;
	float vignette = smoothstep(.05, .5, dot(p, p));
	float rib = .024 * cos(1793.*p.y) + .018 * sin(1453.*p.x);
	vec2 u = clamp(UV, .001, .999);
	vec3 ink = texture(lamp,u).rgb;
	ink.r = mix(ink.r, texture(lamp,u + vec2(.00094,.0)).r, .38);
	ink.b = mix(ink.b, texture(lamp,u - vec2(.00131,.0)).b, .28);
	float bulb = .944 + .009*cos(TIME*7.) + .004*sin(TIME*42.);
	ALBEDO = ink * (bulb - .51*vignette + rib) + vec3(.012,.013,.014);
}
