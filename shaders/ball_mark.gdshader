shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
void fragment(){
	ALBEDO=vec3(.038,.051,.05);
	ALPHA=(1.-smoothstep(.24,.50,length(UV-.5)))*.64;
}
