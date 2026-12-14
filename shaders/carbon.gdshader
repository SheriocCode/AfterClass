shader_type spatial;
// A long carbon receipt, folded through its centre. Both sides come from the
// same print. The turned leaf passes between the reader and the lower sheet.
render_mode unshaded,cull_disabled,depth_draw_never,depth_test_disabled,fog_disabled;
uniform sampler2D original : source_color,filter_linear,repeat_disable;
uniform sampler2D fibre : repeat_enable,filter_linear_mipmap;
uniform float part=0.;
uniform float lifted=0.;
varying float bend;
void vertex(){
	bend=sin(3.14159265*lifted);
	float width=VERTEX.x/.352;
	float t=part<.5?UV.y:1.-UV.y;
	VERTEX.z-=.004*(1.-width*width)*t;
	if(part>.5){
		VERTEX.z+=bend*(.024*t*(1.-t)+.017*t*width);
		VERTEX.y+=.004*t*width+.002*sin(9.*width)*bend*t;
	}
}
void fragment(){
	bool folded=part>.5&&!FRONT_FACING;
	vec2 p=UV;
	float sec=part<.5?1.:(folded?2.:0.);
	if(folded)p.y=1.-p.y;
	float dust=texture(fibre,p*vec2(2.6,.81)).r-.5;
	float fleck=texture(fibre,p*vec2(19.,5.)).r-.5;
	float side=min(p.x,1.-p.x);
	float saw=abs(fract(p.y*23.)-.5);
	if(side<.0024*saw+.0024+.0014*fleck)discard;
	if(length(vec2((side-.015)*3.43,mod(p.y+.02,.127)-.0635))<.0138)discard;
	float edge=part<.5?p.y:1.-UV.y;
	float shade=.94+.072*dust+.104*fleck-.092*pow(abs(p.x-.56)*1.55,2.);
	shade-=.242*exp(-27.*edge);
	if(part<.5)shade-=.224*exp(-3.6*lifted)*smoothstep(.0,.26,1.-edge);
	else shade-=.173*bend;
	shade-=.078*(1.-smoothstep(.0,.007,side));
	vec3 c=texture(original,vec2(p.x,(sec+clamp(p.y,.002,.998))/3.)).rgb;
	ALBEDO=pow(c,vec3(1.28))*shade*vec3(.931,.92,.904);
	ALPHA=1.;
}
