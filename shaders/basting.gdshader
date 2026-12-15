shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float seam[37];
uniform float last = -1.;
uniform bool tailoring=true;
uniform float feed=.0;
varying vec2 textile;
void vertex(){
	textile=VERTEX.xz;
	if(tailoring){
		// The felt descends from the needle plate. At each wooden lip
		// excess cloth hangs over the rim rather than floating in space.
		float d=abs(VERTEX.z+feed);
		VERTEX.y-=.018*smoothstep(.115,.258,d);
		float hang=max(.0,d-.303);
		float a=min(hang/.025,1.5707963);
		VERTEX.z-=sign(VERTEX.z+feed)*(hang-.025*sin(a));
		VERTEX.y-=.025*(1.-cos(a))+max(.0,hang-.03927);
	}
	float f=VERTEX.x/.109;
	VERTEX.y+=.0011*sin(f*21.+VERTEX.z*21.)*abs(f);
	if(!tailoring){VERTEX.y+=.009*cos(f*10.)+.013*sin(f*6.2)*cos(VERTEX.z*5.);}
}
float noise(vec2 p){return fract(sin(dot(floor(p),vec2(52.3,11.438)))*2412.23);}
float mark(float d,float width){
	return 1.-smoothstep(width,width+max(.00036,fwidth(d)*.55),abs(d));
}
void fragment(){
	if(!FRONT_FACING){NORMAL=-NORMAL;}
	vec2 p=textile;
	float t=p.y/.308+.5;
	float x=p.x/.084;
	vec3 ink=vec3(.294,.421,.396);
	vec2 grid=abs(fract(p/.023+.5)-.5);
	float check=step(.29,grid.x)+step(.29,grid.y);
	vec3 dye=mix(ink,vec3(.689,.718,.587),.27*check);
	dye+=vec3(noise(p*720.)*.068);
	dye*=1.-.264*(mark(grid.x,.026)+mark(grid.y,.028));
	if(abs(p.x)>.1||abs(p.y)>.174){dye=mix(dye,vec3(.18,.291,.294),.65);}
	float pin=mark(abs(p.x)-.099,.00054)+mark(abs(p.y)-.174,.00054);
	dye+=pin*vec3(.326,.298,.237);
	float i=t*36.;
	if(tailoring&&t>=0.&&t<=1.){
		float s=clamp((i-4.)/28.,0.,1.);
		float a=.61*sin(3.14159265*s)*(.91+.14*cos(12.566371*s))+.09;
		float guide=mark(abs(p.x)-.084*a,.00115);
		vec3 chalk=p.x>.0?vec3(.957,.886,.66):vec3(.608,.865,.938);
		dye=mix(dye,chalk,guide*(.67+.25*noise(p*783.)));
	}
	if(i>=.0&&i<=last+.094){
		int n=int(clamp(floor(i),0.,35.));
		float tip=.084*mix(seam[n],seam[n+1],clamp(i-float(n),0.,1.));
		float d=p.x-tip;
		float dash=step(.08,fract(i*2.));
		dye=mix(dye,vec3(.168,.155,.142),.78*mark(d-.001,.00227));
		dye=mix(dye,vec3(.901,.291,.173)+vec3(.069)*cos(d*825.),mark(d,.00182)*(.624+.376*dash));
	}
	ROUGHNESS=.973;
	SPECULAR=.039;
	ALBEDO=OUTPUT_IS_SRGB?dye:pow(max(vec3(.001),dye),vec3(2.2));
}
