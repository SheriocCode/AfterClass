shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx,cull_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform int region=0;
varying vec3 xyz;
varying vec3 pigment;
varying flat int substance;
void vertex(){
	xyz=VERTEX;
	substance=int(UV.x*10.);
	pigment=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec2 uv=xyz.xz;
	float aged=texture(grain,uv*10.).r-.5;
	float salt=texture(grain,uv*71.).r-.5;
	vec3 c=pigment;
	float steel=substance==3 ? .76 : .0;
	float contact=1.;
	if(region==0){
		float toast=smoothstep(.073,.24,aged+salt*.22);
		c*=vec3(1.,.91,.77)-toast*vec3(.24,.37,.37);
		c*=.78+.2*smoothstep(.05,.082,xyz.y);
	}else if(region==1){
		float edge=smoothstep(.061,.11,length(uv));
		float skin=smoothstep(.26,.32,salt);
		c+=.094*aged+.088*skin;
		c*=vec3(1.,.937,.847)*(1.-edge*.158);
		steel=.23;
	}else if(region==3){
		float edge=max(abs(uv.x/.044),abs(uv.y/.0285));
		c*=1.-smoothstep(.87,1.,edge)*.079;
		c+=.028*sin(uv.y*400.)+.037*aged;
	}else{
		float bowl=length(uv+vec2(.098,.023));
		float plate=length(uv-vec2(.104,-.029));
		if(xyz.y<.044){
			contact*=.58+.42*smoothstep(.058,.139,bowl);
			contact*=.56+.44*smoothstep(.074,.128,plate);
			if(abs(uv.x)<.166) contact*=.72+.28*smoothstep(.002,.016,abs(uv.y-.107));
		}
		if(steel>0.)c+=.057*sin(bowl*3327.)+.037*sin(atan(uv.y+.023,uv.x+.098)*14.);
	}
	c*=1.+.08*aged+.12*salt;
	ROUGHNESS=mix(.787,.474,steel);
	SPECULAR=.164+.112*steel;
	ALBEDO=c*.505*contact;
	EMISSION=c*(region==3 ? .58 : .185)*contact;
}
