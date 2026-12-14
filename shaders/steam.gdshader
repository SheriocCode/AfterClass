shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear;
uniform vec4 soot : source_color = vec4(1.,.92,.79,.32);
uniform float draft = 0.36;
varying float id;
void vertex(){
	id=fract(MODEL_MATRIX[3].x*.83+MODEL_MATRIX[3].z*3.43);
	// Vertical wisps face the eye but stay rooted in the soup.
	vec3 right=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
	vec3 up=vec3(0.,1.,0.);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(right,0.),vec4(up,0.),vec4(cross(right,up),0.),MODEL_MATRIX[3]);
}
void fragment(){
	float t=TIME*draft*(1.+.37*id);
	vec2 p=vec2(UV.x-.5,1.-UV.y);
	vec2 uv=vec2(p.x*.86,p.y*.42-t*.134)+id*37.57;
	float a=texture(grain,uv*.75).r-.5;
	float b=texture(grain,uv*1.47+vec2(.0,-t*.061)).r-.5;
	p.x+=.34*a+.11*b+.063*p.y*cos(13.*p.y-t*3.+id*61.);
	float fade=smoothstep(.0,.086,p.y)*(1.-smoothstep(.21,1.,p.y));
	float ring=1.-smoothstep(.012,.14+p.y*.32,abs(p.x));
	ALBEDO=soot.rgb;
	ALPHA=soot.a*ring*fade*(.582+clamp(1.43*a+.96*b,-.42,.96));
}
