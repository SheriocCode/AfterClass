shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D dust : repeat_enable, filter_linear_mipmap;
uniform sampler2D sky : filter_linear, repeat_disable;
varying vec2 floor_uv;
void vertex(){
	floor_uv=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 surface=floor_uv;
	float base=texture(dust,surface*1.03).r-.5;
	float a=texture(dust,surface*vec2(.535,7.735)+vec2(TIME*.14,.16)).r-.5;
	float b=texture(dust,surface*vec2(3.3,.895)-vec2(TIME*.06,.095)).r-.5;
	vec2 grid=surface*2.32;
	vec2 v=fract(grid)-.5;
	float r=length(v);
	float drop=fract(TIME*.735+fract(sin(dot(floor(grid),vec2(11.071,7.39)))*831.46));
	float wave=sin((r-.446*drop)*104.)*exp(-44.*abs(r-.419*drop))*(1.-drop);
	vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+vec2(a*.021,b*.017)+v*wave*.162;
	vec3 reflection=texture(sky,uv).rgb;
	ALBEDO=mix(vec3(.125,.162,.163),reflection,clamp(.653+b*.22+base*.14,.28,.8))+vec3(.14,.17,.19)*wave;
}
