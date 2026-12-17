shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D roll : source_color, filter_linear, repeat_disable;
uniform float coming = 0.0;
uniform bool quiet = false;

void fragment(){
	vec2 p=UV;
	vec3 page=texture(roll,p).rgb;
	// Light from the window side of the old classroom, with a soft fold.
	float shadow=smoothstep(.04,.47,p.x-.13*p.y);
	float speck=fract(52.982*fract(dot(floor(p*vec2(900.,620.)),vec2(.0671,.00584))))-.5;
	float stain=.21*shadow+.08*cos(8.*p.y-2.3*p.x);
	float alpha=quiet ? coming : smoothstep(0.,1.,coming*(1.4-stain)+.23*stain-.075);
	ALBEDO=page*(1.-.15*shadow+speck*.082);
	ALPHA=alpha;
}
