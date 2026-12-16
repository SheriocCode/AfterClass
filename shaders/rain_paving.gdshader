shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float seconds = 0.;
uniform float nightmare = 0.;
uniform vec2 feet = vec2(-100.);
varying vec2 paving;
float hash(vec2 p){
	vec3 q=fract(vec3(p.xyx)*vec3(.11369,.13787,.10837));
	q+=dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
	vec2 i=floor(p), r=fract(p);
	r=r*r*(3.-2.*r);
	return mix(mix(hash(i),hash(i+vec2(1,0)),r.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),r.x),r.y);
}
float pool(vec2 point,vec2 source){
	vec2 v=point-source;
	return (1.-smoothstep(.0,1.6,abs(v.x)))*(1.-smoothstep(.0,5.63,abs(v.y-.53)));
}
float ring(vec2 q){
	vec2 tile=floor(q);
	float seed=hash(tile);
	float t=fract(seconds*(.627+.46*seed)+seed*4.);
	float size=length(fract(q)-.22-.56*vec2(seed,hash(tile+12.)));
	float front=abs(size-t*.264);
	return (1.-smoothstep(.003,.017,front))*(1.-t);
}
void vertex(){paving=VERTEX.xz;}
void fragment(){
	vec2 p=paving;
	float fleck=noise(p*95.);
	float bed=noise(p*vec2(1.84,2.76))+.24*noise(p*8.)+.056*fleck;
	float puddle=smoothstep(.469,.618,bed);
	float splash=ring(p*1.723)+ring((p+5.267)*1.247);
	float flood=noise(vec2(p.x*5.17,p.y*57.+seconds*.47));
	vec2 slab=abs(fract((p+fleck*.0031)/vec2(2.48,2.27))-.5);
	float cut=smoothstep(.493,.498,max(slab.x,slab.y));
	vec2 t=p+vec2((flood-.5)*.348+splash*.13,.0);
	float warm=pool(t,vec2(-2.6,-4.2))+pool(vec2(abs(t.x),t.y),vec2(2.6,-16.42))+pool(vec2(abs(t.x),t.y),vec2(2.6,-25.35));
	float shed=pool(t,vec2(2.7,-11.55));
	float window=pool(t,vec2(-1.,-11.75));
	vec3 wash=mix(vec3(.378,.406,.408),vec3(.279,.333,.35),puddle);
	wash+=.034*fleck+.04*bed-cut*.087;
	float mirror=.28+.72*puddle*(.42+.58*flood);
	vec3 shine=.081*vec3(.58,.834,1.)*puddle*(.57+.43*flood)+splash*.094;
	shine+=warm*mirror*mix(vec3(.415,.267,.135),vec3(.151,.176,.154),nightmare);
	shine+=(shed*vec3(.199,.216,.155)+window*vec3(.064,.081,.093))*mirror;
	vec2 shadow=(p-feet)*vec2(1.,.743);
	float occlusion=1.-.86*exp(-dot(shadow,shadow)*14.);
	wash*=occlusion;
	shine*=occlusion;
	ALBEDO=OUTPUT_IS_SRGB?wash:pow(wash,vec3(2.2));
	EMISSION=OUTPUT_IS_SRGB?shine:shine*.30;
}
