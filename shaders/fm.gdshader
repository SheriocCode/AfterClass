shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform sampler2D grain_map:repeat_enable,filter_linear_mipmap;
varying vec3 ink;
varying vec3 here;
varying flat int finish;
void vertex(){
	finish=int(UV.x*10.);
	ink=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
	here=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float n(vec2 uv){return texture(grain_map,uv).r-.5;}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	vec2 uv=here.xy;
	float d=n(uv*19.4);
	float grit=n(uv*208.1);
	vec3 base=ink*(.987+.178*d+.084*grit);
	if(finish==3)base*=1.+.172*n(uv*vec2(6.45,91.5));
	if(finish==6)base*=1.+.163*sin(uv.y*2368.);
	// The dull band falls across the speaker and ends before the scale.
	float line=smoothstep(-.046,.021,uv.x*.35+uv.y+.01+.005*d);
	base=mix(base*vec3(.874,.916,.939),base,line);
	ALBEDO=base;
	ROUGHNESS=.89;
	EMISSION=base*(finish==5?.91:.323);
}
