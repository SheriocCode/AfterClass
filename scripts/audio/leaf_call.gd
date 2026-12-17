extends RefCounted
# Two people blowing across a leaf. The second cannot hit the top note.
# Store intervals only, cap a phrase at seven syllables, never record the device.
const RATE=22050
const Notes=preload("res://scripts/audio/banister.gd")
const KEY="leaf_call"
const FAR="leaf_answer"
const FALL=[.841,.944,1.,1.12246,1.261]
const FROM_HER=[.715,.801,.849,.955,.956]
const EXAMPLE=[[1,0],[3,301],[4,246],[2,396]]
const LIMIT=7

static func valid(tune):
	if not tune is Array or tune.size()>LIMIT:return false
	for i in tune.size():
		var a=tune[i]
		if not a is Array or a.size()!=2 or not a[0] is int or not a[1] is int:return false
		if a[0]<0 or a[0]>4:return false
		if (i==0 and a[1]!=0) or (i>0 and (a[1]<147 or a[1]>608)):return false
	return true

static func bank(snd):
	if snd.bank.has(KEY):return
	var rng=RandomNumberGenerator.new()
	rng.seed=19920704
	for k in [KEY,FAR]:
		var older=k==FAR
		var data=PackedByteArray()
		var n=int(RATE*.451)
		data.resize(n*2)
		var phase=.0
		var low=.0
		for i in n:
			var t=i/float(RATE)
			var noise=rng.randf_range(-1.,1.)
			low+=.236*(noise-low)
			var up=.902+.098*smoothstep(.0,.056 if older else .032,t)
			phase+=TAU*836.*up*(1.+sin(36.*t)*(.007 if older else .004)-.054*smoothstep(.156,.327,t))/RATE
			var airy=.183*low*(.61+sin(phase*2.17)*.242)
			var s=.622*sin(phase)+.087*sin(phase*2.+.2)+.032*sin(phase*3.)
			var wave=s*smoothstep(.002,.024,t)*(1.-smoothstep(.142,.279,t))
			wave+=airy*(1.-smoothstep(.078,.34,t))
			wave*=smoothstep(.0,.011,t)
			var echo=i-1998
			if echo>=0:wave+=data.decode_s16(2*echo)/32768.*.157
			data.encode_s16(i*2,clampi(roundi(wave*29381.),-30169,30169))
		snd.bank[k]=Notes.wave(data)

static func pitch(note,older=false):
	return FROM_HER[note] if older else FALL[note]

static func blow(snd,n,older=false,point=null):
	bank(snd)
	snd.fx(FAR if older else KEY,-12.5 if older else -13.5,pitch(n,older),point)

static func listen(snd,tune,older=false,book=false):
	if tune.is_empty() or snd.silent or AudioServer.get_driver_name()=="Dummy":return null
	bank(snd)
	var voice=AudioStreamPlayer.new()
	snd.add_child(voice)
	voice.stream=Notes.arrange(snd.bank[FAR if older else KEY].data,tune,func(n):return pitch(n,older))
	voice.volume_db=-12.5
	if book:voice.process_mode=Node.PROCESS_MODE_ALWAYS
	voice.finished.connect(voice.queue_free)
	voice.play()
	return voice
