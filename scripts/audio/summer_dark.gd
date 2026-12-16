extends RefCounted
# A pair of crickets with different pauses. The relay and card noises are
# independent one-shots; the score can carry across a complete evening.
const RATE=22050
const SPANS={"night_crickets":6.482,"night_motor":4.21,"night_click":.241,"night_card":.328,"night_radio":3.481,"night_seed":.345,"night_flap":.633}

static func prepare(snd):
	if snd.bank.has("night_crickets"):return
	var rng=RandomNumberGenerator.new()
	rng.seed=2001072917
	for id in SPANS:snd.bank[id]=make(id,SPANS[id],rng)

static func make(id,span,rng):
	var samples=int(RATE*span)
	var data=PackedByteArray()
	data.resize(2*samples)
	var lo=.0
	var near=.0
	var mid=.0
	var beat=.0
	var warble=.0
	var z=.0
	for i in samples:
		var t=i/float(RATE)
		var ang=TAU*t
		var n=rng.randf_range(-1.,1.)
		lo+=.037*(n-lo)
		near+=.443*(n-near)
		mid+=.131*(n-mid)
		var v=.0
		match id:
			"night_crickets":
				var first=fmod(t,span/7.)
				var other=fmod(t+.344,span/5.)
				var fold=pow(maxf(.0,sin(ang*12.974)),1.282)
				var flutter=smoothstep(.03,.107,first)*(1.-smoothstep(.419,.542,first))
				v=.091*flutter*fold*(sin(ang*3378.+.742*sin(ang*12.974))+.34*sin(ang*4287.))
				if other<.331:
					v+=.093*pow(maxf(.0,sin(ang*16.134)),2)*sin(ang*2792.+.448*sin(ang*17.21))*sin(PI*other/.331)
				v+=.249*lo+.017*(n-near)
			"night_motor":
				warble+=TAU*(89.+5.73*sin(TAU*t/span))/RATE
				v=.472*lo+.147*mid+.131*(sin(warble)+.517*sin(2.*warble))*(.417+.49*sin(ang/span))
			"night_card":
				var a=smoothstep(.0,.043,t)*(1.-smoothstep(.063,.21,t))
				v=a*(.347*mid+.282*(near-lo)+.047*n)
				if t>.142:v+=(.61*lo+.219*n+.173*sin(ang*296.))*exp(-71.*(t-.142))
			"night_click":
				for b in [.0,.048]:
					if t>=b:v+=(.275*near+.37*sin(ang*743.)+.38*sin(ang*296.)+.162*n)*exp(-(t-b)*129.)
			"night_seed":
				for b in [.0,.023,.159]:
					if t>=b:v+=.733*(n-near+.3*sin(ang*756.))*exp(-(t-b)*187.)
			"night_flap":
				v=(lo+.334*near+.083*n)*sin(PI*t/span)*(.43+.37*sin(t*16.7))
			"night_radio":
				var idx=mini(8,int(t/span*9))
				var freq=[220.,294.,370.,392.,370.,330.,247.,220.,.0][idx]
				beat+=TAU*freq*(1.+.006*sin(ang*5.16))/RATE
				z+=TAU*freq*.5/RATE
				var env=pow(sin(PI*fmod(t/span*9.,1.)),.628)
				v=(.155*sin(beat+.47*sin(z))+.078*sin(beat*2.)+.147*sin(z))*env
				v+=.187*mid+.051*n
		data.encode_s16(i*2,int(32763.*clampf(v,-1.,1.)*minf(1.,t*372.)*minf(1.,(span-t)*127.)))
	var result=AudioStreamWAV.new()
	result.format=AudioStreamWAV.FORMAT_16_BITS
	result.mix_rate=RATE
	result.data=data
	if id in ["night_crickets","night_motor","night_radio"]:
		result.loop_mode=AudioStreamWAV.LOOP_FORWARD
		result.loop_end=samples
	return result
