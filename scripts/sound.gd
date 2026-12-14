extends Node
# Small offline synthesizer. All one-shots and loops are generated at startup.
const RATE = 22050
var bank := {}
var rng := RandomNumberGenerator.new()
var air
var hum
var silent=false

func _ready():
	rng.seed = 1306
	for key in ["step","key","paper","knock","chair","pipe","wind","buzz","note","door","tick","tin","slide","bell","rewind"]:
		bank[key] = synth(key)
	air = loop("wind",-17)
	bank["engine"]=synth("engine")
	hum = loop("buzz",-42)

func synth(kind):
	var seconds = {"step":.28,"key":.72,"paper":.57,"knock":.34,"chair":.65,"pipe":1.3,"wind":4,"buzz":2,"note":2,"door":.8,"tick":.09,"tin":.48,"slide":.74,"bell":2.7,"rewind":1.6,"engine":4.3}[kind]
	var samples = PackedByteArray()
	var n = int(seconds*RATE)
	samples.resize(n*2)
	var low = 0.
	var mid = 0.
	for i in n:
		var t = float(i)/RATE
		var phase = t*TAU
		var noise = rng.randf_range(-1,1)
		low = lerpf(low,noise,.027)
		mid = lerpf(mid,noise,.25)
		var v = 0.
		match kind:
			"engine":
				var rev=phase*(43.+5.*t)+.42*sin(phase*12.)
				v=(.19*sin(rev)+.075*sin(2.*rev)+.066*sin(3.*rev)+.55*low)*(1.-smoothstep(1.6,4.3,t))
				v+=.16*mid*exp(-t*3.3)
			"bell":
				var ring=fmod(t,.116)
				v=(.24*sin(phase*817)+.18*sin(phase*1267)+.08*sin(phase*2156)+mid*.055)*exp(-ring*7.)*(1.-smoothstep(1.55,2.68,t))
			"rewind":
				var wheel=phase*(311.+235.*t-90.*t*t)
				v=(.13*sin(wheel)+.06*cos(wheel*2.014)+.19*mid+.061*noise)*sin(t/seconds*PI)
				if t>1.39:v+=(mid+.26*sin(phase*187))*exp(-(t-1.39)*47.)
			"wind": v = low*(.6-.26*cos(phase*.5)+.1*sin(phase*1.25))+.025*sin(phase*81)
			"buzz": v = .25*sin(phase*100)+.14*sin(phase*200)+.1*mid+.08*sin(phase*51)
			"step": v = (low*1.85+.26*sin(phase*(87-t*90)))*exp(-24*t)+mid*.23*exp(-33*abs(t-.105))
			"paper": v = (mid-.24*noise)*(.3+.2*sin(t*41)+.1*cos(t*82))*sin(PI*t/seconds)
			"slide":
				v = (low*.9+mid*.23+.045*sin(phase*(252+13*sin(t*8))))*pow(sin(PI*t/seconds),1.4)
			"tin":
				for hit in [0.,.052,.147]:
					var u=t-hit
					if u>=0:
						v+=(.24*sin(u*TAU*641)+.17*sin(u*TAU*1132)+.105*sin(u*TAU*2088)+.17*mid)*exp(-u*28.-hit*8.)
			"knock": v = (.55*sin(phase*111)+.3*sin(phase*199)+.4*mid)*exp(-18*t)
			"chair": v = (.36*low+.1*sin(phase*212+5*sin(t*58))+.11*mid)*sin(PI*t/seconds)
			"pipe": v = (.21*sin(phase*652)+.25*sin(phase*657)+.12*sin(phase*1320))*exp(-4*t)
			"door": v = (.57*sin(phase*61)+.27*sin(phase*87)+low*2.6)*exp(-10*t)
			"tick": v = (.3*mid+sin(phase*1290)*.23)*exp(-70*t)
			"note": v = (.26*sin(phase*330)+.13*sin(phase*661)+.04*sin(phase*995))*exp(-2.9*t)
			"key":
				for j in 5:
					var dt = t-[0,.071,.23,.27,.45][j]
					if dt>0: v += (.19*sin(phase*(1900+314*j))+.14*sin(phase*(3103+53*j))+.2*noise)*exp(-24*dt)
		samples.encode_s16(i*2,int(32760*clamp(v,-1.,1.)*minf(1.,t*450.)*minf(1.,(seconds-t)*80.)))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = samples
	if kind in ["wind","buzz"]:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = n
	return clip

func loop(key,db):
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.stream = bank[key]
	p.volume_db = db
	if AudioServer.get_driver_name()!="Dummy": p.play()
	return p

func fx(key,db=-10.0,pitch=1.0,at=null):
	if silent: return
	var p
	if at == null:
		p = AudioStreamPlayer.new()
		add_child(p)
	else:
		p = AudioStreamPlayer3D.new()
		add_child(p)
		p.global_position = at
		p.unit_size = 3.
	p.stream = bank[key]
	p.pitch_scale = pitch
	p.volume_db = db
	p.finished.connect(p.queue_free)
	if AudioServer.get_driver_name()!="Dummy": p.play()

