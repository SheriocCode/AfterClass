shader_type spatial;
// The casing is dulled by a pocket. Keep the screen legible at both the
// amber bus stop and the much darker window in the empty school.
render_mode unshaded,cull_disabled;
varying flat int finish;
varying vec3 tint;
varying vec3 local_pos;
uniform float by_window=0.;
uniform bool stamp=false;
void vertex(){
	finish=int(UV.x*10.);
	tint=pow(max(COLOR.rgb,vec3(.0001)),vec3(1./2.2));
	local_pos=VERTEX*1000.;
}
void fragment(){
	vec3 n=normalize(NORMAL);
	vec3 p=local_pos;
	vec3 high=mix(vec3(.985,.907,.821),vec3(.837,.818,.799),by_window);
	float key=max(0.,dot(n,normalize(vec3(-.58,.72,.63))));
	float fill=max(0.,dot(n,normalize(vec3(.64,.25,.23))));
	float rim=clamp(1.-dot(n,VIEW),0.,1.);
	float dust=fract(37.1943*fract(dot(floor(p.xy*5.),vec2(.06361,.003491))));
	vec3 ink=tint*(.305+.64*key+.18*fill)*high;
	ink+=vec3(.077,.061,.036)*rim*rim+.024*(dust-.5);
	if(stamp){
		// The same hand in a lit classroom. The thumb is against the wood
		// and the rubber is under the pad of the index finger.
		ink*=.69+.21*smoothstep(1.,26.,p.y);
		ink*=1.-.19*(1.-smoothstep(2.,12.,abs(p.z)))*(1.-smoothstep(-6.,7.,p.y));
		ink+=.025*(dust-.5);
	}else if(finish==5){
		// A single strip of backlight under a grey-green LCD.
		float edge=length(vec2(p.x,(p.y-24.)*1.1))/23.;
		ink=tint*(.884-.163*pow(edge,3.))+.013*(dust-.5);
		ink+=vec3(.059,.065,.028)*(1.-smoothstep(4.,7.,p.y-6.));
	}else{
		if(finish==3)ink+=.18*pow(key,4.);
		if(finish==6)ink-=.031*(1.+cos(p.y*6.));
		// The thumb casts onto the softkeys, not the screen.
		float under=length((p.xy-vec2(-23.,-8.))*vec2(1.,.79));
		ink*=1.-.62*(1.-smoothstep(8.,16.,under))*(1.-smoothstep(12.,14.,p.z));
		ink*=mix(.72,1.,smoothstep(-52.,25.,p.y));
	}
	ALBEDO=OUTPUT_IS_SRGB ? ink : pow(max(ink,vec3(.0)),vec3(2.2));
}
