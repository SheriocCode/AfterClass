shader_type canvas_item;
render_mode unshaded, blend_disabled;
// A single stock for all the live pencil maps. Treat the existing fine ink
// masks as coverage, keeping the rendered strokes, handwriting and pointer
// in exactly the same coordinates. It never runs on the photo or a 3D view.
uniform sampler2D proof : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 canvas;
uniform vec2 leaf;
uniform float spine=0.;
uniform float lifted=0.;
uniform float seed=1.;

float grain(vec2 p) {
	vec3 a=fract(vec3(p.xyx)*vec3(.11369,.13787,.11121));
	a+=dot(a,a.yzx+19.19);
	return fract((a.x+a.y)*a.z);
}
float cloud(vec2 p){
	vec2 i=floor(p);
	vec2 r=fract(p);
	r=r*r*(3.-2.*r);
	return mix(mix(grain(i),grain(i+vec2(1,0)),r.x),mix(grain(i+vec2(0,1)),grain(i+1.),r.x),r.y);
}

void fragment(){
	vec2 p=(SCREEN_UV-.5)*canvas;
	vec3 original=textureLod(proof,SCREEN_UV,0.).rgb;
	vec2 xy=p+leaf*.5;
	vec2 uv=xy/leaf;
	vec2 pad=leaf*.5-abs(p);
	pad.x+=(cloud(vec2(.032*p.y,2.))-.5)*2.05+.0027*p.y;
	pad.y+=(cloud(vec2(5.,.024*p.x))-.5)*1.68-.002*p.x;
	float edge=min(pad.x,pad.y);
	vec3 outcolor=original*(1.-.49*smoothstep(-24.,-1.,edge));
	if(edge>-2.){
		vec2 cr=xy+vec2(seed*87.352,seed*103.39);
		float fleck=grain(floor(cr));
		float fib=cloud(cr*vec2(.081,.58))-.5;
		float pulp=cloud(cr*.06)*.47+cloud(cr*.026)*.34+cloud(cr*.0079)*.19;
		float stain=.014*fib+(fleck-.5)*.039+(pulp-.5)*.061;
		float fringe=1.-smoothstep(.4,30.,edge);
		float fold=xy.x-spine+fib*.7-.002*p.y;
		float crease=step(1.,spine)*(.136*exp(-abs(fold)*.074)-.053*exp(-abs(fold-4.)*.47)+.074*exp(-abs(fold+2.)*.49));
		// Window light, falling diagonally across a book at the left of a desk.
		float window=uv.x+uv.y*.316+lifted*.028;
		float lit=smoothstep(.24,.65,window)*(1.-smoothstep(.89,1.31,window));
		float penumbra=.048*exp(-pow(abs(window-.91)*10.,2.))+.084*(1.-smoothstep(.01,.32,window));
		float light=.87+.126*lit-penumbra-.069*dot(uv-.5,uv-.5);
		float dirt=fringe*.064+crease+lifted*.16;
		vec3 paper=vec3(.856,.821,.751)*(light-dirt)+stain;
		paper-=vec3(.001,.017,.038)*fringe;
		float a=max(max(original.g,original.r),original.b);
		float pigment=pow(smoothstep(.079,.963,a),.79);
		float chroma=(original.r-original.b)/max(.21,a);
		float red=smoothstep(.145,.345,chroma);
		float blue=smoothstep(.011,.24,-chroma);
		vec3 lead=mix(vec3(.136,.132,.136),vec3(.126,.177,.241),blue);
		lead=mix(lead,vec3(.555,.157,.089),red)*(.864+.146*lit);
		lead+=.61*stain;
		pigment=clamp(pigment*1.02+(fleck-.5)*.123*pigment*(1.-pigment),.0,1.);
		vec3 result=mix(paper,lead,pigment);
		outcolor=mix(outcolor,result,smoothstep(-1.6,-.1,edge));
	}
	COLOR=vec4(outcolor,1.);
}
