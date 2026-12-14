shader_type spatial;
render_mode specular_disabled;
uniform vec4 dye : source_color;
uniform bool wool;
varying vec3 local;
void vertex(){ local=VERTEX; }
float hash(vec3 p){
	vec3 q=fract(p*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	float lint=hash(floor(local*640.0))-.5;
	float grain=hash(floor(local*176.0))-.5;
	float pitch=wool?1060.:2130.;
	float seam=(local.y+.14*local.x+.23*local.z)*pitch;
	float rib=cos(seam)*(1.-smoothstep(.78,3.0,fwidth(seam)));
	float wear=wool?.048:.035;
	ALBEDO=mix(dye.rgb,vec3(.63,.57,.51),.016+wear*.16)*(1.+.078*lint+.042*grain+wear*rib);
	ROUGHNESS=.96;
}
