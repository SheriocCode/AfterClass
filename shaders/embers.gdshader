shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform int kind;
uniform float seconds;
varying float warmth;
varying float life;
void vertex(){
	// A flake occupies the same solid angle from either side of the fire.
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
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
		p.x*=.642+seed.g*.827;
		p.y*=.617+.664*sin(t*3.14159)+.353*seed.r;
		p.x+=.057*sin(6.*seconds+seed.g*19.)*(1.-UV.y);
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
		ALPHA=.839*opacity*(1.-smoothstep(.11,1.,dot(r,r)));
	}else{
		r.x+=sin(7.94*r.y-5.*seconds+warmth*22.)*.176*(1.-r.y);
		r.x*=1.773-.573*r.y;
		ALBEDO=mix(vec3(.851,.073,.016),vec3(1.,.521,.077),smoothstep(-.7,.61,r.y));
		ALPHA=.721*(1.-smoothstep(.082,.997,dot(r,r)))*(.117+.883*opacity);
	}
}
