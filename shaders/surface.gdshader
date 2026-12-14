shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
varying vec3 world_pos;
varying vec3 plane;
varying flat float surface_kind;

void vertex(){
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	plane=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	surface_kind=INSTANCE_CUSTOM.x;
}
float noise(vec2 p){return texture(grain_map,p).r-.5;}
void fragment(){
	vec3 p=world_pos;
	vec3 an=abs(plane);
	vec2 face=an.y>.68?p.xz:(an.z>.66?p.xy:p.zy);
	vec3 base=COLOR.rgb;
	float large=noise(face*.47);
	float medium=noise(face*2.7);
	float grit=noise(face*12.);
	float micro=noise(face*43.);
	float wear=.13*medium+.08*grit+.09*large;
	float ao=1.;
	ROUGHNESS=.88;
	SPECULAR=.084;
	if(surface_kind<.5){
		// Dull enamel, metal, paper, painted trim.
		wear+=.12*micro;
	}else if(surface_kind<1.5){
		// Varnished pine, longitudinal grain and worn edges.
		vec2 uv=face*vec2(.74,7.);
		uv.y+=.12*medium+.11*large;
		float rings=noise(uv)+.34*noise(uv*vec2(3.,4.));
		wear+=.45*rings+.23*noise(uv*vec2(1.,13.))+.09*micro;
		vec2 edge=min(UV,1.-UV);
		base=mix(base,vec3(.85,.65,.42),.27*(1.-smoothstep(.002,.015,min(edge.x,edge.y))));
		ROUGHNESS=.749+.16*medium;
		SPECULAR=.122;
	}else if(surface_kind<2.5){
		// Chalky plaster, patched paint, dust and damp marks near skirting.
		float drips=noise(face*vec2(4.2,.4));
		float waterline=1.-smoothstep(.08,.82,p.y+.18*medium+.25*drips);
		float mottling=noise(face*.203)+.48*medium+.15*grit;
		wear-=.134*smoothstep(.09,.32,mottling);
		wear-=.08*smoothstep(.13,.19,-mottling);
		if(p.x>6.4 && p.x<6.8 && p.z>4.5){
			float plaster=smoothstep(.21,.244,-mottling-.092*abs(p.y-1.3));
			base=mix(base,vec3(.49,.437,.354),.68*plaster);
			wear-=.14*drips;
		}
		wear+=.12*large+.08*grit+.12*micro-.18*waterline;
		float chips=smoothstep(.187,.26,large*.77+medium*.55+grit*.32+micro*.18);
		base=mix(base,vec3(.72,.651,.52),chips*.49);
		ao*=1.-.26*exp(-abs(p.y-.12)*4.)-.21*exp(-abs(p.y-3.55)*3.6);
	}else if(surface_kind<3.5){
		// Terrazzo, dull joints and small reflected patches of sky.
		wear+=.19*grit+.32*micro+.18*large;
		base+=vec3(.15)*smoothstep(.16,.29,micro);
		base-=vec3(.08)*(1.-smoothstep(-.32,-.185,micro));
		vec2 edge=min(UV,1.-UV);
		ao*=.78+.22*smoothstep(0.,.014,min(edge.x,edge.y));
		ROUGHNESS=.706+.226*large;
		SPECULAR=.184;
	}else{
		// Old chalk on a wet-wiped blackboard.
		float wipe=noise(face*vec2(.58,5.3)+vec2(0.,.13*sin(face.x*4.)));
		base+=vec3(.13,.147,.14)*max(0.,.34+wipe+large*.6+grit*.4);
		ao*=smoothstep(.0,.05,min(UV.x,1.-UV.x))*.23+.77;
	}
	if(abs(p.x)<4.02 && abs(p.z)<5.01){
		float wall_dist=min(4.-abs(p.x),5.-abs(p.z));
		if(an.y>.72) ao*=1.-.34*exp(-abs(wall_dist)*3.7);
		ao*=mix(.76,1.09,clamp(.48-p.x*.133,0.,1.));
		if(p.y>.05 && p.y<.74) ao*=.77;
		if(p.y>3.3) ao*=.86;
	}
	ALBEDO=clamp(base*(1.+wear)*ao,vec3(.008),vec3(1.));
}
