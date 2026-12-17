extends RefCounted
# Short local foley. One continuous air noise through the two soft clucks
# or two sniffs. No separate streaming or score player.
const RATE=22050
static func prepare(snd):
	if snd.bank.has("calling_hen"):return
	snd.bank["calling_hen"]=sample(true)
	snd.bank["warm_breath"]=sample(false)

static func sample(hen):
	var rng=RandomNumberGenerator.new()
	rng.seed=2159 if hen else 230
	var bytes=PackedByteArray()
	var n=roundi((.389 if hen else 1.175)*RATE)
	bytes.resize(n*2)
	var phase=.0
	var breath=.0
	var air=.0
	var pressure=.0
	for i in n:
		var t=float(i)/RATE
		var white=rng.randf_range(-1.,1.)
		air+=.48*(white-air)
		breath+=.104*(air-breath)
		pressure+=.029*(breath-pressure)
		var pitch=.0
		var body=.0
		if hen:
			var part=t if t<.16 else t-.16
			var curl=exp(-part*19.4)
			pitch=(337.+316.*curl+53.*air)*(.88 if t<.16 else 1.06)
			phase+=pitch*TAU/RATE
			var rasp=.32*sin(phase+.13*sin(2.*phase))+.208*sin(2.*phase)+.103*sin(3.*phase+.31)+.112*air
			body=rasp*smoothstep(.0,.012,part)*exp(-part*21.)*(1.-smoothstep(.095,.131,part))
			body+=.107*air*exp(-13.*t)
		else:
			var part=t if t<.473 else t-.473
			var pulse=smoothstep(.0,.162,part)*(1.-smoothstep(.203,.453,part))
			pitch=107.+19.*pulse+21.*breath
			phase+=pitch*TAU/RATE
			var chest=sin(phase)+.4*sin(phase*2.)+.24*sin(phase*4.)
			body=pulse*(.16*(air-breath)+.59*breath+.324*pressure+.062*chest*(1.+.48*sin(t*51.)))
		bytes.encode_s16(i*2,roundi(30534.*clampf(body,-1.,1.)))
	var wave=AudioStreamWAV.new()
	wave.mix_rate=RATE
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.data=bytes
	return wave
