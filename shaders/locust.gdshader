shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 tint;
varying flat float kind;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	kind=UV.x;
	if(kind>.6){
		VERTEX.x+=.049*sin(TIME*1.1+pos.z*.621+pos.x*1.1);
		VERTEX.y+=.064*cos(TIME*1.53+pos.x*1.393);
	}
	tint=OUTPUT_IS_SRGB?pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)):COLOR.rgb;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec2 p=pos.xz+pos.y*vec2(.782,.316);
	vec2 swish=vec2(sin(TIME*1.72+p.y*.46),cos(TIME*1.5+p.x*.347))*.0032;
	float big=texture(grain_map,p*.194+swish).r;
	float thin=texture(grain_map,(pos.zy+pos.x*.755)*.867+swish).r;
	float fleck=texture(grain_map,(p*.93+pos.y*.246)*1.5-swish).r;
	float edges=.18*big+.46*thin+.36*fleck;
	if (kind>.6 && edges<.394) discard;
	ALBEDO=tint*(.48+.63*big+.84*(thin-.39)+.37*(fleck-.37));
	SPECULAR=.052;
	ROUGHNESS=.988;
	EMISSION=tint*.08;
}
