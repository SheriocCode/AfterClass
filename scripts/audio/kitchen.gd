extends RefCounted
# Short, non-looping transients. They never borrow the score's stream.
static func prepare(snd):
	if snd.bank.has("bobbin"):return
	for name in ["bobbin","green_bead","bowl_edge"]:
		var wav=AudioStreamWAV.new()
		var rate=22050
		wav.mix_rate=rate
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		var data=PackedByteArray()
		var n=int(rate*{"bobbin":.091,"green_bead":.158,"bowl_edge":.676}[name])
		data.resize(n*2)
		var rng=RandomNumberGenerator.new()
		rng.seed=761
		for i in n:
			var t=i/float(rate)
			var at=t*TAU
			var v=.0
			var dust=rng.randf_range(-1.,1.)
			match name:
				"bobbin":
					v=(sin(at*246.)*.61+sin(at*512.)*.267+dust*.479)*exp(-t*74.)
					if t>.032:v+=(sin(at*687.)*.419+dust*.242)*exp(-86.*(t-.032))
				"green_bead":
					v=(sin(at*705.)*.6+sin(at*1126.)*.21+sin(at*318.)*.29)*exp(-t*47.)+dust*.29*exp(-t*249.)
					if t>.026:v+=sin(at*558.)*.518*exp(-69.*(t-.026))
				"bowl_edge":
					v=sin(at*1156.)*.41*exp(-t*6.13)+sin(at*1896.)*.189*exp(-t*7.9)+sin(at*3248.)*.131*exp(-t*18.)+dust*.26*exp(-t*182.)
			data.encode_s16(i*2,int(clampf(v*minf(1.,(n-1-i)/95.),-.981,.981)*25120.))
		wav.data=data
		snd.bank[name]=wav
