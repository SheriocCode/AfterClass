extends RefCounted
# A low electric motor, bamboo beads brushing twice, the point of the
# chopstick on the porcelain, and three drops. Samples are shared across rooms.
const RATE=22050

static func make(snd):
	if snd.bank.has("whir"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=147287
	for key in ["whir","beadline","stiregg","crockdrop","tinlid","roller","peck","peep"]:
		var loop=key=="whir"
		var size=RATE if loop else roundi(.72*RATE)
		var wave=PackedByteArray()
		wave.resize(size*2)
		var low=.0
		var mid=.0
		var short=.0
		for i in size:
			var t=i/float(RATE)
			var s=rng.randf_range(-1.,1.)
			low+=.038*(s-low)
			mid+=.118*(s-mid)
			short+=.62*(s-short)
			var a=.0
			match key:
				"whir":
					var belt=.846+.117*sin(TAU*23.*t)+.043*cos(TAU*3.*t)
					var seam=smoothstep(.0,.016,t)*(1.-smoothstep(.982,1.,t))
					a=.218*sin(TAU*83.*t)+.073*sin(TAU*166.*t)*belt
					a+=(.126*cos(TAU*201.*t)+seam*(.72*low+.145*mid))*belt
				"beadline":
					for j in 9:
						var b=t-j*.0385-.037*sin(j*1.31)
						if b>.0 and b<.197:
							var tone=812.+j%4*432.
							a+=exp(-43.*b)*(.193*sin(TAU*tone*b)+.16*short+.071*sin(TAU*2.39*tone*b))
				"crockdrop":
					for j in 3:
						var b=t-[.0,.156,.366][j]
						if b>.0:a+=(.36*sin(TAU*b*(571.+j*144.+b*1742.))+.121*mid)*exp(-18.*b)
				"stiregg":
					a=(.31*mid+.443*low)*exp(-7.1*t)
					a+=.155*sin(TAU*1678.*t)*exp(-17.1*t)+.22*short*exp(-64.*t)
				"roller":
					var rumble=(.832*low+.297*mid+.141*sin(TAU*91.*t))*exp(-14.41*t)
					var tooth=fmod(t,.032)
					a=rumble+.161*exp(-19.*t)*exp(-139.*tooth)*(sin(TAU*413.*tooth)+.762*short)
					a+=exp(-58.*t)*(.132*short+.143*sin(TAU*238.*t))
				"peck":
					a=(.42*mid+.37*sin(TAU*423.*t)+.23*short)*exp(-109.*t)
					if t>.079:a+=(.25*short+.32*sin(TAU*496.*t))*exp(-121.*(t-.079))
				"peep":
					var chirp=fmod(t,.243)
					var tune=2247.-1361.*t
					if t<.414:a=.262*sin(TAU*(tune*chirp+1.133*sin(chirp*34.)))*smoothstep(.0,.014,chirp)*(1.-smoothstep(.041,.149,chirp))
				"tinlid":
					a=.134*sin(TAU*151.*t)*exp(-6.3*t)
					a+=(.172*sin(TAU*637.*t)+.164*sin(TAU*1203.*t)+.395*short)*exp(-17.1*t)
			if not loop:a*=smoothstep(.0,.0017,t)*(1.-smoothstep(.624,.713,t))
			wave.encode_s16(2*i,clampi(roundi(a*28597.),-32166,32166))
		var audio=AudioStreamWAV.new()
		audio.format=AudioStreamWAV.FORMAT_16_BITS
		audio.mix_rate=RATE
		audio.data=wave
		if loop:
			audio.loop_end=size
			audio.loop_mode=AudioStreamWAV.LOOP_FORWARD
		snd.bank[key]=audio
