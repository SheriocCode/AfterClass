shader_type spatial;
render_mode unshaded, shadows_disabled, blend_mix, cull_disabled, depth_draw_never;
uniform vec4 light : source_color = vec4(1.,.86,.56,.49);
uniform float sharpness = .17;
uniform float angle = .0;
void fragment(){
	vec2 p = UV*2.-1.;
	float r = length(p)+.033*sin(p.y*7.1+angle)*sin(9.*p.x+angle);
	float mask = 1.-smoothstep(1.-sharpness,1.,r);
	float inside = 1.-smoothstep(.0,1.21,r);
	ALBEDO=light.rgb;
	ALPHA=mask*light.a*(.71+.29*inside);
}
