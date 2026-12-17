shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float progress=0.;
uniform float stir=0.;
varying vec2 uv;
float hash(vec2 st){
	vec3 p=fract(vec3(st.xyx)*vec3(.1051,.143,.0973));
	p+=dot(p,p.yzx+19.19);
	return fract((p.x+p.z)*p.y);
}
float n(vec2 v){
	vec2 q=floor(v);
	vec2 f=fract(v);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(q),hash(q+vec2(1.,0.)),f.x),mix(hash(q+vec2(0.,1.)),hash(q+vec2(1.)),f.x),f.y);
}
void vertex(){uv=VERTEX.xz;}
void fragment(){
	float d=length(uv);
	float turn=stir*(.22-smoothstep(.05,.64,d)*.163)*(1.-progress*.9);
	vec2 p=vec2(uv.x*cos(turn)-uv.y*sin(turn),uv.x*sin(turn)+uv.y*cos(turn));
	vec2 q=p*7.+vec2(2.,-.04*progress);
	float small=n(q*12.);
	float clouds=n(q)+.447*n(q*2.5)+.183*n(q*6.)+.109*small;
	float open=smoothstep(.696,.94,clouds+.141*smoothstep(.11,.256,d)-.53*(1.-smoothstep(.013,.22,d))+.04*sin(d*68.-stir*4.));
	vec3 whey=mix(vec3(.527,.319,.076),vec3(.859,.622,.268),clouds*.793);
	vec3 bloom=mix(vec3(.762,.655,.454),vec3(.997,.886,.676),smoothstep(.48,1.37,clouds+.162*small));
	vec3 curds=mix(whey,bloom,open);
	ALBEDO=mix(vec3(.919,.813,.557)+.04*small,curds,progress);
	EMISSION=ALBEDO*.044;
	ROUGHNESS=.955;
}
