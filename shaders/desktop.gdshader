shader_type spatial;
// Only used by the orthographic still life. Close-up bevels cast real
// shadows. A soft diagonal mullion lies across the window-side of the desk.
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
varying vec3 ink;
varying vec3 here;
varying flat int stock;
varying float light_mask;

float n(vec2 p){return texture(grain_map,p).r-.5;}

void vertex(){
	stock=int(UV.x*10.);
	ink=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
	here=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float a=here.x+.73*here.z-here.y*.72;
	light_mask=a;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	vec2 p=here.xz;
	float seed=n(p*1.51);
	float grit=n(p*39.);
	vec3 c=ink;
	if(stock==1){
		vec2 uv=p*vec2(1.,19.);
		uv.y+=.046*seed+.023*n(p*vec2(1.69,3.87))+.023*sin(13.*uv.x);
		float bands=n(uv);
		float sap=n(uv*vec2(1.6,5.7));
		c*=.994+.28*bands+.24*sap+.085*seed+.08*grit;
		c+=vec3(.068,.046,.026)*smoothstep(.213,.331,bands+.37*sap+.129*seed);
		float ring=abs(length(p-vec2(-.259,-.146))-.03974+.002*seed);
		c*=1.-.16*(1.-smoothstep(.00071,.0024,ring));
	}else{
		c*=1.+.125*seed+.25*grit;
	}
	float a=light_mask;
	float b=p.y-.26*p.x+here.y*.545;
	float window=smoothstep(-.195,-.145,a)*smoothstep(-.257,-.223,b)*(1.-smoothstep(.118,.164,b));
	window*=.244+.756*smoothstep(.008,.031,abs(a-.149));
	window*=.32+.68*smoothstep(.011,.027,abs(b+.17));
	float leaves=smoothstep(.083,.295,.5*n(p*.588)+n(p*vec2(.48,.659)));
	window*=1.-.414*leaves;
	float edge=1.-.51*smoothstep(.22,.473,length(p*vec2(.937,1.28)));
	ALBEDO=c*vec3(.916,.797,.638)*edge*window;
	EMISSION=c*vec3(.393,.471,.536)*edge+vec3(.019,.026,.031);
	ROUGHNESS=1.;
}
void light(){
	DIFFUSE_LIGHT+=.79*max(0.,dot(NORMAL,LIGHT))*LIGHT_COLOR*ATTENUATION/PI;
}
