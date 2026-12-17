extends RefCounted
const Notes=preload("res://scripts/audio/banister.gd")
# The hollow tray, the return of the press, waxed paper, a sugared crust
# pulling apart and the frayed cord. Do not replace the music player.
static func bank(snd):
	if snd.bank.has("fluted"):return
	var dice=RandomNumberGenerator.new()
	dice.seed=20010930
	for id in ["fluted","rack","pump_back","greasepaper","red_loop"]:
		var data=PackedByteArray()
		var n=int(.678*Notes.RATE)
		data.resize(2*n)
		var band=.0
		var low=.0
		for j in n:
			var t=j/float(Notes.RATE)
			var u=t*TAU
			var noise=dice.randf_range(-1.,1.)
			band+=.328*(noise-band)
			low+=.083*(band-low)
			var s=.0
			match id:
				"rack":
					s=(.443*band+.277*sin(u*(867.-390.*t)))*exp(-13.*t)
					var q=t-.14
					if q>.0:s+=(.279*sin(1113.*u)+.371*sin(u*435.)+.162*sin(u*1627.))*exp(-14.*q)
				"pump_back":
					s=(.483*(noise-low)+.359*band)*smoothstep(.0,.044,t)*exp(-7.43*t)
					s+=.42*sin(u*105.)*exp(-35.*absf(t-.327))
				"greasepaper":
					s=(.814*band+.234*noise)*(.6+.21*sin(u*34.)+.23*cos(t*1701.))*exp(-7.94*t)
					s+=.286*(noise-low)*exp(-39.*absf(t-.14))
				"red_loop":
					s=(.528*sin(u*(321.+61.*t))+.321*band+.211*sin(u*685.))*exp(-15.*t)
				"fluted":
					for peak in [.012,.036,.079,.142,.179,.326]:
						s+=(.412*noise+.539*low+.253*sin(1821.*u))*exp(-92.*absf(peak-t))
					s+=.22*band*exp(-7.98*t)
			s*=smoothstep(.0,.0023,t)*(1.-smoothstep(.568,.674,t))
			data.encode_s16(j*2,clampi(roundi(s*28174.),-32761,32761))
		snd.bank[id]=Notes.wave(data)
