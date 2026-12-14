shader_type spatial;
render_mode cull_disabled;
uniform sampler2D view : filter_linear, repeat_disable;
uniform sampler2D grain : filter_linear, repeat_enable;
varying vec2 uvw;
void vertex(){
	uvw=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 p=uvw;
	float speckle=texture(grain,p*1.317).r-.5;
	float fleck=texture(grain,p*5.09).r-.5;
	float cloud=texture(grain,p*.115).r-.5;
	float stain=texture(grain,vec2(p.x*4.71,p.y*.627)).r-.5;
	vec2 shift=vec2(speckle*.008+stain*.009,.047*fleck+.069*speckle+.021*stain);
	vec2 center=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
	vec3 c=texture(view,center+shift).rgb*.33+texture(view,center-shift*.71).rgb*.33+texture(view,center+shift*.34).rgb*.34;
	float line=1.-smoothstep(.008,.017,min(abs(fract(uvw.x/.8)-.5),abs(fract(uvw.y/.799)-.5)));
	float ao=.84+.14*smoothstep(.0,.55,2.-abs(p.x-580.));
	ALBEDO=COLOR.rgb*ao*(1.+.29*fleck-.21*line+.27*speckle+.33*cloud+.081*stain);
	EMISSION=c*(.131+cloud*.061+.022*speckle+.029*stain);
	ROUGHNESS=.66+.08*cloud;
	SPECULAR=.358;
}
