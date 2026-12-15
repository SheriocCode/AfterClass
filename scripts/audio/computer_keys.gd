extends RefCounted
# Loose spring, hollow key cap, a short PC-speaker motif, the master relay.
static func prepare(snd):
	if snd.bank.has("cap_key"):return
	var sizes={"cap_key":.146,"first_window":.423,"shared_bell":.768,"relay":.831}
	for name in sizes:
		var wave=AudioStreamWAV.new()
		var rate=22050
		wave.mix_rate=rate
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		var n=int(rate*sizes[name])
		var data=PackedByteArray()
		data.resize(2*n)
		var rng=RandomNumberGenerator.new()
		rng.seed=1741
		var noise=.0
		for i in n:
			var t=i/float(rate)
			var dust=rng.randf_range(-1.,1.)
			noise=.66*noise+.34*dust
			var v=.0
			match name:
				"cap_key":
					v=exp(-t*81.)*(sin(154.*t*TAU)*.52+sin(401.*TAU*t)*.29+dust*.41)
					if t>.049:v+=exp(-117.*(t-.049))*(sin(720.*TAU*t)*.467+dust*.324)
				"relay":
					var stamp=fmod(t,.093)
					v=(.6*noise+.35*sin(62.*t*TAU))*(.51*exp(-t*6.)+exp(-stamp*53.)*exp(-t*3.))
					v+=.12*sin((927.-14.*t)*TAU*t)*exp(-t*12.)
				_:
					var length=.13 if name=="first_window" else .151
					var note=mini(3,int(t/length))
					if name=="first_window":note=mini(note,1)
					var phase=TAU*[329.62,493.89,554.36,659.25][note]*t
					var age=t-note*length
					v=(.47*sin(phase)+.141*sin(3.*phase)+.03*sin(5.*phase))*exp(-11.4*age)*minf(1.,age*127.)
			var out=clampf(v*minf(1.,(n-1-i)/164.),-.97,.97)
			data.encode_s16(i*2,roundi(out*25647.))
		wave.data=data
		snd.bank[name]=wave
