shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
varying vec3 hue;
void vertex(){
    float curl=.021*sin(TIME*14.1+VERTEX.z*26.+MODEL_MATRIX[3].x*23.);
    VERTEX.x+=curl*(1.-smoothstep(-.123,.0,VERTEX.z));
    hue=COLOR.rgb;
}
void fragment(){
    if(!FRONT_FACING){NORMAL=-NORMAL;}
    vec3 tint=hue.r>.271 && hue.g<.273 ? vec3(.964,.535,.172) : (hue.g>.224 ? vec3(.923,.943,.742) : vec3(.141,.251,.244));
    if(hue.g<.049 && hue.r<.046)tint=vec3(.06,.071,.069);
    vec3 paint=OUTPUT_IS_SRGB?tint:pow(tint,vec3(2.2));
    ALBEDO=paint;
    EMISSION=paint*(.31+.57*pow(1.-clamp(dot(VIEW,NORMAL),0.,1.),2.));
    ROUGHNESS=.62;
}
