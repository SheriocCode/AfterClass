shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
uniform float travel = 0.;
uniform vec2 canopy = vec2(-100.);
varying float show;
void vertex(){
	float h=fract(INSTANCE_CUSTOM.r-travel*(1.24+.627*INSTANCE_CUSTOM.b));
	vec3 world=MODEL_MATRIX[3].xyz;
	vec2 p=vec2(world.x-3300.,world.z)+vec2(.83,.51)*h;
	vec3 v=VERTEX;
	v.y+=h*6.;
	v.x+=.83*h;
	v.z+=.51*h;
	float span=length(canopy-p);
	bool roof=p.x>1.238&&p.y< -8.13&&p.y> -14.94&&v.y<2.85;
	show=(roof||(v.y<2.26&&span<.817))?0.:smoothstep(.0,.406,v.y);
	VERTEX=v;
}
void fragment(){
	ALBEDO=vec3(.592,.701,.737);
	ALPHA=(.071+.13*UV.y)*show;
}
