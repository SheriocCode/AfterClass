shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform sampler2D dust : repeat_enable, filter_linear_mipmap;
void fragment(){
	vec2 pos=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xz;
	vec2 t=(INV_VIEW_MATRIX * vec4(VERTEX,1.)).xy;
	vec2 uv=t+pos;
	float film=texture(dust,uv*vec2(.71,1.23)).r;
	float rain=texture(dust,uv*vec2(16.,.88)).r;
	float ghost=1.-smoothstep(.0,.15,abs(t.y-2.243+film*.041));
	ALBEDO=mix(vec3(.177,.264,.288),vec3(.647,.728,.676),ghost);
	ALPHA=.064+.16*film+.083*rain+.123*ghost;
}
