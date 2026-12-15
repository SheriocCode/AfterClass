shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, shadows_disabled, unshaded;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float strength;
void fragment(){
	vec2 p=vec2((UV.x-.5)*2.,.967-UV.y);
	float d=length(p)-.706;
	float vapor=texture(grain,UV*vec2(.116,.086)-vec2(.014,.021)*TIME).r;
	float haze=(1.-smoothstep(.07,.367,abs(d)))*.139;
	vec3 band=.618+.324*cos(vec3(.0,-2.12,-4.736)+(d-.06)*-40.);
	vec3 paint=mix(vec3(.935,.947,.921),band,smoothstep(.03,.58,strength));
	float ink=(1.-smoothstep(.016,.107,abs(d)))*.568;
	float extent=smoothstep(.01,.27,p.y)*(.494+vapor*.686);
	ALBEDO=OUTPUT_IS_SRGB?paint:pow(paint,vec3(2.2));
	ALPHA=strength*extent*(ink+haze);
}
