shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// Darker along the ridges of each press. Each edge browns at its own
// rate and remembers which end faced the hot side before the tin turned.
uniform vec2 crust = vec2(.12,.14);
uniform float in_oven = 1.;
varying vec3 local;
varying vec3 stamp;
void vertex() {
	local=VERTEX;
	stamp=OUTPUT_IS_SRGB ? pow(max(vec3(.0001),COLOR.rgb),vec3(1./2.2)) : COLOR.rgb;
}
void fragment(){
	float bump=smoothstep(.056,.096,length(local.xz));
	vec2 q=floor(local.xz*356.);
	float dots=fract(sin(dot(q,vec2(11.14,41.617)))*619.347);
	float mark=clamp((stamp.r-stamp.g)*2.6,0.,1.);
	float warm=mix(crust.x,crust.y,smoothstep(-.084,.084,local.z));
	float heat=clamp(warm*(.91+bump*.241)-.043+dots*.048,.0,1.);
	vec3 bread=mix(vec3(.90,.76,.522),vec3(.812,.474,.177),smoothstep(.015,.52,heat));
	bread=mix(bread,vec3(.318,.145,.058),smoothstep(.442,.955,heat));
	bread=mix(bread,vec3(.18,.058,.024),smoothstep(.869,.997,heat));
	bread*=1.-mark*.272-dots*.058;
	ALBEDO=OUTPUT_IS_SRGB ? bread : pow(bread,vec3(2.2));
	ROUGHNESS=.89;
	EMISSION=ALBEDO*in_oven*vec3(.157,.083,.037);
}
