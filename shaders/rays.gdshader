shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform vec3 color : source_color = vec3(1.,.835,.545);
void fragment(){
	vec2 q=UV;
	float rays=smoothstep(.18,.3,q.x)*(1.-smoothstep(.56,.81,q.x));
	float film=texture(grain,q*vec2(1.8,.16)-TIME*.0011).r;
	float mask=sin(q.x*61.8+.76*film);
	float panes=.43+smoothstep(-.86,-.4,mask)*.54;
	float falloff=smoothstep(.0,.069,q.y)*(1.-smoothstep(.016,1.,q.y));
	ALBEDO=color;
	ALPHA=.048*rays*panes*falloff*(.65+film);
}
