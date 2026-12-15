shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform int kind;
uniform float seconds;
varying float warmth;
varying float life;
void vertex(){
	vec3 p=VERTEX;
	vec3 seed=INSTANCE_CUSTOM.rgb;
	float t=fract(seed.r+seconds*(.413+.574*seed.g));
	warmth=seed.b;
	life=t;
	if(kind==0){
		p.xy*=.27+.863*t;
		p.y+=.587*t;
		p.x+=sin(2.38*t+3.63*seed.b)*.089*t;
	}else if(kind==1){
		t=fract(seed.r-seconds*(.17+seed.g*.142));
		life=t;
		p.y+=4.382*t;
		p.x+=.498*t+.197*sin(6.283*t+3.214*seed.b);
	}else if(kind==2){
		p.y+=1.47*t;
		p.x+=.413*t*t*(seed.b-.5);
	}else{
		p.x+=.065*sin(8.*seconds+seed.g*19.)*(1.-UV.y);
		p.y+=.236+sin(6.*t)*.043+.127*seed.b;
	}
	VERTEX=p;
}
void fragment(){
	vec2 r=2.*UV-1.;
	float opacity=smoothstep(.0,.18,life)*(1.-smoothstep(.39,1.,life));
	if(kind==0){
		ALBEDO=vec3(.871,.843,.765);
		ALPHA=.129*(1.-smoothstep(.01,1.,dot(r,r)))*opacity;
	}else if(kind==1){
		ALBEDO=vec3(.772,.803,.854);
		ALPHA=.657*(1.-smoothstep(.07,.923,dot(r,r)))*opacity;
	}else if(kind==2){
		ALBEDO=mix(vec3(1.,.34,.056),vec3(.981,.728,.367),warmth);
		ALPHA=.925*opacity;
	}else{
		r.x*=2.34-.94*r.y;
		ALBEDO=mix(vec3(.851,.073,.016),vec3(1.,.521,.077),smoothstep(-.7,.61,r.y));
		ALPHA=.933*(1.-smoothstep(.23,1.,dot(r,r)))*(.61+.39*opacity);
	}
}
