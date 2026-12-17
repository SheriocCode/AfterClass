shader_type spatial;
render_mode cull_disabled, unshaded, blend_add, depth_draw_never, shadows_disabled;
// A weak incandescent filament through the rippled wall of a preserve jar.
// All offsets are metres in the horizontal ceiling plane.
uniform vec2 focus;
uniform vec2 drift;
uniform vec2 tapped;
uniform float clock;
uniform float front;
uniform float pulse;
uniform float strength;
uniform float dimmer;
varying vec2 p;

void vertex() {
	p=VERTEX.xy;
}

float wave(vec2 x,float t) {
	return sin(dot(x,vec2(13.15,2.71))+t)
		+.61*sin(dot(x,vec2(9.27,-14.862))-t*.399)
		+.517*sin(dot(x,vec2(-5.931,22.324))+t*.713)
		+.256*sin(29.*length(x+vec2(.196,.052))+t*.52);
}
float hair(float d,float line) {
	return 1.-smoothstep(line*.46,line,abs(d));
}
void fragment() {
	float t=clock*1.634;
	vec2 ray=p-focus;
	float depth=length(ray*vec2(.94,1.123));
	float after=length(p-tapped);
	float crest=(after-front);
	float light=exp(-48.*crest*crest)*pulse;
	vec2 ripple=normalize(p-tapped+vec2(.00001))*light*.068*cos(crest*26.);
	vec2 v=ray+ripple+.182*drift*sin(depth*16.+t);
	float w=wave(v,t);
	float b=wave(v.yx+.128,.71*t+1.);
	float r=length(v*vec2(.951,1.074));
	float frame=r+.029*w+.016*b;
	float band=hair(frame-.612,.021)+.66*hair(frame-.532,.014)+.262*hair(frame-.636,.047);
	float spot=1.-smoothstep(.107,.766,frame);
	float field=1.-smoothstep(.445,.957,frame);
	float crescents=.046/(.077+abs(w-.249*b));
	float lines=(crescents+.116/(.36+abs(b+.34*w))+.165*hair(w-b,.198))*field;
	vec3 blue=vec3(.155,.374,.392);
	vec3 salt=vec3(.586,.69,.56);
	vec3 flame=vec3(.942,.763,.482);
	float nose=exp(-dot(v+drift*.22,v+drift*.22)*19.);
	float caustic=(.35*lines+.29*band)*(1.-.51*dimmer);
	float stroke=light*(hair(crest,.026)+.56*hair(crest+.081,.02));
	vec3 wet=(.313*field+.182*spot)*blue+(.208*spot+.137*nose)*flame;
	wet+=caustic*salt+stroke*(1.-.49*dimmer)*.361*blue;
	wet*=1.-.036*sin((p.x+.295*p.y)*131.);
	ALBEDO=OUTPUT_IS_SRGB ? wet : pow(max(wet,vec3(.001)),vec3(2.2));
	ALPHA=clamp(strength,0.,.93);
}
