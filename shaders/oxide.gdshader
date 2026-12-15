shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform bool cloth=false;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
varying vec3 ink;
varying vec3 here;
varying vec3 local;
varying flat int finish;
void vertex(){
	finish=int(UV.x*10.);
	ink=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
	here=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	local=VERTEX;
}
float n(vec2 p){return texture(grain_map,p).r-.5;}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	vec2 p=here.xz;
	float dust=n(p*126.);
	float smear=n(p*14.);
	vec3 base=ink*(1.+dust*.121+.096*smear);
	if(finish==12){
		vec2 grain=p*vec2(1.18,33.);
		grain.y+=.064*smear+.062*sin(grain.x*47.);
		float wood=n(grain)+.283*n(grain*vec2(2.,4.2));
		float warp=n(p*vec2(.43,61.)+wood*.014);
		base*=.988+.397*wood+.347*warp+.142*smear;
		base+=vec3(.094,.063,.036)*smoothstep(.184,.321,.824*smear+wood+.46*dust);
	}
	if(finish==9){
		base+=vec3(.118,.099,.073)*smoothstep(.135,.353,smear+.51*dust);
		base*=.977+.097*sin(p.y*3661.);
	}
	if(finish==10){
		float roll=length(local.xz);
		base*=1.+.12*sin(roll*6563.)+.085*cos(roll*2786.);
	}
	if(finish==11 || finish==13){
		base*=.968+.109*smear+.092*dust;
		base-=vec3(.031,.064,.083)*smoothstep(.075,.237,smear+.081*dust);
	}
	vec2 pc=mat2(vec2(.977,.211),vec2(-.211,.977))*p;
	vec2 edge=abs(pc)-vec2(.049,.031);
	float under=length(max(edge,vec2(.0)));
	float ao=mix(.49,1.,smoothstep(.0,.0084,under));
	if(here.y>.001)ao=1.;
	if(cloth){
		ao=.95;
		if(finish==14){
			float warp=n(p*vec2(11.,105.))+.511*n(p*vec2(72.,4.5));
			base*=.938+.187*warp+.096*n(p*37.);
			base*=.59+.41*smoothstep(-.02,.067,abs(p.x)-.029+abs(p.y)*.4);
		}
	}
	// Daylight falls off before the back of the desk. No self-lit plastic.
	vec2 sun=p+here.y*vec2(-.56,.43);
	float threshold=sun.x+.554*sun.y+.0045*smear;
	float shade=1.-smoothstep(.018,.05,threshold);
	shade*=.086+.914*smoothstep(.011,.024,abs(threshold+.068));
	shade*=.256+.744*smoothstep(.005,.028,abs(sun.y-.044*sun.x+.057));
	float leaves=smoothstep(.011,.243,n(p*.86)+.464*n(p*2.36)+.093*smear);
	shade*=1.-.54*leaves;
	float mist=.38+.62*(1.-smoothstep(.021,.128,length((p+vec2(.012,.0))*vec2(1.,.917))));
	if(cloth && finish!=14){
		shade=.714+.286*shade;
		mist=1.;
	}
	ALBEDO=base*ao*shade*mist;
	EMISSION=base*ao*vec3(.364,.45,.492)*mist+vec3(.018,.027,.033);
	ROUGHNESS=1.;
}
void light(){
	DIFFUSE_LIGHT+=.813*max(0.,dot(NORMAL,LIGHT))*LIGHT_COLOR*ATTENUATION/PI;
}
