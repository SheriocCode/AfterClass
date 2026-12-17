shader_type spatial;
// A courtyard after thunder, not a mirror. The paving is in local coordinates.
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float sun;
uniform float age;
uniform vec2 walker = vec2(-99.);
uniform vec2 other = vec2(-99.);
varying vec3 p;
varying vec3 paint;

float hash(vec2 point) {
	vec3 q=fract(point.xyx*vec3(.11369,.13787,.10837));
	q+=dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 point) {
	vec2 cell=floor(point), t=fract(point);
	t=t*t*(3.-2.*t);
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),t.x),
		mix(hash(cell+vec2(0,1)),hash(cell+vec2(1,1)),t.x),t.y);
}
float ring(vec2 point) {
	vec2 cell=floor(point);
	float seed=hash(cell);
	float t=fract(age*(.121+.235*seed)+seed*2.4);
	vec2 from=fract(point)-vec2(.336+seed*.25,.323+hash(cell+26.)*.277);
	float d=length(from)-t*.286;
	return (1.-smoothstep(.002,.014,abs(d)))*(1.-t)*(1.-smoothstep(.23,.67,seed));
}
void vertex() {
	p=VERTEX;
	paint=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
}
void fragment() {
	vec2 x=p.xz;
	float grit=noise(128.*x);
	float wash=noise(x*vec2(1.247,2.446))+.246*noise(x*8.)+.095*grit;
	float damp=smoothstep(.499,.732,wash);
	float pool=smoothstep(.674,.857,wash)*(1.-smoothstep(.0,.006,p.y));
	float splash=ring(x)+ring((x+4.087)*1.287);
	float curtain=(1.-smoothstep(.0,.938,abs(x.x-.123+.07*sin(x.y*6.)))) * (1.-smoothstep(-3.3,.273,x.y));
	float near_edge=min(abs(x.y+3.93),min(abs(abs(x.x)-4.792),max(abs(x.y-4.664),1.12-abs(x.x))));
	float ao=.757+.243*smoothstep(.0,.553,near_edge);
	ao*=.69+.31*smoothstep(.17,1.427,length((x-vec2(1.674,-.781))*vec2(.86,1.29)));
	ao*=.741+.259*smoothstep(.039,.41,min(length(x-other),length(x-walker)));
	float leaf=noise(x*vec2(4.378,4.754)+vec2(.096*sin(age*1.316),0.));
	float gaps=smoothstep(.1,.65,x.x)*(1.-smoothstep(1.922,3.01,x.y));
	float sky=1.-gaps*smoothstep(.221,.575,leaf);
	float broad=smoothstep(.44,.69,noise(x*2.235));
	vec3 dim=paint*(.874+.17*grit+.064*broad-.317*damp);
	vec3 blue=mix(vec3(.108,.153,.211),vec3(.17,.205,.198),sun);
	vec3 golden=vec3(.28,.167,.081)*curtain*(1.-sun*.83);
	ALBEDO=ao*(dim*(.912+.088*sky)+blue*.153*damp);
	EMISSION=ao*(blue*(.097+.39*sky)+golden+vec3(.199)*splash*(1.-sun*.69))*pool;
	ROUGHNESS=.935;
}
