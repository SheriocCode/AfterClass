shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D ink : source_color, filter_linear, repeat_disable;
uniform bool moving = false;
uniform bool rest = false;
uniform float lift : hint_range(0,1) = 0.;

varying float fold;

void vertex() {
	// The right thumb only lifts a short edge. The drawings are visible
	// through the whole movement, even when stepping one frame at a time.
	float x = max(UV.x - .75 + .043 * (UV.y - .5), 0.);
	fold = x * (2.78 + UV.y * 6.97) * lift;
	if (moving) {
		VERTEX.y += .00031 + .117 * x * (1. - cos(fold));
		VERTEX.x -= .234 * x * (1. - cos(fold*.87));
	}
}

void fragment() {
	vec3 color = texture(ink,UV).rgb;
	float grain = fract(sin(dot(floor(UV*vec2(740.,444.)),vec2(23.4171,15.828))) * 1251.96);
	float shadow = abs(UV.y - .44) * .025 + (.5-grain) * .036;
	if (moving) {
		if(fold < .006) discard;
		if (fold > 1.55) color = mix(vec3(.803,.721,.556),color,.19);
		shadow += .16 * sin(fold*1.51);
	} else {
		shadow += lift * .16 * smoothstep(.718,.949,UV.x);
	}
	ALBEDO = color * (1. - shadow) * (rest ? vec3(.73,.695,.615) : vec3(.97,.984,.948));
}
