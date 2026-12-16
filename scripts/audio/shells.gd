extends RefCounted
# Seeds hitting enamel, a sleeve rubbing the dead flower and a flue clanging.
const RATE=22050
static func load_sounds(snd):
	if snd.bank.has("seed_hit"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=231
	for id in ["seed_hit","seed_dry","ash_pipe","bus_away"]:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=RATE
		var raw=PackedByteArray()
		var length=RATE*3 if id=="bus_away" else (18624 if id=="ash_pipe" else 4096)
		raw.resize(length*2)
		var rumble=.0
		var breeze=.0
		for j in length:
			var t=float(j)/RATE
			var n=rng.randf_range(-1.,1.)
			rumble+=.046*(n-rumble)
			breeze+=.237*(n-breeze)
			var v=.0
			match id:
				"seed_hit":v=.314*exp(-t*121.)*n+exp(-t*33.)*(.423*sin(TAU*1423.*t)+.213*sin(TAU*1987.*t)+.32*sin(TAU*2843.*t))
				"seed_dry":v=(.78*breeze+.26*n+.124*sin(t*5345.))*exp(-t*27.)*(.813+.285*sin(t*317.))
				"ash_pipe":v=exp(-t*5.95)*(.41*sin(t*1451.)+.23*sin(t*3388.)+.22*sin(t*1699.3))+.217*n*exp(-t*33.)
				"bus_away":
					var a=TAU*(21.8*t+3.86*t*t)
					v=smoothstep(.0,.411,t)*(.207*sin(a*3.)+.163*sin(a*5.)+.571*rumble+.178*breeze)*(1.+.274*cos(a))
			raw.encode_s16(j*2,clampi(roundi(v*24712.*smoothstep(.0,.0018,t)*smoothstep(.0,441.,length-j)),-32760,32760))
		wav.data=raw
		snd.bank[id]=wav
