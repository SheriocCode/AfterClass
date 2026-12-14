shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D room : filter_linear, repeat_disable;
uniform sampler2D figure : filter_linear, repeat_disable;
uniform sampler2D grain : filter_linear, repeat_enable;
uniform float seconds = 0.;
uniform float frame_time = 0.;
uniform float dry = 0.;
float density(vec3 c) {
	float value=dot(c,vec3(.262,.616,.122));
	return smoothstep(.02,.78,value);
}
void fragment(){
	vec2 pos=UV;
	vec2 film=pos*vec2(1.48,1.);
	float dust=texture(grain,film*1.36).r-.5;
	float fine=texture(grain,film*6.7).r-.5;
	float v=texture(grain,film*.156+vec2(.27,.135)).r-.5;
	float t=seconds+dust*.18+v*.57;
	float s=sin(UV.y*43.+frame_time*4.)*.109;
	vec2 jitter=vec2(s*.019+dust*.002,fine*.003)*(1.-dry);
	vec2 q=(pos-.5)*vec2(1.074,1.126)+.5+jitter;
	float first=density(texture(room,q).rgb);
	float second=density(texture(figure,q).rgb);
	float light=mix(first,second,smoothstep(3.43,5.,t));
	light=mix(1.,light,smoothstep(.13,2.39,t));
	light*=1.-.064*max(0.,seconds-5.);
	float inside=step(max(abs(q.x-.5),abs(q.y-.5)),.5);
	light=mix(.983,light,inside);
	float shade=light+.09*fine+.053*dust-.31*dot(pos-.5,pos-.5);
	vec3 silver=mix(vec3(.065,.09,.10),vec3(.985,.977,.85),clamp(shade,0.,1.));
	vec3 wet=silver*vec3(.98,.61,.452)+vec3(.085,.07,.07)+vec3(.224,.103,.048)*pow(max(.0,sin((UV.y-UV.x*.56)*28.+s*2.2+frame_time)),18.);
	ALBEDO=mix(wet,silver,dry);
}
