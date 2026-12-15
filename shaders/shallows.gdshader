shader_type spatial;
// A thin moving film. Below it are opaque gravel, the school of fish and the hoop.
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec2 splash = vec2(0.0);
uniform float ring = 3.;
uniform float dusk = 0.;
varying vec3 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float n(vec2 p){return texture(grain,p).r;}
void fragment(){
    vec3 v=normalize(CAMERA_POSITION_WORLD-world);
    vec2 p=world.xz;
    vec2 q=p*vec2(.032,.179)+vec2(-.051,.012)*TIME;
    float w=n(q);
    float f=n(p*.021+vec2(-.0051,.0012)*TIME);
    float b=n(q*.47+vec2(.015,-.026)*TIME);
    float shine=smoothstep(.769,.87,w+.079*cos(p.y*42.+f*18.+TIME*1.73));
    float r=length(p-splash);
    float side=abs(fract((r-ring*.596)*6.)-.5)*2.;
    float circles=smoothstep(.77,.998,side)*(1.-smoothstep(.043,.263,abs(r-ring*.644)))*(1.-smoothstep(.19,1.43,ring));
    float sun=smoothstep(.42,.92,f)*smoothstep(.68,.89,b)*.91;
    vec3 glint=mix(vec3(.84,.92,.87),vec3(.86,.67,.42),dusk);
    vec3 water=mix(vec3(.216,.397,.36),vec3(.61,.709,.648),smoothstep(.19,.87,.51*f+.36*w+.13*b));
    float edge=pow(1.-max(v.y,0.),2.);
    water=mix(water,mix(vec3(.53,.68,.73),vec3(.657,.513,.391),dusk),edge*.87);
    water=mix(water,glint,clamp(.69*shine+sun+circles,0.,1.));
    ALBEDO=OUTPUT_IS_SRGB?water:pow(water,vec3(2.2));
    ALPHA=clamp(.31+.36*edge+.26*shine+.37*circles+.18*sun,.25,.81);
}
