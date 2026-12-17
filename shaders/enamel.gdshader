shader_type spatial;
// Blender keeps one palette per object. Finish codes are constant per triangle.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
uniform float breeze = 0.0;
uniform vec3 leaf_tint=vec3(1.0);
uniform float coast=0.0;
uniform float cinders=0.0;
uniform float sway=0.0;
uniform vec2 puppy=vec2(-200.);
uniform vec3 companion=vec3(-200.);
varying vec3 world_pos;
varying vec3 plane;
varying flat int finish;
varying vec3 tone;
void vertex(){
	finish=int(UV.x*10.);
	tone=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(finish==9){
		float id=round((VERTEX.x+3.47)/.581);
		vec2 hinge=vec2(-3.47+id*.581,2.485);
		float a=sway*(.156*sin(coast*5.61+.074*id)+.038*cos(coast*5.17-id));
		mat2 turn=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
		VERTEX.xy=hinge+turn*(VERTEX.xy-hinge);
		NORMAL.xy=turn*NORMAL.xy;
	}else if(finish==7){
		VERTEX.x+=breeze*.048*sin(TIME*1.12+world_pos.z*1.7+world_pos.x*.61);
		VERTEX.y+=breeze*.06*cos(TIME*1.6+world_pos.x*1.55);
	}else if(finish==6 && world_pos.x < -3.32 && world_pos.x > -4.12){
		float lift=1.-smoothstep(.74,2.96,world_pos.y);
		VERTEX.x+=breeze*lift*lift*(.085+.058*sin(TIME*1.46+world_pos.z*4.-world_pos.y*2.));
	}
	plane=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float noise(vec2 p){return texture(grain_map,p).r-.5;}
void fragment(){
	if(!FRONT_FACING){ NORMAL=-NORMAL; }
	vec3 p=world_pos;
	vec3 an=abs(plane);
	vec2 face=an.y>.68?p.xz:(an.z>.66?p.xy:p.zy);
	// Re-use the actual board at the old window, down to the grain.
	if(finish==1 && an.y>.8 && p.x>146.7 && p.x<148.3 && abs(p.z-.11)<.25 && abs(p.y-.8)<.01){
		face.x-=150.;
	}
	vec3 base=tone;
	float large=noise(face*.33);
	float medium=noise(face*2.3);
	float grit=noise(face*11.);
	float wear=.11*medium+.09*grit+.065*large;
	float ao=1.;
	ROUGHNESS=.83;
	SPECULAR=.074;
	if(finish==1){
		// Grain follows the length of each plank. Restrict the bend to a
		// few millimetres so a desk close-up still looks like varnished wood.
		vec2 uv=face*vec2(.29,3.74);
		uv.y+=.052*noise(face*vec2(.132,.19))+.004*large+.007*sin(uv.x*11.);
		float rings=noise(uv)+.41*noise(uv*vec2(1.76,3.82));
		float pores=noise(uv*vec2(4.63,16.4));
		wear=.075*medium+.091*grit+.071*large+.239*rings+.145*pores;
		base+=vec3(.041,.018,.009)*smoothstep(.2,.4,rings+.22*grit);
		ROUGHNESS=.875+.085*medium;
		SPECULAR=.072;
	}else if(finish==2){
		float streak=noise(face*vec2(3.1,.16));
		float old=smoothstep(.17,.36,large+.37*medium+.13*grit);
		ao*=1.-.22*(1.-smoothstep(0.,.89,p.y+streak*.34));
		wear+=.17*large+.12*streak-.17*old+.088*noise(face*36.);
	}else if(finish==3){
		float score=noise(face*vec2(.92,13.));
		wear+=.16*score+.12*medium;
		ROUGHNESS=.684+.18*grit;
		SPECULAR=.185;
	}else if(finish==4){
		wear+=.14*noise(face*45.);
		SPECULAR=.018;
		ROUGHNESS=.951;
	}else if(finish==5){
		EMISSION=tone*.544;
	}else if(finish==6){
		SPECULAR=.038;
		ROUGHNESS=.94;
		wear+=.19*noise(face*vec2(44.,6.))+.16*noise(face*vec2(3.,29.));
	}else if(finish==7){
		base*=leaf_tint;
		EMISSION=base*.058;
		wear+=.18*medium;
	}else if(finish==8){
		float speckle=noise(face*29.);
		wear+=.19*large+.12*grit+.28*speckle;
		base+=vec3(.073)*smoothstep(.15,.26,speckle);
		SPECULAR=.094;
		ROUGHNESS=.792+.16*medium;
	}
	if(abs(p.x)<4.02 && abs(p.z)<5.01){
		ao*=mix(.77,1.04,clamp(.48-p.x*.133,0.,1.));
		if(p.y>.04 && p.y<.74) ao*=.84;
		if(p.y>3.3) ao*=.86;
	}
	if(p.x>145.8 && p.x<154.2 && abs(p.z)<5.01){
		ao*=.98-.35*exp(-3.*abs(min(4.-abs(p.x-150.),5.-abs(p.z))));
	}
	ao*=.77+.23*smoothstep(0.,.23,p.y);
	if(p.x>1620. && p.x<1810. && finish==8 && plane.y>.55){
		vec2 yard=p.xz-vec2(1710.,0.);
		if(p.y<.135 && p.y>-.12){
			vec2 paws=yard-puppy;
			ao*=1.-.64*exp(-dot(paws,paws)*14.);
			if(yard.x<-2.754 && yard.y>-9.91 && yard.y<-.44){
				float edge=min(abs(yard.y+8.997),min(abs(yard.y+.51),abs(yard.x+10.6)));
				ao*=.62+.38*smoothstep(0.,.57,edge);
				float bark=length(yard-vec2(-4.575,-2.491));
				ao*=.56+.44*smoothstep(.13,.89,bark);
			}else if(yard.y<1.56 && yard.y>-16.9 && abs(yard.x)<2.55){
				ao*=.65+.35*smoothstep(.0,.78,abs(abs(yard.x)-2.44));
				base-=vec3(.046,.048,.043)*exp(-9.*pow(abs(abs(yard.x)-.734),2.));
			}
		}
		vec3 child=vec3(yard.x,p.y,yard.y)-companion;
		ao*=1.-.64*exp(-dot(child,child)*16.);
	}
	if(cinders>.001){
		vec2 delta=p.xz-vec2(2301.136,-5.269);
		float radial=length(delta);
		if(p.y<.014){
			EMISSION+=vec3(.386,.107,.021)*cinders*exp(-1.68*radial);
		}else if(radial<.624){
			float grit_heat=noise(face*vec2(9.,18.));
			float seam=smoothstep(.266,.459,abs(fract(p.y/.123+.18*grit_heat)-.5));
			EMISSION+=vec3(.471,.121,.018)*cinders*mix(.027,.637,smoothstep(-.289,.397,large+medium*.698+.5*grit_heat))*(.27+seam*.768);
		}
	}
	ALBEDO=clamp(base*(1.+wear)*ao,vec3(.009),vec3(.97));
}
