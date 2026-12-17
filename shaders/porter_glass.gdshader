shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

float speck(vec2 p){
	p = fract(p*vec2(.1031,.0973));
	p += dot(p,p.yx+17.37);
	return fract(p.x*p.y*17.73);
}

float patch(vec2 p){
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(speck(i),speck(i+vec2(1.,0.)),f.x),
			mix(speck(i+vec2(0.,1.)),speck(i+vec2(1.)),f.x),f.y);
}

void fragment(){
	vec2 coord=vec2(UV.x*8.,UV.y);
	vec2 pane=vec2(fract(coord.x),coord.y);
	float haze=.6*patch(coord*vec2(14.,26.))+.4*patch(coord*vec2(67.,127.));
	float grit=speck(floor(coord*vec2(178.,299.)));
	float edge=min(pane.x,1.-pane.x);
	float frost=smoothstep(.756,1.12,1.-edge*2.77+haze*.219);
	float sill=smoothstep(.91,1.14,pane.y+haze*.273);
	float wet=smoothstep(.68,1.083,pane.y+.192*patch(coord*vec2(51.,1.7)));
	float ice=max(frost*.71,max(sill,.224*wet));
	ALBEDO=mix(vec3(.185,.25,.32),vec3(.57,.641,.68),ice*(.82+haze*.184));
	ALPHA=clamp(.057+(grit-.43)*.06+.31*ice*(.6+haze),.03,.499);
}
