extends RefCounted
# The same patch of shade sometimes answers from the opposite bank.
const RATE=22050
const VOICES={
	"creek_finch":[[.027,.161,2081.,471.],[.241,.089,2817.,-214.],[.43,.245,2572.,-526.],[.741,.141,2126.,416.]],
	"creek_peep":[[.0,.087,2468.,806.],[.152,.142,2716.,-491.],[.34,.071,2423.,611.]],
	"creek_bell":[[.0,.783,1177.,-.52],[.094,.653,1417.,15.2]]}

static func bank(snd):
	if snd.bank.has("creek_finch"):return
	for name in VOICES:
		var bytes=PackedByteArray()
		bytes.resize(RATE*2)
		for note in VOICES[name]:
			var phase=.0
			for i in int(note[1]*RATE):
				var sec=i/float(RATE)
				var t=sec/note[1]
				var x=int(note[0]*RATE+i)*2
				var amp=pow(sin(t*PI),1.7)
				var sample=.0
				if name=="creek_bell":
					phase+=TAU*note[2]/RATE
					sample=(.47*sin(phase)+.24*sin(1.537*phase)+.175*sin(2.38*phase))*exp(-t*5.77)*minf(1.,t*255.)*(1.-t)
				else:
					phase+=TAU*(note[2]+t*note[3]+34.*sin(sec*211.)+127.*sin(PI*t))/RATE
					sample=(.54*sin(phase)+.108*sin(2.*phase)+.031*sin(3.*phase))*amp
				bytes.encode_s16(x,clampi(bytes.decode_s16(x)+int(sample*26501.),-32767,32767))
		var sound=AudioStreamWAV.new()
		sound.format=AudioStreamWAV.FORMAT_16_BITS
		sound.mix_rate=RATE
		sound.data=bytes
		snd.bank[name]=sound
