shader_type canvas_item;
uniform sampler2D frame : hint_screen_texture, filter_linear_mipmap;
uniform float scan_height=405.;
uniform float cold = 0.;
uniform float darken = 0.;
uniform float quiet = 0.;
uniform float fright = 0.;
uniform float memory = 1.;
uniform float eyelet = 0.;
uniform float shutter = 0.;
uniform float blink = 0.;


float luma(vec3 c){return dot(c,vec3(.27,.61,.12));}
float grain(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 uv=SCREEN_UV;
	vec2 q=uv-.5;
	float edge=dot(q,q);
	float aperture=0.;
	if(eyelet>.01){
		float aspect=SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x;
		vec2 centre=vec2(.5,.45);
		vec2 plane=(uv-centre)*vec2(aspect,1.);
		aperture=length(plane)*2.43;
		// Reverse the view through the brass peephole, preserving the
		// circular boundary even on a wide monitor. Colour falloff below.
		uv=.5+plane*vec2(1./aspect,1.)*(.717+.416*aperture*aperture);
		uv=clamp(uv,.003,.997);
	}
	// A single sampling grid for scenery, actors and props. Captions draw afterwards.
	vec2 grid=vec2(round(scan_height*SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x),scan_height);
	if(memory>.1) uv=(floor(uv*grid)+.5)/grid;
	float blur=memory*(.52+edge*1.25);
	vec2 shift=q*edge*(.004*memory+.008*fright);
	vec3 c=textureLod(frame,uv,0.).rgb;
	if(memory>.1){
		vec3 smear=textureLod(frame,uv,1.65).rgb;
		c=mix(c,smear,.22+.29*edge);
		c.r=mix(c.r,textureLod(frame,uv+shift,blur).r,.57);
		c.b=mix(c.b,textureLod(frame,uv-shift,blur).b,.65);
		vec3 broad=textureLod(frame,uv,4.55).rgb;
		vec3 wide=textureLod(frame,uv,6.4).rgb;
		vec3 bright=textureLod(frame,uv,2.85).rgb;
		vec3 fog=.51*max(bright-.61,vec3(0.))+.49*max(broad-.566,vec3(0.))+.28*max(wide-.54,vec3(0.));
		// Keep the haze in recesses. Do not re-light the whites of paper signs.
		c+=(.293-.162*smoothstep(.544,.947,luma(c)))*fog*mix(vec3(1.,.91,.75),vec3(.67,.85,.93),cold);

	}
	float y=luma(c);
	c=mix(vec3(y),c,.836-.13*fright-memory*.205);
	c=(c-.38)*(1.12-.07*memory)+.351;
	vec3 toe=mix(vec3(.026,.053,.053),vec3(.014,.035,.045),cold);
	c+=toe*(1.-smoothstep(0.,.65,y));
	c*=mix(vec3(1.025,1.008,.982),vec3(.96,1.025,1.03),cold);
	// Roll off by luminance, keeping the colour of early and late light.
	float peak=max(c.x,max(c.y,c.z));
	float knee=max(0.,peak-.684);
	c*=1.-knee*(1.-1./(1.+knee*1.98))/max(.001,peak);
	c*=1.-smoothstep(.07,.55,edge)*(.32+fright*.43);
	if(memory>.1){
		c+=vec3(.024,.038,.033)*(1.-smoothstep(.02,.48,y));
		c*=mix(vec3(.965,.983,.977),vec3(.96,1.017,.97),cold);
		// Dither at the scene resolution. Keep noise finer than the picture.
		float grain_cell=grain(floor(uv*grid));
		c=floor(c*57.+grain_cell)/57.;
		float t=floor(TIME*18.);
		float film=grain(floor(FRAGCOORD.xy)+t);
		float chroma=grain(floor(FRAGCOORD.xy*.47)-t);
		c+=((film-.5)*.026+(chroma-.5)*.015)*(.8+.4*fright);
	}
	if(eyelet>.01){
		vec3 edge_color=vec3(.012,.015,.018)+.021*vec3(.73,.87,.96)*grain(floor(FRAGCOORD.xy));
		float rim=aperture-1.;
		vec3 brass=vec3(.31,.214,.133)*(.537+.449*sin(atan(q.y,q.x)-.076));
		vec3 rim_light=brass*(.71*exp(-abs(rim-.048)*86.)+.49*exp(-abs(rim-.083)*112.));
		c=mix(c,textureLod(frame,uv,2.6).rgb,.32*smoothstep(.64,.996,aperture));
		c*=1.13-.52*smoothstep(.617,1.,aperture);
		c+=vec3(.05,.093,.142)*exp(-abs(rim+.073)*69.);
		c=mix(c,edge_color+rim_light,smoothstep(.954,1.,aperture));
		c=mix(c,edge_color,shutter);
	}
	if(blink>.002){
		// Lids let the warmth through. The chalk swallow stays brighter
		// than the rest of the after-image, even with the film effect off.
		float arc=abs(q.y-.026)+q.x*q.x*.42;
		float seam=smoothstep((1.-blink)*.671-.133,(1.-blink)*.671+.079,arc);
		float mix_lid=max(.2*blink,seam*blink);
		float grey=luma(c);
		vec3 ink=vec3(.047,.018,.047)+vec3(.35,.11,.029)*(1.-smoothstep(.002,.261,edge));
		ink+=vec3(.081,.073,.121)*(1.-grey);
		ink+=vec3(.835,.886,.61)*smoothstep(.61,.896,grey)*.268;
		ink*=1.-smoothstep(.102,.356,edge)*.89;
		ink+=(grain(floor(FRAGCOORD.xy)+floor(TIME*9.))-.5)*.04;
		vec3 iris=mix(ink,c,clamp(.37+.37*c.r-.87*arc,.0,.865));
		c=mix(c,iris,mix_lid);
	}
	// Menus inherit the light in front of the player. Warm highlights and
	// restrained shadows keep the bus, a desk or a winter yard identifiable.
	if(quiet>.001){
		float rest=clamp(quiet-1.,0.,1.);
		float strength=min(1.,quiet);
		vec3 halo=textureLod(frame,SCREEN_UV,mix(1.77,3.04,rest)).rgb;
		float shade=1.-smoothstep(.04,.69,SCREEN_UV.x);
		float curtain=mix(.051+.398*shade,.328+.201*shade,rest);
		vec3 scene=mix(c,halo,curtain);
		float value=luma(scene);
		vec3 dust=vec3(.096,.075,.071);
		vec3 wax=vec3(1.02,.866,.697);
		vec3 paper=mix(dust,wax,smoothstep(.018,.932,value));
		vec3 gauze=mix(scene*vec3(1.03,.945,.93),paper,.102+.30*rest);
		gauze*=1.-.32*shade-.097*rest;
		gauze+=(grain(floor(FRAGCOORD.xy)+floor(TIME*8.))-.5)*.024*memory;
		c=mix(c,gauze,strength);
	}
	COLOR=vec4(mix(c,vec3(.066,.056,.058),darken),1.);
}
