shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
void fragment() {
	float d=length(UV-.5)*2.;
	float air=(1.-smoothstep(.07,1.,d))*(.27+.59*exp(-7.*d));
	ALPHA=min(1.,air+1.-smoothstep(.062,.107,d));
	ALBEDO=mix(vec3(1.,.963,.783),vec3(.985,.671,.324),smoothstep(.075,.29,d));
}
