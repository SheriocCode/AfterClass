shader_type spatial;
render_mode cull_disabled, unshaded, fog_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float late : hint_range(0,1);
uniform vec3 light_axis;
varying vec3 view_ray;

void vertex(){
	view_ray=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD;
}

float field(vec2 p){
	return .5*texture(grain,p).r+.29*texture(grain,p*2.814).r+.15*texture(grain,p*5.991).r+.06*texture(grain,p*13.36).r;
}

void fragment(){
	vec3 v=normalize(view_ray);
	float h=max(0.,v.y);
	float facing=max(dot(v,light_axis),0.);
	float sunset=sin(late*3.1416);
	vec3 lower=mix(vec3(.918,.814,.654),vec3(.315,.379,.448),late);
	lower+=vec3(.11,.009,-.065)*sunset;
	vec3 upper=mix(vec3(.309,.572,.634),vec3(.097,.172,.292),late);
	vec3 paint=mix(lower,upper,smoothstep(.004,.87,pow(h,.7)));
	vec2 loc=v.xz/(h+.06)*vec2(.014,.026)+vec2(-.000141,.000085)*TIME;
	float cumulus=field(loc+field(loc*.73)*.054);
	float body=smoothstep(.483,.658,cumulus)*smoothstep(.028,.237,h);
	vec3 cloud=mix(vec3(.97,.903,.741),vec3(.453,.44,.425),late);
	float edge=smoothstep(.514,.609,field(loc-.0015));
	paint=mix(paint,cloud+vec3(.068,.06,.041)*(1.-edge),body*.9);
	paint+=vec3(.093,.028,.005)*pow(facing,9.0)*(1.-late);
	paint+=vec3(.266,.135,.06)*pow(facing,187.0)*(1.-late);
	paint=mix(paint,vec3(1.,.924,.729),smoothstep(.99882,.99939,facing)*(1.-late)*(1.-.43*body));
	ALBEDO=OUTPUT_IS_SRGB ? paint : pow(max(vec3(.001),paint),vec3(2.2));
}
