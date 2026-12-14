shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform sampler2D marks : filter_linear;
uniform sampler2D dust : repeat_enable, filter_linear_mipmap;
void fragment(){
	float wipe=texture(marks,UV).r;
	float d=texture(dust,UV*vec2(1.71,11.3)).r;
	float chalk=texture(dust,UV*vec2(4.92,3.5)).r;
	if(wipe<.4) discard;
	ALBEDO=vec3(.071,.198,.166)+vec3(.119,.137,.139)*(d-.24)+vec3(.067)*(chalk-.33);
	ROUGHNESS=.87;
	ALPHA=.99;
	ALPHA_SCISSOR_THRESHOLD=.5;
}
