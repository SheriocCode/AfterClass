extends RefCounted
# The short sounds attach to the effect bank. No starts, seeks or stops
# on the score decks, even when the player keeps trying the bell.
static func prepare(s):
	if s.bank.has("lo_tick"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=860711
	for id in ["lo_tick","hi_tick","pin","mess_bell","late_bell"]:
		var wave=AudioStreamWAV.new()
		var rate=24000
		wave.mix_rate=rate
		wave.format=AudioStreamWAV.FORMAT_16_BITS
		var size=1.941 if id.ends_with("_bell") else .219
		var count=roundi(size*rate)
		var bytes=PackedByteArray()
		bytes.resize(count*2)
		var dust=.0
		for i in count:
			var t=i/float(rate)
			dust=dust*.417+rng.randf_range(-.57,.57)
			var v=dust*exp(-t*152.)*.621
			match id:
				"lo_tick","hi_tick":
					var f=478. if id=="lo_tick" else 678.
					v+=.695*exp(-t*76.)*sin(TAU*f*t)
					v+=.434*exp(-t*143.)*sin(TAU*2.592*f*t)
					if t>.016:v+=.436*dust*exp((.016-t)*148.)
				"pin":
					var again=fmod(t,.023)
					v+=exp(-again*134.)*exp(-t*19.)*(.42*dust+.54*sin(817.*TAU*again))
				_:
					for j in 2:
						var age=t-j*(.173 if id=="mess_bell" else .429)
						if age<.0:break
						var phase=TAU*age*(728.+.63*j)
						var cone=.384*sin(phase)+.271*sin(phase*1.003)+.202*sin(phase*2.617)*exp(-age*2.46)
						v+=exp(-age*3.23)*(cone+.101*sin(phase*3.424)*exp(-age*4.))*(1.-.233*j)
			v=clampf(v,-.99,.99)*minf(1.,(count-i-1)/322.)
			bytes.encode_s16(2*i,roundi(v*25350.))
		wave.data=bytes
		s.bank[id]=wave
