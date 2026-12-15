shader_type spatial;
render_mode specular_disabled;
uniform sampler2D chalk:source_color,filter_linear;
uniform sampler2D carbon:source_color,filter_linear;
uniform sampler2D wash:filter_linear;
uniform float left_count=0.;
uniform float settled=0.;
float paper(vec2 v){
	return fract(sin(dot(v,vec2(33.714,77.637)))*9525.943);
}
void fragment(){
	vec2 here=UV;
	float n=paper(floor(here*vec2(1491.,573.)));
	float chalky=paper(floor(here*vec2(593.,288.)));
	float shadow=texture(wash,here).r;
	float ink=smoothstep(.02,.98,shadow+.104*(n-.5));
	float pressure=clamp(.34*settled+.91*ink,0.,1.);
	vec4 a=texture(chalk,here);
	vec4 b=texture(carbon,here);
	float c=1.-smoothstep(.18,.836,abs(here.x-.5)+abs(here.y-.5)*.438);
	vec3 wood=mix(vec3(.019,.056,.047),vec3(.037,.113,.092),.62*c+chalky*.218);
	wood+=.008*n+.0019*sin(here.y*473.+.91*sin(here.x*94.));
	float line=1.-smoothstep(.127,.834,abs(.5-ink)*2.);
	wood=mix(wood,vec3(.026,.061,.059),pressure)+.018*line;
	float p=smoothstep(.5,.92,ink);
	if(here.y<.169 || here.y>.886) p=left_count;
	float v=mix(a.a,b.a,p);
	vec3 stained=mix(a.rgb,b.rgb,p);
	float powder=clamp(n*.254+chalky*.202+.638,.0,1.);
	vec3 coat=mix(wood,stained*v,clamp(v*1.486,0.,1.)*powder);
	ALBEDO=coat;
	ROUGHNESS=.96;
	EMISSION=coat*(.18+.43*v);
}
