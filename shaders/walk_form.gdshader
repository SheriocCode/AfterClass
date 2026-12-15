shader_type spatial;
render_mode cull_disabled,specular_disabled,ambient_light_disabled;
uniform sampler2D impression:source_color,filter_linear;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform int sheet=0;
uniform float turn=0.;
uniform float pull=0.;
varying vec3 pigment;
varying vec3 here;
varying flat int kind;
varying vec2 tex;

void vertex(){
	pigment=OUTPUT_IS_SRGB?pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)):COLOR.rgb;
	kind=int(UV.x*10.);
	tex=VERTEX.xz/vec2(.3,.2304)+.5;
	if(sheet==1 || sheet==3){
		// Both leaves roll back over the clips. The radius changes as the
		// reader raises the far edge. Per-row tangent keeps the leaf length.
		float z0=-.1092;
		float z=VERTEX.z-z0;
		float t=turn*3.002;
		float bend=sin(turn*PI)*.972;
		float k=6.20*bend;
		float angle=t+k*(z-.096);
		if(k>.0005){
			float a=t-k*.096;
			VERTEX.z=z0+(sin(angle)-sin(a))/k;
			VERTEX.y+=(cos(a)-cos(angle))/k;
		}
		else{
			VERTEX.z=z0+z*cos(t);
			VERTEX.y+=z*sin(t);
		}
		NORMAL.yz=mat2(vec2(cos(angle),-sin(angle)),vec2(sin(angle),cos(angle)))*NORMAL.yz;
		if(sheet==3){
			VERTEX.x+=.361*pull;
			// The carbon is cut thinner. Keep the visible edge tucked
			// against the back of the curling page while it flips over.
			VERTEX.y-=turn*.001;
		}
	}
	here=VERTEX;
}

float n(vec2 p){return texture(grain,p).r-.5;}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	vec2 p=here.xz;
	float grit=n(p*93.);
	float scuff=n(p*15.);
	vec3 base=pigment*(.971+.071*grit+.069*scuff);
	if(kind==1){
		vec2 groove=p*vec2(1.4,27.);
		groove.y+=.08*scuff+.113*sin(groove.x*37.);
		base*=1.+.416*n(groove)+.24*n(p*vec2(3.4,173.));
	}
	if(sheet==1 || sheet==2){
		vec4 printed=texture(impression,tex);
		base=mix(base,printed.rgb,printed.a*(FRONT_FACING?.969:.15));
		float v=tex.x-.483+.008*scuff;
		base*=1.-.058*(1.-smoothstep(.0,.0034,abs(v)));
		base*=1.+.054*(1.-smoothstep(.0,.0042,abs(v-.004)));
		if(sheet==1)base*=vec3(.955+.045*pull,.966+.034*pull,1.);
	}
	vec2 sun=p+here.y*vec2(-.63,.42);
	float edge=sun.x*.74+.393*sun.y+.009*scuff;
	float panel=smoothstep(.017,.046,abs(edge-.026));
	float bough=.877+.123*smoothstep(-.36,.30,n(sun*.57)+n(sun*1.547)*.61);
	float side=1.-smoothstep(.073,.19,-edge);
	float strength=(.56+.44*panel)*(.71+.29*side)*bough;
	vec2 d=abs(p)-vec2(.15,.106);
	float shadow=mix(.41,1.,smoothstep(.0,.014,length(max(d,vec2(0.)))));
	if(here.y>.001)shadow=1.;
	ALBEDO=base*strength*shadow;
	EMISSION=base*shadow*vec3(.422,.484,.511)+vec3(.016,.025,.038);
	ROUGHNESS=1.;
}
void light(){
	DIFFUSE_LIGHT+=.821*max(0.,dot(NORMAL,LIGHT))*LIGHT_COLOR*ATTENUATION/PI;
}
