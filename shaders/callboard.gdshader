shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D letters : source_color, filter_linear;
uniform bool hall=false;
uniform sampler2D dust : repeat_enable, filter_linear_mipmap;
varying vec3 point;
varying vec3 tone;
varying float silence;
varying flat int paper;
void vertex(){
	paper=int(UV.x*10.0)==4?1:0;
	point=VERTEX;
	if(VERTEX.y < -.25){VERTEX.y=-.448-INSTANCE_CUSTOM.r*1.0;}
	silence=INSTANCE_CUSTOM.g;
	if(hall && silence>0.){
		float angle=silence*1.568;
		float y=VERTEX.y;
		float z=VERTEX.z;
		VERTEX.y=cos(angle)*y-sin(angle)*z-.425*silence+.042*INSTANCE_CUSTOM.b;
		float folded=smoothstep(.57,1.,silence);
		VERTEX.x*=1.-.47*folded;
		VERTEX.z=(sin(angle)*y+cos(angle)*z)*(1.-.59*folded)+.171*folded;
		if(paper==0){
			VERTEX.y=mix(y,-.442,silence);
			VERTEX.z=z;
		}
	}
	tone=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
}
void fragment(){
	if(!FRONT_FACING) NORMAL=-NORMAL;
	ROUGHNESS=.88;
	SPECULAR=.14;
	if(paper==1){
		vec2 uv=vec2(.5+point.x/.82,.5-point.y/.257);
		if(point.z<0.) uv.x=1.-uv.x;
		float wear=texture(dust,uv*vec2(.9,.28)).r-.5;
		float fiber=texture(dust,uv*vec2(12.,4.)).r-.5;
		float frame=min(uv.x,1.-uv.x)*3.19;
		frame=min(frame,min(uv.y,1.-uv.y));
		float rule=1.-smoothstep(.001,.007,abs(frame-.046));
		float mask=texture(letters,uv).a;
		vec3 paper_tone=(hall ? vec3(.81,.768,.68) : vec3(.624,.59,.52))*(.974+.146*wear+.087*fiber);
		vec3 red=(hall ? vec3(.536,.144,.083) : vec3(.384,.089,.06))*(.97+.17*wear);
		float fade=1.-smoothstep(.34,.77,silence);
		ALBEDO=mix(paper_tone,red,mask*fade+rule*.43);
		ALBEDO*=mix(1.,.55,silence);
	}else{
		ALBEDO=vec3(.15,.127,.124);
	}
}
