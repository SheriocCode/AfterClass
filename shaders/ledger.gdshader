shader_type spatial;
// Ledger overlay and the narrow folded strip share the exact same atlas.
// Bend it around a travelling cylindrical fold, preserving the paper length.
render_mode cull_disabled, specular_disabled, diffuse_lambert;
uniform sampler2D printed : source_color, filter_linear;
uniform float sheet=0.;
uniform float pulled=0.;
uniform bool ledger=false;
uniform bool tab=false;
uniform float shade=1.;
varying float gold;
void vertex(){
	gold=1.;
	if(tab){
		float r=.0275;
		float run=clamp((pulled-.197)/.667,0.,1.);
		float arc=max(0.,(run-UV.y)*.2001);
		float a=min(2.68,arc/r);
		float tail=max(0.,arc-r*a);
		float fall=max(0.,pulled-.864);
		VERTEX.y+=r*sin(a)+tail*cos(a)-arc-fall*fall*1.06;
		VERTEX.z+=r*(1.-cos(a))+tail*sin(a)+fall*.13;
		VERTEX.x-=arc*.31+fall*.197;
		gold=1.-.23*sin(a);
	}
}
void fragment(){
	if(!FRONT_FACING)NORMAL=-NORMAL;
	vec2 uv=UV;
	float rip=0.;
	float pulp=0.;
	if(tab){
		uv=vec2(.2444+.4003*uv.x,.197+.667*uv.y);
		if(uv.y>pulled+.003)discard;
	}else if(ledger){
		float snap=floor(uv.y*297.);
		float fibre=(fract(sin(snap*19.31)*374.75)-.5)*.009;
		float width=max(.2444+fibre-uv.x,uv.x-.6447+fibre);
		float t=smoothstep(-.008,.008,pulled-uv.y);
		if(pulled>.0 && width<0. && uv.y>.197 && uv.y<.864){
			rip=t;
			pulp=smoothstep(-.018,-.001,width)*rip;
		}
	}
	vec3 colour=texture(printed,vec2((sheet+clamp(uv.x,.001,.999))/3.,clamp(uv.y,.001,.999))).rgb;
	vec3 buff=OUTPUT_IS_SRGB?vec3(.69,.596,.455):vec3(.437,.298,.178);
	colour=mix(colour,buff*(1.-.23*pulp),rip);
	colour*=gold;
	ALBEDO=colour*shade;
	ROUGHNESS=.968;
	SPECULAR=.0;
	EMISSION=colour*.22*shade;
}
