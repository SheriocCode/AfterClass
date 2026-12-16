shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform float breath = 0.0;
void fragment() {
	vec2 p = UV * vec2(2.67,1.0);
	float dust = texture(noise_tex,p * .61).r;
	float film = texture(noise_tex,p*.044).g;
	float edge = smoothstep(.28,.5,abs(UV.y-.5));
	float rim = .5+.5*sin((p.x*.98+p.y)*22.+3.);
	vec2 v = p-vec2(2.275,.471);
	float fog = 1.-smoothstep(.27,.536,length(v)+.076*dust);
	float circle = 1.-smoothstep(.162,.182,length(v)+.013*film);
	float wipe = fog*(1.-circle*smoothstep(.45,.91,breath));
	float streak = .07*rim*rim*rim*step(.32,UV.y);
	ALBEDO = mix(vec3(.12,.19,.181),vec3(.641,.671,.553),.46*edge+.421*film+breath*wipe);
	ALPHA = clamp(.105+.148*dust+.122*film+edge*.125+streak+.348*breath*wipe,.02,.841);
}
