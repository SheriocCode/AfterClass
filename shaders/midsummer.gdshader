shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled, depth_draw_never;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 light_axis;
uniform float evening=0.;
varying vec3 ray;
void vertex(){
    ray=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD;
}
float folds(vec2 p){
    return texture(grain,p).r*.555+texture(grain,p*2.34).r*.27+texture(grain,p*5.742).r*.122+texture(grain,p*13.392).r*.053;
}
void fragment(){
    vec3 v=normalize(ray);
    float h=max(v.y,0.);
    float toward=max(dot(v,light_axis),0.);
    vec3 top=mix(vec3(.113,.436,.646),vec3(.209,.331,.509),evening);
    vec3 sky=mix(mix(vec3(.865,.855,.72),vec3(.918,.668,.422),evening),top,smoothstep(.016,.916,pow(h,.63)));
    vec2 p=v.xz/(h+.091)*vec2(.013,.024)+TIME*vec2(-.00019,.00014);
    float vapour=folds(p+folds(p*.452)*.062);
    float side=folds(p+.00039);
    float cloud=smoothstep(.486,.649,vapour)*smoothstep(.034,.247,h);
    vec3 mass=mix(vec3(.95,.903,.802),vec3(.986,.733,.461),evening);
    mass=mix(mass,vec3(.448,.531,.633),smoothstep(.531,.848,side)*.669);
    sky=mix(sky,mass,cloud);
    sky+=vec3(.136,.084,.041)*pow(toward,14.);
    sky+=vec3(.14,.047,.024)*pow(toward,121.);
    sky=mix(sky,vec3(1.,.922,.711),smoothstep(.99935,.99956,toward)*(1.-.64*cloud));
    ALBEDO=OUTPUT_IS_SRGB?sky:pow(sky,vec3(2.2));
}
