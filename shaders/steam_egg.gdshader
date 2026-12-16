shader_type spatial;
render_mode unshaded, cull_back;
// The blue china is mesh. Shadows of the broken bubbles darken
// as the steamed egg rises up to the second line of the rim.
uniform float mixed = 0.;
uniform float cooked = 0.;
uniform float foam = .5;
uniform float scooped = 0.;
uniform float travel = 0.;
uniform float stir = 0.;
uniform vec2 spoon_xy = vec2(0.);
float grain(vec2 a){
	vec3 p=fract(a.xyx*vec3(.1541,.2137,.1913));
	p+=dot(p,p.yzx+31.571);
	return fract((p.x+p.y)*p.z);
}
vec2 holes(vec2 p,float amount){
	vec2 slot=floor(p);
	vec2 o=fract(p)-.5;
	float s=grain(slot);
	o+=(vec2(s,grain(slot+18.4))-.5)*.465;
	float r=.092+.139*grain(slot+.45);
	float d=length(o)/r;
	float show=smoothstep(.0,.18,amount-.901*grain(slot+.133));
	return vec2(1.-smoothstep(.47,1.03,d),smoothstep(.56,1.13,d)*(1.-smoothstep(1.14,1.54,d)))*show;
}
void fragment(){
	vec2 p=UV*2.-1.;
	float edge=length(p);
	if(edge>1.){discard;}
	float a=stir*(1.07-.52*edge)+.044*sin(travel);
	vec2 q=vec2(dot(p,vec2(cos(a),sin(a))),dot(p,vec2(-sin(a),cos(a))));
	float yellow=1.-smoothstep(.41,.53,length(q-vec2(.123,.177))+.068*sin(q.y*12.));
	float white=.052*sin(q.x*11.+2.62*cos(7.3*q.y))+.037*sin(23.*edge-4.3*a);
	vec3 yolk=mix(vec3(.69,.617,.413)+white,vec3(.859,.507,.133)-white,yellow);
	yolk=mix(yolk,vec3(.868,.652,.271)+white*.452,mixed);
	float light=.057*sin(2.12*p.x+.97*p.y)-.078*edge;
	vec3 egg=vec3(.889,.741,.439)+light+.014*sin(q.x*17.+sin(q.y*25.));
	vec2 spot=holes(p*10.,.079+.702*foam+edge*.261);
	spot+=.731*holes(18.41*p,.167+.514*foam);
	egg-=vec3(.193,.211,.182)*spot.x;
	egg+=vec3(.083,.068,.042)*spot.y;
	egg-=.109*smoothstep(.912,.997,edge);
	float cut=length((p-spoon_xy)*vec2(1.31,1.))+.011*sin(69.*p.x);
	egg=mix(egg,vec3(.526,.406,.218)+.15*spot.x,scooped*(1.-smoothstep(.28,.342,cut)));
	vec3 colour=mix(yolk,egg,cooked);
	colour+=.106*smoothstep(.96,.992,edge);
	ALBEDO=OUTPUT_IS_SRGB ? colour : pow(max(colour,vec3(.0)),vec3(2.2));
}
