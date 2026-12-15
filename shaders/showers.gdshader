shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float seconds=0.;
uniform float rain=1.;
void vertex(){
	vec3 p=VERTEX;
	float y=fract(INSTANCE_CUSTOM.r-seconds*(.78+INSTANCE_CUSTOM.b*.489));
	p.y+=13.*y-6.;
	p.x+=.61*y;
	p.z+=.81*y;
	VERTEX=p;
}
void fragment(){
	ALBEDO=vec3(.55,.706,.768);
	ALPHA=(.079+.143*UV.y)*rain;
}
