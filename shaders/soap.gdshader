shader_type spatial;
render_mode unshaded,cull_back,depth_prepass_alpha;

// Thin film in afternoon shade. The town and the moving road stay
// visible through the middle, with a warm stripe below and a cool rim.
varying vec3 soap_local;
void vertex(){
	soap_local=VERTEX;
}
void fragment(){
	vec3 n=normalize(NORMAL);
	float edge=clamp(1.0-abs(dot(n,normalize(VIEW))),0.0,1.0);
	float x=soap_local.x*0.77+soap_local.z*0.4;
	float band=sin(10.9*soap_local.y+3.74*x+3.5*sin(x*1.47+TIME*.62));
	float film=sin(7.91*soap_local.y-3.15*x+TIME*.92);
	float rim=smoothstep(.37,.94,edge);
	vec3 hue=mix(vec3(.39,.68,.75),vec3(.85,.55,.44),.5+.5*band);
	hue=mix(hue,vec3(.72,.8,.46),.48+.45*film);
	float sun=smoothstep(.89,.962,dot(n,normalize(vec3(-.43,.62,.55))));
	float dash=smoothstep(.81,.83,dot(n,normalize(vec3(.29,-.83,.48))))*(1.-smoothstep(.042,.083,abs(n.y+.84)));
	float shine=clamp(sun+.51*dash,0.,1.);
	ALBEDO=mix(hue,vec3(.98,.94,.81),shine*.84);
	ALPHA=clamp(.049+.34*edge+.367*rim+.083*film*edge+.52*shine,.0,.89);
}
