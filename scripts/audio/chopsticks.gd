extends RefCounted
# Short mono impulses for the board, the edge of the tin, and the
# little loudspeaker. Only timing goes into the book.
const RATE=22050
const N=8456
const ECHO="chop_mail"
const BOARD="chop_board"
const TIN="chop_tin"
const PHONE="chop_ear"
static func voice(wave):
	var out=AudioStreamWAV.new()
	out.format=AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate=RATE
	out.data=wave
	return out

static func fill(snd):
	if snd.bank.has(BOARD):return
	var random=RandomNumberGenerator.new()
	random.seed=21897
	for k in [TIN,BOARD,PHONE]:
		var wave=PackedByteArray()
		wave.resize(N*2)
		var lower=.0
		var band=.0
		var tail=.0
		for j in N:
			var s=random.randf_range(-1.,1.)
			lower+=.163*(s-lower)
			band+=.452*(s-band)
			var t=j/float(RATE)
			var value=.0
			match k:
				TIN:
					value=.197*s*exp(-t*101.)+.172*sin(t*TAU*2033.)*exp(-t*23.)
					value+=.24*sin(t*TAU*638.)*exp(-t*11.)+.25*sin(t*TAU*1234.)*exp(-t*9.77)
				BOARD:
					value=exp(-t*39.)*(.411*band+.29*sin(t*TAU*258.)+.237*sin(t*TAU*783.))
					value+=exp(-t*19.)*(.293*sin(t*TAU*117.)+.19*lower)
				PHONE:
					var e=.611*s*exp(-t*74.)+sin(t*TAU*846.)*.251*exp(-t*18.)
					e+=.173*sin(t*TAU*561.)*exp(-t*19.)+.125*sin(t*TAU*1309.)*exp(-t*24.)
					tail+=.443*(e-tail)
					value=tail+.023*lower
			var env=smoothstep(.0,.0016,t)*(1.-smoothstep(.323,.381,t))
			wave.encode_s16(2*j,clampi(roundi(env*value*31122.),-32760,32760))
		snd.bank[k]=voice(wave)

static func repeat(snd,hits,in_book=false):
	if hits.is_empty():return
	fill(snd)
	var sample=snd.bank[PHONE].data
	var track=PackedByteArray()
	var start=0
	for gap in hits:
		start+=roundi(RATE*gap*.001)
		track.resize((start+N)*2)
		for j in N:
			var i=(start+j)*2
			var value=sample.decode_s16(j*2)+track.decode_s16(i)
			track.encode_s16(i,clampi(value,-31224,31224))
	snd.bank[ECHO]=voice(track)
	snd.fx(ECHO,-8.,1.,null,in_book)
