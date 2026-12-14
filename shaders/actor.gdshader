shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
uniform sampler2D dye : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D detail : hint_normal, filter_linear_mipmap;
uniform bool father = false;
uniform float close_eyes=0.;
uniform float speak=0.;
uniform float mood=0.;
float oval(vec2 off,vec2 stretch) {
	vec2 p=off/stretch;
	return exp(-dot(p,p));
}
void fragment(){
	vec3 base=texture(dye,UV).rgb;
	float value=dot(base,vec3(.26,.60,.14));
	float skin=COLOR.r*smoothstep(.17,.43,value);
	float soft=COLOR.r*(1.-smoothstep(.12,.35,value));
	vec3 tint=mix(vec3(value),base,father?.485:.819);
	tint*=father?vec3(.778,.812,.852):vec3(.821,.832,.869);
	vec3 coat=base*vec3(.92,.948,.973);
	vec2 face=vec2(UV2.x-.5,.5-UV2.y)/3.;
	if(father){
		// A warm patch on the original collar extends into the exposed neck.
		float neck=smoothstep(.088,.281,base.r-base.b)*smoothstep(.18,.52,value);
		skin=max(skin,neck);
		tint=mix(tint,vec3(.78,.754,.754)*value,neck*.23);
		float throat=smoothstep(.075,.149,-face.y)*smoothstep(.115,.513,value)*COLOR.r;
		tint=mix(tint,vec3(.926,.745,.699)*(.424+.325*value),throat*.84);
		vec2 fatigue=vec2(abs(face.x+.0037)-.0334,face.y+.0118);
		float crease0=oval(fatigue-vec2(0.,.15*fatigue.x),vec2(.019,.0037));
		tint-=vec3(.029,.044,.041)*crease0;
		float beard=fract(4375.7*sin(dot(floor(face*1348.),vec2(71.78,13.37))));
		tint=mix(tint,tint*vec3(.84,.907,.914),COLOR.b*(.47+.51*beard));
		tint=mix(tint,vec3(value*.72,.75*value,.75*value),COLOR.b*.46);
		vec2 eye=vec2(abs(face.x+.0039)-.0334,face.y);
		float whites=oval(eye,vec2(.018,.0081));
		float lid=1.-smoothstep(.1,.92,length(eye/vec2(.022,.0115)));
		float pocket=oval(eye-vec2(.002,-.01),vec2(.018,.0041));
		float cheek=oval(eye-vec2(.009,-.025),vec2(.023,.016));
		float mouth=oval(face-vec2(-.003,-.0726),vec2(.025,.005));
		float trough=oval(eye-vec2(.003,-.014+.21*eye.x),vec2(.018,.002));
		float crease=oval(eye-vec2(.003,.0072-.16*eye.x),vec2(.0145,.0023));
		float line=oval(vec2(abs(face.x+.003)-.029+.35*(face.y+.067),face.y+.067),vec2(.0028,.016));
		tint*=1.-.121*pocket-.117*mouth-.084*trough-.155*crease-.076*line;
		tint*=1.-.19*mouth*speak;
		tint*=1.-.072*oval(vec2(face.x+.002,face.y-.049-.21*face.x*face.x),vec2(.036,.0011));
		tint+=cheek*vec3(.009,-.006,-.006);
		tint=mix(tint,vec3(.462,.364,.329),lid*close_eyes);
		vec3 brown=vec3(1.026,.893,.769)*value;
		tint=mix(tint,brown*.594,whites*(1.-close_eyes));
		coat=mix(coat,brown*.82,whites);
		// Fine grey hairs on the inside of the eyebrows and an upper-lid shadow.
		float brow=oval(eye-vec2(.001,.0256),vec2(.035,.009));
		coat+=vec3(.141,.121,.106)*brow*(.86+.246*sin(2118.*face.x-1900.*face.y));
		coat=mix(coat,tint,close_eyes*whites);
		// Smooth over the dark atlas fringe on the two sides of the neck.
		float seam=smoothstep(.08,.103,-face.y)*(1.-smoothstep(.206,.279,-face.y))*COLOR.r;
		seam*=smoothstep(.036,.056,abs(face.x))*(1.-smoothstep(.074,.098,abs(face.x)));
		skin=max(skin,seam);
		tint=mix(tint,vec3(.592,.465,.432),seam*.75);
	}else{
		vec2 eye=vec2(abs(face.x+.008)-.0301,face.y);
		float cheek=oval(eye-vec2(.009,-.022),vec2(.020,.010));
		float pocket=oval(eye-vec2(.0,-.004),vec2(.019,.0057));
		float lip=oval(face-vec2(-.004,-.054),vec2(.021,.0069));
		tint*=1.+pocket*.045;
		float line=oval(face-vec2(-.004,-.0508),vec2(.019,.0029));
		tint*=1.-.21*speak*line;
		float rim=oval(eye-vec2(0.,.016),vec2(.016,.0059));
		coat+=vec3(.056,.052,.048)*rim;
		tint+=vec3(.022,.002,.003)*cheek*mood;
		coat+=vec3(.09,.071,.068)*pocket;
		tint*=1.+vec3(.021,-.047,-.018)*cheek+vec3(.02,-.058,-.035)*lip;
		coat=mix(coat,coat*vec3(.89,.94,1.022)+vec3(.004,.009,.024),(1.-COLOR.r)*(1.-smoothstep(.17,.4,value)));
		coat=mix(coat,coat*vec3(.79,.91,.931),soft*.742);
	}
	ALBEDO=mix(coat,tint,skin)+vec3(.075,.064,.056)*COLOR.g*soft;
	EMISSION=ALBEDO*(skin*(father?.061:.085)+soft*.018);
	ROUGHNESS=.9;
	NORMAL_MAP=texture(detail,UV).rgb;
	NORMAL_MAP_DEPTH=mix(.36,.12,COLOR.r);
}
