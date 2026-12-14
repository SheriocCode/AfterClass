shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform sampler2D sky_noise : repeat_enable, filter_linear_mipmap;
uniform float tick;
float mottled(vec2 p) {return texture(sky_noise,p).r-.5;}
void fragment(){
	vec2 uv=(UV-vec2(.5,.825))*vec2(6.2,1.);
	float alt=.826-UV.y;
	float broken=mottled(uv*vec2(2.7,13.39)+tick*.0008);
	float small=mottled(uv*vec2(12.33,36.74)-tick*.0018);
	float wisps=broken+.63*mottled(uv*vec2(1.965,34.496))+.32*small;
	vec3 horizon=vec3(.962,.752,.548);
	vec3 sky=mix(horizon,vec3(.318,.589,.643),smoothstep(.074,.566,alt));
	vec2 centre=(UV-vec2(.482,.648))*vec2(3.316,1.);
	float haze=exp(-length(centre)*5.14);
	sky+=vec3(.218,.169,.067)*haze;
	sky=mix(sky,vec3(.989,.884,.675),smoothstep(.148,.391,wisps)*.556);
	sky+=.031*small;
	float ring=1.-smoothstep(.035,.036,length(centre));
	sky=mix(sky,vec3(.99,.905,.678),ring);
	ALBEDO=OUTPUT_IS_SRGB ? sky : pow(sky,vec3(2.2));
}
