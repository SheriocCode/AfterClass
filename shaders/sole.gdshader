shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
void fragment(){
	vec2 p = (UV-.5)*vec2(2.,2.);
	ALBEDO = vec3(.012,.006,.004);
	ALPHA = .71*(1.-smoothstep(.38,1.,length(p)));
}
