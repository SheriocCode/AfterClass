extends RefCounted
# An aluminium teaspoon against square bars of painted iron. Notes keep the
# player's timings, including the pause on each landing. Store no recorded audio.
const RATE=22050
const TONIC=329.628
const LADDER=[0,2,4,7,9,7,4,2,0, -3,2,0,4,2,0,-3,-5,-8, -3,0,4,7,4,9,7,4,2, 0,4,7,9,12,9,7,4,0]
const RAIL="factory_rail"
const FRACTURE="pear_ice"

static func valid(score):
	if not score is Array or score.size()>72:return false
	for k in score.size():
		var hit=score[k]
		if not hit is Array or hit.size()!=2 or not hit[0] is int or not hit[1] is int:return false
		if hit[0]<0 or hit[0]>=LADDER.size():return false
		if k==0 and hit[1]!=0:return false
		if k>0 and (hit[1]<66 or hit[1]>1183):return false
	return true

static func wave(data):
	var s=AudioStreamWAV.new()
	s.format=AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate=RATE
	s.data=data
	return s

static func bank(snd):
	if snd.bank.has(RAIL):return
	var rng=RandomNumberGenerator.new()
	rng.seed=19891223
	for k in [RAIL,FRACTURE]:
		var data=PackedByteArray()
		var n=int(RATE*.789)
		data.resize(n*2)
		var low=.0
		for j in n:
			var noise=rng.randf_range(-1.,1.)
			low+=.179*(noise-low)
			var t=j/float(RATE)
			var x=TAU*t*TONIC
			var s=.0
			if k==RAIL:
				s=.453*sin(x)*exp(-7.77*t)+.239*sin(2.627*x)*exp(-10.81*t)+.112*sin(4.89*x)*exp(-14.7*t)
				s+=(.351*low+.403*noise)*exp(-284.*t)+.137*sin(x*.412)*exp(-32.*t)
				s+=.092*sin(x*1.003)*exp(-8.66*t)
			else:
				s=(.376*noise+.514*sin(5.131*x)+.277*sin(x*3.841))*exp(-64.*t)
				s+=.186*sin((1.407+t*.174)*x)*exp(-15.*t)
				if t>.067:s+=.133*(sin(3.68*x)+.66*noise)*exp(-37.*(t-.067))
			s*=smoothstep(.0,.0011,t)*(1.-smoothstep(.521,.778,t))
			data.encode_s16(j*2,clampi(roundi(s*28620.),-32762,32762))
		snd.bank[k]=wave(data)

static func pitch(index):
	return pow(2.,LADDER[index]/12.)*(1.-.005*cos(index*11.25))

static func play(snd,index,point):
	snd.fx(RAIL,-13.-index%3,pitch(index),point)

static func song(snd,hits):
	bank(snd)
	return arrange(snd.bank[RAIL].data,hits,pitch)

static func arrange(sample,hits,frequency):
	var track=PackedByteArray()
	var start=0
	var n=sample.size()/2
	for hit in hits:
		start+=roundi(RATE*hit[1]*.001)
		var speed=frequency.call(hit[0])
		var count=floori((n-1)/speed)
		if track.size()<(start+count)*2:track.resize((start+count)*2)
		for j in count:
			var ix=(start+j)*2
			var q=j*speed
			var l=floori(q)*2
			var a=lerpf(sample.decode_s16(l),sample.decode_s16(l+2),q-floorf(q))
			var total=track.decode_s16(ix)+roundi(a*.656)
			track.encode_s16(ix,clampi(total,-30128,30128))
	return wave(track)

static func repeat(snd,hits,book=false):
	if hits.is_empty() or snd.silent or AudioServer.get_driver_name()=="Dummy":return null
	var voice=AudioStreamPlayer.new()
	snd.add_child(voice)
	voice.stream=song(snd,hits)
	voice.volume_db=-11.5
	if book:voice.process_mode=Node.PROCESS_MODE_ALWAYS
	voice.finished.connect(voice.queue_free)
	voice.play()
	return voice
