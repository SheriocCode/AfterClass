extends RefCounted
# A distant bronze bell, the two different loads knocking against
# each other, a seed rattling on metal and a short echo in the culvert.
const RATE=22050
const SPANS={"valleybell":2.736,"rattle":.493,"wicker":.457,"stone_skip":.761,"star_seed":.73,"cicadas":5.321}

static func build(snd):
	if snd.bank.has("valleybell"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=19940721
	for k in SPANS:
		var count=roundi(RATE*SPANS[k])
		var data=PackedByteArray()
		data.resize(2*count)
		var wood=.0
		var low=.0
		var chirr=.0
		for i in count:
			var t=i/float(RATE)
			var s=rng.randf_range(-1.,1.)
			wood+=.211*(s-wood)
			low+=.051*(wood-low)
			var v=.0
			match k:
				"valleybell":
					v=.241*sin(t*TAU*228.4)*exp(-1.46*t)+.167*sin(t*TAU*230.31)*exp(-1.94*t)
					v+=.184*sin(t*TAU*538.16)*exp(-1.353*t)+.146*sin(t*TAU*791.9)*exp(-2.474*t)
					v+=.092*sin(t*TAU*1424.1)*exp(-4.61*t)+.097*wood*exp(-24.*t)
				"wicker":
					var slide=smoothstep(.0,.053,t)*(1.-smoothstep(.17,.41,t))
					v=slide*(.289*wood+.076*s+.121*sin(1173.*t+cos(113.*t)))*(.643+.357*sin(t*77.3))
					v+=.533*wood*exp(-42.*t)
				"rattle","stone_skip":
					var jar=k=="rattle"
					for j in 3:
						var delay=[0.,.089,.178][j] if jar else [0.,.157,.401][j]
						var gap=t-delay
						if gap<0:continue
						var freq=(828. if jar else 437.)+j*(111. if jar else -36.)
						v+=pow(.61,j)*exp(-gap*(17.2 if jar else 30.54))*(.342*sin(gap*TAU*freq)+.117*sin(gap*TAU*1.511*freq)+.513*wood)
					if not jar:v+=smoothstep(.16,.32,t)*.921*wood*exp(-3.84*t)
				"star_seed":
					v=.271*sin(t*TAU*541.)*exp(-6.231*t)+.15*sin(t*TAU*835.)*exp(-7.6*t)+.118*sin(t*TAU*1309.)*exp(-12.*t)
				"cicadas":
					var pulse=.577+.411*cos(t*61.22+sin(8.23*t)*2.7)
					var bloom=pow(.446+.274*sin(2.377*t)+.27*cos(5.357*t),2)
					chirr+=TAU*(3671.+13.*sin(t*6.31)+27.*s)/RATE
					v=.263*low+.067*wood+.211*bloom*pulse*(s*.283+sin(chirr)+.52*sin(chirr*1.344))
			var ramp=minf(1.,minf(t*427.,(count-i)*.0027))
			data.encode_s16(2*i,clampi(roundi(v*30244.*ramp),-32750,32750))
		var clip=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate=RATE
		clip.data=data
		if k=="cicadas":
			clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
			clip.loop_end=count
		snd.bank[k]=clip
