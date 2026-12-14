shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform float aperture = 0.0;
uniform vec2 gaze = vec2(0.0);
void fragment(){
	vec2 p=(UV-.5)*vec2(2.,1.10345);
	float arc=max(0.,1.-p.x*p.x);
	float top=-.31*aperture*pow(arc,.72);
	float bottom=.135*aperture*arc;
	if(aperture<.04 || abs(p.x)>.986 || p.y<top-.046*arc || p.y>bottom) discard;
	vec2 q=p-vec2(gaze.x,-.055+gaze.y);
	float r=length(q);
	float lid=smoothstep(top-.022,top+.053,p.y)*(1.-smoothstep(bottom-.018,bottom+.015,p.y));
	vec3 sclera=vec3(.43,.342,.275)*(.68+.32*arc);
	vec3 iris=mix(vec3(.012,.006,.005),vec3(.096,.044,.017),smoothstep(.135,.34,r));
	iris*=.5+.5*smoothstep(-.12,.18,q.y);
	iris*=1.-.74*smoothstep(.29,.372,r);
	vec3 color=mix(iris,sclera,smoothstep(.355,.382,r));
	color*=.64+.36*smoothstep(top,top+.17,p.y);
	ALBEDO=mix(vec3(.014,.009,.007),color,lid);
	EMISSION=(color*.24+vec3(.62,.56,.48)*(1.-smoothstep(.026,.068,length(q-vec2(-.103,-.03)))))*lid;
	ROUGHNESS=.85;
}
