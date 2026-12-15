shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform sampler2D grain_map:repeat_enable,filter_linear_mipmap;
varying vec3 ink;
varying vec3 here;
varying flat int finish;
void vertex(){
	finish=int(UV.x*10.);
	ink=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
	here=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float n(vec2 p){return texture(grain_map,p).r-.5;}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	vec2 p=here.xy;
	float speck=n(p*124.);
	float d=n(p*13.);
	vec3 base=ink*(.99+.132*d+.108*speck);
	if(finish==1){
		vec2 grain=p*vec2(.968,41.);
		grain.y+=.063*d+.046*sin(grain.x*56.);
		float curl=n(grain)+.286*n(grain*vec2(2.,4.17));
		float drag=n(p*vec2(.7,68.)+curl*.012);
		base*=.996+.416*curl+.253*drag+.241*d;
		base+=vec3(.092,.068,.041)*smoothstep(.184,.321,.815*d+curl+.52*speck);
	}
	if(finish==3)base*=1.+.208*n(p*vec2(6.4,102.3));
	if(finish==6)base*=1.+.134*sin(p.y*2295.);
	if(finish==0 || finish==4){
		float print=smoothstep(.18,.43,d+.5*speck);
		base=mix(base,base*vec3(1.16,1.04,.86),print);
	}
	// A soft stripe of light leaks between the green curtains. Let the
	// metal and the dull Bakelite share the same shadow with the tabletop.
	vec2 q=p+here.z*vec2(.512,-.673);
	float sidelight=q.x*.61+q.y*.395+.008*d;
	float stripe=1.-smoothstep(.01,.052,abs(sidelight+.011));
	float leaves=smoothstep(.017,.188,n(q*.79)+.407*n(q*2.11)+.058*d);
	stripe*=1.-.537*leaves;
	float illum=mix(.091,.89,stripe);
	vec2 edge=abs(p)-vec2(.1,.056);
	float under=length(max(edge,vec2(.0)));
	float ao=here.z<-.032 ? mix(.31,1.,smoothstep(.0,.029,under)) : 1.;
	float shade=.328+.672*(1.-smoothstep(.112,.21,length(p*vec2(1.,1.5))));
	float tone=finish==5?1.:shade*ao;
	ALBEDO=base*illum*tone;
	EMISSION=base*tone*(finish==5?vec3(.71,.64,.51):vec3(.46,.503,.516))+vec3(.017,.026,.033);
	ROUGHNESS=1.;
}
void light(){
	DIFFUSE_LIGHT+=.825*max(0.,dot(NORMAL,LIGHT))*LIGHT_COLOR*ATTENUATION/PI;
}
