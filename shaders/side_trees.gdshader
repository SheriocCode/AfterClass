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
		VERTEX.x+=.051*sin(TIME*1.43+pos.z*.662+pos.y);
		VERTEX.y+=.046*cos(TIME*1.86+pos.x*1.59+pos.y*1.03);
	}
	tint=OUTPUT_IS_SRGB?pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)):COLOR.rgb;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	if(kind>.6){
		vec2 p=pos.xy+pos.z*vec2(.572,.425);
		float wide=textureLod(grain_map,p*.071,0.).r;
		float fleck=textureLod(grain_map,pos.yz*.213+pos.x*.164,0.).r;
		float s=textureLod(grain_map,p*.36,0.).r;
		float leaves=wide*.34+fleck*.39+s*.27;
		if(leaves<.522)discard;
		ALBEDO=tint*(.54+.98*wide+.34*(s-.345))*(.71+.26*smoothstep(3.,14.,pos.y));
		EMISSION=tint*.093;
	}else{
		ALBEDO=tint;
	}
	SPECULAR=.032;
	ROUGHNESS=.984;
}
