shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled, depth_draw_never;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 light_axis;
uniform float evening=0.;
uniform float lamplight=0.;
uniform float sunrise=0.;
uniform float turning=0.;
float pinhole(vec2 p){
    vec2 key=fract(p)-.5;
    float id=fract(sin(dot(mod(floor(p),vec2(692.0)),vec2(41.7,281.98)))*3295.771);
    vec2 aim=key+.49*vec2(sin(id*115.16),cos(id*753.28));
    float strength=smoothstep(.968,1.,id);
    return exp(-dot(aim,aim)*231.)*strength*(.87+.12*sin(TIME*3.32+id*86.83));
}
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
    if(lamplight>.0001){
        vec2 turn=mat2(vec2(cos(turning),-sin(turning)),vec2(sin(turning),cos(turning))) * v.xz;
        vec2 pin=turn/(max(h,.0)+.819);
        float stars=(pinhole(pin*118.)+.481*pinhole(pin*163.647+21.0))*smoothstep(.04,.25,h);
        vec3 moon_dir=normalize(vec3(-.539,.516+.135*sin(turning*4.548),-.883));
        float m=max(dot(vec3(turn.x,v.y,turn.y),moon_dir),0.);
        float disc=smoothstep(.99951,.99962,m);
        vec3 shadow=mix(vec3(.032,.064,.143),vec3(.231,.306,.433),exp(-h*4.37));
        shadow=mix(shadow,vec3(.282,.339,.43),cloud*.33);
        shadow+=vec3(.698,.691,.624)*stars*(1.-.815*cloud);
        shadow+=vec3(.114,.124,.103)*(pow(m,23.)+pow(m,319.));
        shadow=mix(shadow,vec3(1.,.894,.682),disc*(1.-.573*cloud));
        float early=max(dot(v,normalize(vec3(-1.,.094,-.19))),.0);
        vec3 pale=mix(vec3(.295,.442,.621),vec3(.888,.624,.475),exp(-h*3.63));
        pale+=vec3(.124,.156,.132)*cloud+vec3(.28,.239,.139)*pow(early,18.);
        pale=mix(pale,vec3(1.,.894,.679),smoothstep(.99905,.99947,early));
        sky=mix(sky,mix(shadow,pale,sunrise),lamplight);
    }
    ALBEDO=OUTPUT_IS_SRGB?sky:pow(sky,vec3(2.2));
}
