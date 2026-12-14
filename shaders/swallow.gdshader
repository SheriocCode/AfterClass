shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D yard : filter_linear,repeat_disable;
uniform sampler2D grain_map : filter_linear_mipmap,repeat_enable;
uniform float tick=0.;
uniform float shut=0.;
uniform float trace=0.;
uniform vec2 dot_pos;
uniform vec2 mark;
uniform vec2 first;
uniform vec2 second;
uniform vec2 third;
uniform vec3 peeled;
uniform float ready=0.;
uniform float caught=0.;
uniform float daybreak=0.;
uniform float throb=0.;

float grain(vec2 p) { return texture(grain_map,p).r-.5; }
float wedge(vec2 p,vec2 a,vec2 b,float wide,float point){
	vec2 d=b-a;
	float m=clamp(dot(p-a,d)/dot(d,d),0.,1.);
	return length(p-a-m*d)-mix(wide,point,m);
}
// Two brush strokes from the same wrist. The outer tips flex across the
// erased parts of the chalk line, while the body remains steady.
float bird(vec2 p,float beat){
	p.y=-p.y;
	p.x+=.166*p.y;
	vec2 side=vec2(abs(p.x),p.y);
	float span=.35+.32*sin(beat);
	float d=wedge(side,vec2(0.,-.15),vec2(.54,span),.154,.103);
	d=min(d,wedge(side,vec2(.54,span),vec2(1.22,span*.56-.12),.108,.0));
	d=min(d,wedge(side,vec2(0.,-.125),vec2(.185,-.777),.112,.009));
	d=min(d,wedge(side,vec2(0.,-.196),vec2(.02,.185),.134,.049));
	return d;
}
float rip(vec2 p,float k,float disturbance){
	if(k<=.0001)return 4.;
	// A board rubber cuts a set of uneven, overlapping swaths.
	float slope=.17*sin(1.373*p.x);
	vec2 q=vec2(p.x,p.y+.114*p.x+slope*.22);
	float row=floor(q.y*16.);
	float cut=grain(vec2(row*.391,.147));
	vec2 worn=abs(q*vec2(.575,1.571));
	worn.x+=.118*cut+.057*sin(q.y*98.+cut*.572);
	float dr=pow(pow(max(0.,worn.x),3.)+pow(worn.y,3.),1./3.)+.098*disturbance;
	return dr-smoothstep(0.,1.,k)*.488;
}
void fragment(){
	vec2 p=(UV-.5)*vec2(4.924,1.346);
	float grit=grain(vec2(p.x*1.73,p.y*3.42));
	float dust=grain(p*5.746);
	float coarse=grain(p*vec2(.612,1.193));
	float wipe=grain(p*vec2(.077,.64)+vec2(p.y,.27));
	float uneven=.92*coarse+.47*dust+.73*grit;
	vec3 board=vec3(.125,.238,.216)+vec3(.16,.2,.184)*(.21*coarse+.111*grit+.083*wipe+.1*dust);
	board+=vec3(.046,.066,.073)*pow(max(0.,1.-.94*length(p*vec2(.42,.726)+vec2(.624,-.05))),2.);
	// Unfinished border, lines from a wiped list and a little dust on the tray.
	float lines=abs(fract((p.y+.301)*5.)-.5);
	board+=vec3(.141,.186,.105)*(.53-max(.0,coarse))*(1.-smoothstep(.007,.029,lines))*(1.-smoothstep(.16,.46,abs(p.y)));
	board+=vec3(.075,.109,.104)*(1.-smoothstep(.0,.009,abs(abs(p.y)-.611)))*(.6+.5*uneven);
	float tray=smoothstep(.556,.681,p.y);
	board+=vec3(.052,.064,.061)*tray*(1.+dust*2.);
	vec2 delta=p-dot_pos;
	float distance_to_spot=length(mat2(vec2(.88,-.346),vec2(.276,1.251))*delta);
	float dist=distance_to_spot+.004*uneven;
	float circle=1.-smoothstep(.075,.097,dist*(1.-throb*.11));
	float aura=.297*exp(-distance_to_spot*6.08)+.18*exp(-abs(dist-.089)*128.);
	float crescent=smoothstep(.006,.067,length(delta-vec2(.015,-.026)));
	board+=vec3(.98,.794,.41)*((.39+.14*crescent)*circle+aura)*(.95+.12*caught);
	float echo=length(delta-vec2(-.26,-.063));
	board+=vec3(.095,.117,.055)*(1.-smoothstep(.033,.084,echo));
	vec2 rel=p-mark;
	float flutter=bird(rel/.138,tick*3.92+rel.x);
	float bird_mask=(1.-smoothstep(-.043,.057,flutter+.031*uneven))*(1.-daybreak);
	float halo=exp(-length(rel)*4.1)*(1.-daybreak);
	// The exposed slivers look through to a second, independently lit 3D world.
	float a=rip(p-first,peeled.x,uneven);
	float b=rip(p-second,peeled.y,uneven);
	float d=rip(p-third,peeled.z,uneven);
	float tear=min(a,min(b,d));
	tear=min(tear,2.98+length(p)-daybreak*5.87+.113*uneven);
	float open=(1.-smoothstep(-.006,.016,tear))*ready;
	float rim=exp(-abs(tear)*98.)*smoothstep(.012,.1,peeled.x);
	vec3 scene=texture(yard,UV).rgb;
	vec3 col=mix(board,scene*.963,open)+vec3(.464,.399,.249)*rim;
	col+=open*vec3(.67,.54,.338)*(aura*.76+circle*.43);
	vec3 negative=vec3(.042,.044,.137)+(.56+.186*coarse)*(1.-smoothstep(.21,1.763,length(p*vec2(.53,1.27))))*vec3(.369,.078,.034);
	float lum=dot(scene,vec3(.24,.632,.128));
	negative+=vec3(.118,.186,.146)*(1.-lum);
	negative+=.04*dust+.013*grit;
	negative+=vec3(.953,.802,.423)*(.82*bird_mask+halo*.47);
	negative+=vec3(.459,.737,.644)*(.108*circle+.51*aura);
	col+=vec3(.618,.741,.58)*trace*(.711*bird_mask+.22*halo);
	col=mix(col,negative,shut);
	ALBEDO=OUTPUT_IS_SRGB ? col : pow(max(vec3(.001),col),vec3(2.2));
}
