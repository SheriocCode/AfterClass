extends RefCounted
# A path through stalks, water over small stones and an impatient goose.
# All clips are generated once, in the project's mono sound bank.
const RATE=22050
const SIZES={"gander":.887,"stubble":3.68,"brook":3.27,"fieldfire":2.95,"turnsoil":.499,"lit":.475,"rind":.314}

static func load_field(snd):
	if snd.bank.has("gander"):return
	for k in ["coals","snip"]:
		if not snd.bank.has(k):snd.bank[k]=snd.synth(k)
	var rng=RandomNumberGenerator.new()
	rng.seed=19941009
	for name in SIZES:snd.bank[name]=clip(name,SIZES[name],rng)

static func clip(name,span,rng):
	var count=int(RATE*span)
	var data=PackedByteArray()
	data.resize(2*count)
	var low=.0
	var middle=.0
	var grain=.0
	var pop=.0
	var ripple=.0
	var wave=.0
	var peak=.0
	for j in count:
		var t=j/float(RATE)
		var n=rng.randf_range(-1.,1.)
		low+=.055*(n-low)
		middle+=.314*(n-middle)
		grain=grain*.963+.037*absf(middle-low)
		var v=.0
		match name:
			"gander":
				var a=fposmod(t,.456)
				var neck=smoothstep(.0,.054,a)*(1.-smoothstep(.164,.36,a))
				wave+=TAU*(271.+64.*sin(10.*a)+13.*sin(t*43.)+n*7.-34.*t)/RATE
				v=neck*(.226*sin(wave)+.25*sin(2.*wave+.243*sin(wave))+.168*sin(3.*wave)+.092*sin(4.*wave)+.26*middle)
			"stubble":
				var gust=.468+.217*sin(t*3.415)+.252*sin(t*5.122)
				v=gust*(.841*low+.394*(n-middle)*grain+.37*(middle-low))
			"brook":
				if rng.randf()<.0057:
					pop=rng.randf_range(.048,.181)
					peak=rng.randf_range(530.,2108.)
					ripple=.0
				pop*=.989
				ripple+=TAU*peak/RATE
				peak*=1.0022 if pop>.003 else .996
				v=.669*low+.163*(middle-low)+pop*sin(ripple)
			"fieldfire":
				if rng.randf()<.00121:pop=rng.randf_range(.23,.82)
				pop*=.974
				v=low*.671+.182*middle+pop*(n-.687*middle)
			"turnsoil":
				var w=1.-smoothstep(.061,.447,t)
				v=w*(low*1.714+middle*.467+grain*.725*n)*(.586+.412*absf(sin(t*27.9)))
			"rind":
				if rng.randf()<.009:pop=rng.randf_range(.07,.35)
				pop*=.851
				var w=sin(PI*t/span)
				v=w*(.291*low+(.109+pop)*(n-.692*middle)+.343*(middle-low))*(.62+.38*sin(t*128.))
			"lit":
				v=(.524*sin(TAU*t*719.)+.318*sin(TAU*t*1702.))*exp(-12.84*t)
		data.encode_s16(j*2,int(32760.*clampf(v,-1.,1.)*minf(1.,t*249.)*minf(1.,(span-t)*157.)))
	var result=AudioStreamWAV.new()
	result.format=AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate=RATE
	result.data=data
	if name in ["stubble","brook","fieldfire"]:
		result.loop_mode=AudioStreamWAV.LOOP_FORWARD
		result.loop_end=count
	return result

static func outside(g,root,key,point):
	var p=AudioStreamPlayer3D.new()
	p.stream=g.snd.bank[key]
	p.volume_db=-15.8 if key!="stubble" else -13.6
	p.unit_size=2.21
	p.max_distance=22.
	p.position=point
	root.add_child(p)
	return p
