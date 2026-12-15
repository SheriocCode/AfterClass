shader_type spatial;
render_mode unshaded;
uniform float seconds;
uniform float relay;
void fragment(){
	vec2 p=2.*UV-1.;
	vec2 edge=max(abs(p)-vec2(.883,.864),vec2(0.));
	if(dot(edge,edge)>.014) discard;
	float t=floor(seconds*12.);
	vec2 coord=floor(UV*vec2(156.,117.));
	float snow=fract(sin(dot(coord,vec2(127.1,357.9))+t*1.213)*21356.81);
	float band=abs(fract(.5*UV.y-.082*seconds)-.364);
	float scan=.6+.4*sin(coord.y*2.737);
	vec3 picture=mix(vec3(.315,.056,.031),vec3(.058,.181,.157),relay);
	picture+=vec3(.047,.031,.019)*cos((abs(p.x)+UV.y)*5.78+.345*seconds);
	picture+=vec3(.69,.81,.725)*(snow*(.096+.156*relay)*scan+.064*(1.-smoothstep(.0,.071,band)));
	ALBEDO=picture*(1.-.236*dot(p,p));
}
