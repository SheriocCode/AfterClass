extends RefCounted
# The same short phrase sounds different at either end of the cold pipe.
# Only the struck part of the yard and the time between knocks are stored.
const Rack=preload("res://scripts/audio/banister.gd")
const N=Rack.RATE
const CLOSE="pane_child"
const OTHER="pane_bend"
const LIMIT=12
const PITCH=[1.,.891,1.335,1.499,1.123,.749,.667]
static func valid(hits):
	if not hits is Array or hits.size()>LIMIT:return false
	for j in hits.size():
		var hit=hits[j]
		if not hit is Array or hit.size()!=2 or not hit[0] is int or not hit[1] is int:return false
		if hit[0]<0 or hit[0]>=PITCH.size():return false
		if j==0 and hit[1]!=0:return false
		if j>0 and (hit[1]<70 or hit[1]>1320):return false
	return true

static func prepare(snd):
	if snd.bank.has(CLOSE):return
	var rng=RandomNumberGenerator.new()
	rng.seed=198607
	for key in [CLOSE,OTHER]:
		var bytes=PackedByteArray()
		var n=roundi(.701*N)
		bytes.resize(n*2)
		var low=.0
		var body=.0
		for i in n:
			var t=i/float(N)
			var grit=rng.randf_range(-1.,1.)
			var a=t*TAU*246.
			var s=.352*sin(a)*exp(-t*9.3)+.231*sin(2.202*a)*exp(-t*13.)
			s+=.176*sin(a*3.74)*exp(-t*11.68)+.147*sin(a*3.821)*exp(-t*9.)
			low+=.296*(grit-low)
			s+=(.671*low+.43*grit)*exp(-t*118.)+.154*sin(a*.524)*exp(-24.*t)
			if key==OTHER:
				body+=.28*(s-body)
				s=body
				if i>761:s+=bytes.decode_s16(2*(i-760))/32768.*.258
			s*=smoothstep(.0,.0015,t)*(1.-smoothstep(.57,.7,t))
			bytes.encode_s16(i*2,clampi(roundi(s*29364.),-30720,30720))
		snd.bank[key]=Rack.wave(bytes)

static func tap(snd,i):
	prepare(snd)
	snd.fx(CLOSE,-11.8,PITCH[i])

static func repeat(snd,hits,other,book=false):
	if hits.is_empty() or snd.silent or not snd.audible:return null
	prepare(snd)
	var p=AudioStreamPlayer.new()
	var base=.861 if other else 1.
	p.stream=Rack.arrange(snd.bank[OTHER if other else CLOSE].data,hits,func(j):return base*PITCH[j])
	snd.add_child(p)
	p.volume_db=-9.8
	if book:p.process_mode=Node.PROCESS_MODE_ALWAYS
	p.finished.connect(p.queue_free)
	p.play()
	return p
