shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D wear_map : repeat_enable, filter_linear_mipmap;
uniform vec3 paint_color : source_color;
uniform bool timber = false;
uniform bool interior = false;
varying vec3 p;
varying vec3 normal_w;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	normal_w=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float worn(vec2 uv){return texture(wear_map,uv).r-.5;}
void fragment(){
	vec3 n=abs(normal_w);
	vec2 uv=n.y>.6?p.xz:(n.x>.6?p.zy:p.xy);
	float large=worn(uv*.31);
	float medium=worn(uv*1.8);
	float grit=worn(uv*13.);
	float dust=large*.29+medium*.24+grit*.17;
	float ao=1.;
	if(timber){
		float growth=worn(uv*vec2(.8,13.)+vec2(0.,.16*medium));
		dust+=.36*growth;
		ao*=.76+.24*smoothstep(0.,.78,p.y);
	}else if(n.y>.6){
		dust+=.31*worn(uv*31.)+.1*medium;
		if(interior) ao*=.98-.47*exp(-3.*abs(min(4.-abs(p.x-150.),5.-abs(p.z))));
	}else{
		float soak=1.-smoothstep(.1,1.26,p.y+medium*.37);
		ao*=1.-.29*soak;
		dust-=.28*smoothstep(.10,.34,large+.6*medium);
		dust+=.14*worn(uv*vec2(4.,.38));
	}
	ALBEDO=paint_color*ao*clamp(.964+dust,.44,1.24);
	SPECULAR=.18;
	ROUGHNESS=clamp(.84+medium*.19,.62,.99);
}
