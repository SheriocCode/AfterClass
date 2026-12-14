shader_type spatial;
// Tungsten scattered by a damp weave on a piece of physical, folded cloth.
// There is no screen-space picture. The scene can be walked around and viewed obliquely.
render_mode unshaded, cull_disabled;
uniform sampler2D film : repeat_disable, filter_linear;
uniform sampler2D dust : repeat_enable, filter_linear_mipmap;
uniform float bulb=0.9;
uniform float tick=0.0;
uniform float storm=0.0;
varying vec2 at;
varying float crease;
void vertex(){
	float v=clamp(0.5-VERTEX.y/1.415,0.,1.);
	VERTEX.z+=v*v*(.029*sin(VERTEX.x*4.+tick*.848)+.009*cos(tick*2.1+VERTEX.x*6.));
	at=vec2(VERTEX.x/2.317, -VERTEX.y/1.415)+0.5;
	// The sheet is never exactly perpendicular to the lamp.
	at+=(at-vec2(.429,.78))*VERTEX.z*.552;
	crease=clamp(dot(NORMAL,normalize(vec3(.33,-.521,1.))),.17,1.);
}
void fragment(){
	vec2 uv=at;
	float wide=texture(dust,uv*vec2(4.,2.75)).r;
	float fine=texture(dust,uv*vec2(98.,66.)).r;
	float fold=(texture(dust,uv*vec2(19.,.9)).r-.5)*.064;
	float f=length((at-vec2(.437,.571))*vec2(1.51,1.07));
	vec2 border=abs(uv-.5);
	float edge=1.-smoothstep(.412,.497,max(border.x,border.y));
	vec3 matt=texture(film,uv+(wide-.5)*.0034).rgb;
	vec3 cloth=vec3(.385,.342,.253)*bulb+vec3(.048,.067,.089);
	vec3 col=mix(cloth,matt,smoothstep(.0,.037,edge));
	col*=mix(.82,1.03,crease);
	col*=1.-.266*f+.067*(fine-.5)+.085*(wide-.45)+fold;
	col+=vec3(.031,.012,.0)*bulb*(1.-f);
	col+=vec3(.069,.085,.122)*(1.-bulb);
	col+=vec3(.19,.03,.005)*storm;
	ALBEDO=clamp(col,vec3(.029,.038,.049),vec3(.91,.846,.71));
}
