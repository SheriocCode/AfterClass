shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform sampler2D dust_map:filter_linear_mipmap, repeat_enable;
uniform float dusk = 0.;
void fragment(){
	float n=texture(dust_map,UV*4.).r;
	float s=texture(dust_map,UV*vec2(16.,.86)).r;
	float rim=smoothstep(.61,1.02, UV.y+.31*(n-.5)+.14*(s-.5));
	float condense=clamp(rim*.42+smoothstep(.39,.56,abs(UV.x-.5)+.08*(n-.5))*.36,0.,.64);
	ALBEDO=mix(vec3(.84,.85,.78),vec3(.41,.49,.55),dusk);
	ALPHA=.063+.084*s+condense;
}
