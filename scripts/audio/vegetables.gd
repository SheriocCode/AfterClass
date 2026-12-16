extends RefCounted
# A short dry knock and a low hollow one under the leaf rustle.
const RATE=22050
const TYPES=["loosehead","firmhead","wetleaf","offstem","breakskin","slack","taut"]
static func fill(snd):
	if snd.bank.has("offstem"):return
	var random=RandomNumberGenerator.new()
	random.seed=701
	for k in TYPES:
		var sound=AudioStreamWAV.new()
		sound.format=AudioStreamWAV.FORMAT_16_BITS
		sound.mix_rate=RATE
		var data=PackedByteArray()
		data.resize(17324)
		var rumble=.0
		var rustle=.0
		for j in 8662:
			var t=j/float(RATE)
			var sample=random.randf_range(-1.,1.)
			rumble+=.096*(sample-rumble)
			rustle+=.384*(sample-rustle)
			var f=smoothstep(.0,.003,t)
			var value=.0
			match k:
				"slack":value=exp(-t*56.)*(.631*rumble+.232*sin(1071.*t)+.291*sample)
				"taut":value=exp(-t*23.)*(.513*sin(t*1669.)+.32*sin(t*2812.)+.192*sin(t*3346.)+.224*rumble)+.213*exp(-t*7.21)*sin(2339.*t)
				"loosehead":value=exp(-t*17.1)*(.393*sin(TAU*t*(110.+11.*exp(-t*32.)))+.222*sin(TAU*t*254.)+.294*rumble)
				"firmhead":value=exp(-t*33.)*(.486*sin(TAU*t*237.)+.221*sin(TAU*t*339.)+.615*rumble)
				"wetleaf":value=(.25*rustle+.13*sample)*exp(-t*11.)*(1.+.508*sin(159.*t))
				"offstem":
					var a=maxf(.0,t-.067)
					value=.32*rustle*exp(-t*32.)+smoothstep(.0,.002,a)*(.68*rustle+.32*sin(a*2451.))*exp(-a*56.)
				"breakskin":
					value=(.31*rustle+.26*rumble)*exp(-t*19.)+.112*sin((249.-t*371.)*t*TAU)*exp(-t*16.)
			data.encode_s16(j*2,clampi(roundi(value*f*30142.),-32760,32760))
		sound.data=data
		snd.bank[k]=sound
