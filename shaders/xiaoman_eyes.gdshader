shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform float aperture = 0.0;
uniform vec2 gaze = vec2(0.0);
void fragment(){
	vec2 p=(UV-.5)*vec2(2.,1.10345);
	float arc=max(0.,1.-p.x*p.x);
	float top=-.344*aperture*pow(arc,.811);
	float bottom=.223*aperture*arc;
	if(aperture<.07 || abs(p.x)>.983 || p.y<top-.018*arc || p.y>bottom) discard;
	vec2 q=p-vec2(gaze.x,-.041+gaze.y);
	float r=length(q);
	float lid=smoothstep(top-.018,top+.047,p.y)*(1.-smoothstep(bottom-.01,bottom+.071,p.y));
	// The eye is a shallow patch. Fade into the scanned eyelid before its
	// silhouette, with a soft upper shadow and a warm tear duct at each end.
	float side=1.-smoothstep(.56,.945,abs(p.x));
	vec3 sclera=mix(vec3(.227,.164,.142),vec3(.405,.354,.333),side)*(.82+.18*arc);
	vec3 iris=mix(vec3(.044,.036,.034),vec3(.165,.114,.083),smoothstep(.12,.273,r));
	iris+=vec3(.037,.022,.012)*sin(atan(q.y,q.x)*23.)*smoothstep(.18,.26,r);
	iris*=.68+.32*smoothstep(-.136,.157,q.y);
	iris*=1.-.47*smoothstep(.306,.353,r);
	vec3 color=mix(iris,sclera,smoothstep(.341,.425,r));
	color*=.49+.51*smoothstep(top,top+.21,p.y);
	ALBEDO=mix(vec3(.115,.081,.068),color,lid);
	float catchlight=(1.-smoothstep(.029,.092,length(q-vec2(-.119,-.057))));
	catchlight+=.28*(1.-smoothstep(.01,.032,length(q-vec2(.125,.068))));
	EMISSION=(color*.099+vec3(.351,.342,.338)*catchlight+vec3(.012,.011,.009))*lid;
	ROUGHNESS=.85;
}
