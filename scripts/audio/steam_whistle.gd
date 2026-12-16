extends RefCounted
# Short sounds from the flour yard. The kettle lid and the hanging
# basket have different resonances. Both finish on their own.
const RATE=22050
const SPANS={"warm_air":1.84,"basket_tap":.503,"rope_turn":.324,"tile_land":.414,"chalk_step":.302,"steam_lid":.831}

static func bake(snd):
	if snd.bank.has("warm_air"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=172533
	for id in SPANS:
		var span=SPANS[id]
		var data=PackedByteArray()
		data.resize(2*int(RATE*span))
		var low=.0
		var stale=.0
		var near=.0
		var tick=.0
		var spin=.0
		for i in int(RATE*span):
			var t=i/float(RATE)
			var s=t/span
			var a=t*TAU
			var raw=rng.randf_range(-1.,1.)
			low=lerpf(low,raw,.037)
			near=lerpf(near,raw,.46)
			stale=lerpf(stale,near,.223)
			var air=near-stale
			var sample=.0
			match id:
				"warm_air":
					spin+=TAU*(923.+39.*sin(a*3.)-87.*s)/RATE
					sample=(.347*low+.569*air+.054*sin(spin))*pow(sin(s*PI),.561)
				"basket_tap":
					tick=fmod(t,.221)
					sample=(.719*low+.315*sin(tick*TAU*627.)+.151*sin(tick*TAU*1741.))*exp(-34.*tick)*(.86-.614*s)
					sample+=.131*sin(2683.*a)*exp(-12.*t)
				"rope_turn":
					spin+=TAU*(479.+268.*sin(PI*s)+347.*low)/RATE
					sample=(.148*sin(spin)+.092*sin(spin*2.039)+.59*low)*sin(PI*s)*(.741+.256*sin(45.*a))
				"tile_land":
					tick=t if t<.094 else (t-.094 if t<.138 else t-.138)
					sample=(.224*sin(tick*TAU*1367.)+.438*sin(tick*TAU*863.)+.187*raw)*exp(-69.*tick-7.*t)
					sample+=.248*near*exp(-absf(t-.251)*25.)
				"chalk_step":
					sample=(low+.474*sin(a*(156.-73.*s)))*exp(-24.*t)
					sample+=.448*air*exp(-26.*absf(t-.091))
				"steam_lid":
					sample=(.247*sin(371.*a)+.21*sin(643.*a)+.251*near)*exp(-18.*t)
					sample+=.432*air*sin(s*PI)
			data.encode_s16(i*2,int(32761.*clampf(sample,-1.,1.)*minf(1.,t*710.)*minf(1.,(span-t)*268.)))
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=RATE
		wav.data=data
		snd.bank[id]=wav
