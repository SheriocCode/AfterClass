extends Node
# Small offline synthesizer. All one-shots and loops are generated at startup.
const RATE = 22050
var bank := {}
var rng := RandomNumberGenerator.new()
var air
var hum
var silent=false
var audible=can_mix()

# Movie Maker mixes the soundtrack offline through its Dummy driver.
# A plain headless QA run still has no destination for a stream.
static func can_mix():
	return AudioServer.get_driver_name()!="Dummy" or OS.has_feature("movie")

func _ready():
	rng.seed = 1306
	for key in ["flick","step","key","paper","knock","chair","pipe","wind","buzz","note","door","tick","tin","slide","bell","rewind","chain","pencil","ring","brake","idle","chime","airbrake","snowstep","paddle"]:
		bank[key] = synth(key)
	air = loop("wind",-17)
	bank["engine"]=synth("engine")
	preload("res://scripts/audio/fan_bearing.gd").prepare(self)
	preload("res://scripts/audio/kitchen.gd").prepare(self)
	for n in range(10):bank["digit"+str(n)]=tone(n)
	bank["line"]=tone(-1)
	hum = loop("buzz",-42)

func tone(n):
	var count=int(RATE*(.558 if n<0 else .129))
	var p="123456789*0#".find(str(n))
	var a=457 if n<0 else [697,770,852,941][floori(p/3.)]
	var b=440 if n<0 else [1209,1336,1477][p%3]
	var raw=PackedByteArray()
	raw.resize(count*2)
	for i in count:
		var phase=TAU*i/float(RATE)
		var output=(sin(phase*a)+sin(phase*b))*.29
		raw.encode_s16(i*2,int(32764.*output*minf(1.,i/109.)*minf(1.,(count-i)/399.)))
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=RATE
	clip.data=raw
	return clip

func synth(kind):
	var seconds = {"coals":4.173,"paste":.809,"snip":.236,"level_crossing":3.326,"clatter":.592,"spill":.589,"charge":.151,"paddle":.221,"rain":4.,"hiss":3.16,"yardbed":2.908,"carrier":3.22,"flick":.56,"snowstep":.46,"step":.28,"key":.72,"paper":.57,"knock":.34,"chair":.65,"pipe":1.3,"wind":4,"buzz":2,"note":2,"door":.8,"tick":.09,"tin":.48,"slide":.74,"bell":2.7,"rewind":1.6,"engine":4.3,"ring":1.48,"brake":.73,"pencil":.31,"chain":2.,"idle":2.0,"chime":2.1,"airbrake":1.053}[kind]
	var samples = PackedByteArray()
	var n = int(seconds*RATE)
	samples.resize(n*2)
	var low = 0.
	var mid = 0.
	var flake=.0
	for i in n:
		var t = float(i)/RATE
		var phase = t*TAU
		var noise = rng.randf_range(-1,1)
		low = lerpf(low,noise,.027)
		mid = lerpf(mid,noise,.25)
		var v = 0.
		match kind:
			"coals":
				# Occasional resin ticks over a low draught. No trigger restarts the music.
				if noise>.99947:flake=absf(mid)*1.88
				flake*=.983
				v=(.721+.234*sin(phase*1.137)+.082*sin(phase*3.411))*low*1.846
				v+=flake*(.788*noise+.268*sin(phase*1061.))+.027*mid
			"paste":
				for j in 4:
					var life=t-[.07,.204,.293,.586][j]
					if life<.0 or life>.149:continue
					v+=minf(life*141.,1.)*(.273*sin(life*TAU*(181.+j*14.+1237.*life))+.897*low)*exp(-life*27.)
			"snip":
				var edge=sin(PI*clampf(t/.182,.0,1.))
				var end=maxf(.0,t-.134)
				v=sin(phase*(2446.-4600.*t))*.038*edge+.262*edge*(noise-mid)
				v+=minf(1.,end*893.)*exp(-end*62.)*(.592*mid+.236*sin(2541.*phase)+.116*sin(631.*phase))
			"level_crossing":
				# A far double horn and the two axles passing a rail joint.
				var delay=.238
				var passing=phase*(1.023-.0068*t)+.032*sin(phase*5.6)
				var horn=.293*sin(337.63*passing)+.216*sin(269.1*passing)+.097*sin(675.54*passing)
				var puff=smoothstep(.046,.204,t)*(1.-smoothstep(.563,.906,t))
				puff+=smoothstep(.884,1.102,t)*(1.-smoothstep(1.661,2.61,t))
				var metal=fmod(t+.17,.713)
				var hit=exp(-metal*23.)
				if metal>delay:hit+=.69*exp(-(metal-delay)*19.)
				v=(horn+.053*mid)*puff
				v+=(.211*low+.038*mid+(.148*mid+.116*sin(phase*151.)+.066*sin(phase*314.))*hit)*smoothstep(0.,.316,t)*(1.-smoothstep(2.116,3.3,t))
			"rain":
				var drip=fmod(t+.083*sin(3.*t),.432)
				v=(.132*noise+.356*mid+.691*low)*(.83+.095*sin(4.71*t))
				v+=(.063*sin(phase*1159)+.125*mid)*exp(-65.*drip)
			"hiss":
				v=.138*mid+.077*low+.029*noise+.052*sin(phase*100.)
				var squeal=fmod(t,.79)
				v+=.097*sin(phase*757.)*exp(-squeal*67.)
			"yardbed":
				var ball=fmod(t,.727)
				v=.541*low+.223*mid+.059*noise
				v+=(.34*sin(phase*918.)+.22*mid)*exp(-ball*46.)
				v+=.12*sin(phase*(764.+2.*sin(phase*3.)))*exp(-absf(t-1.974)*8.)
			"carrier":
				v=.284*low+.076*mid
				var ringing=(sin(phase*439.)+.57*sin(phase*427.))*.214
				v+=ringing*smoothstep(0.,.019,t)*(1.-smoothstep(.97,1.,t))
			"clatter":
				var second=maxf(t-.081,0.)
				v=.38*mid*exp(-t*59.)+(.171*sin(phase*1428.)+.121*sin(phase*2361.)+.08*sin(phase*2731.))*exp(-t*14.)
				if t>.081:v+=(.19*mid+.166*sin(phase*1883.)+.107*sin(phase*1163.))*exp(-second*19.4)
			"charge":
				v=.317*sin(phase*1477.)*minf(1.,maxf(0.,.132-t)*44.)+.021*mid
			"spill":
				v=.49*mid*exp(-t*14.)+(.585*low+.121*noise)*exp(-t*7.)
				v+=.137*sin(phase*(532.+1631.*t))*exp(-t*23.)
			"paddle":
				v=.392*sin(phase*867.)*exp(-t*43.)+.219*sin(phase*1459.)*exp(-t*52.)+.51*mid*exp(-t*129.)
			"flick":
				v=(.177*sin(phase*882.)+.16*sin(phase*1816.)+.106*sin(phase*2471.))*exp(-13.*t)
				v+=.32*mid*exp(-109.*t)+.17*low*exp(-4.*t)
			"snowstep":
				var heel=exp(-t*17.)+.5*exp(-absf(t-.116)*32.)
				var grit=.42+.62*abs(sin(t*123.)*cos(t*73.))
				v=(low*.85+mid*.43+.134*noise)*heel*grit+.094*sin(phase*81.)*exp(-t*26.)
			"ring":
				var ring=t if t<.119 else t-.119
				v=(.213*sin(phase*1167)+.123*sin(phase*1734)+.073*sin(phase*2338))*exp(-ring*4.67)+.11*noise*exp(-ring*96.)
			"chain":
				var link=fmod(t,.0625)
				v=low*.38+.037*mid+.024*sin(phase*77)+(.13*mid+.056*sin(phase*928))*exp(-link*131.)
				v+=mid*.081*exp(-7.*fmod(t,.5))
			"brake":
				v=(mid*.32+sin(phase*(736.-223*t))*.066+low*.61)*sin(t/seconds*PI)
			"pencil":
				v=(.367*mid+.117*noise+.043*sin(phase*(928.+137.*t)))*sin(t/seconds*PI)*(.56+.32*sin(phase*12.))
			"idle":
				var vroom=phase*36.+.18*sin(phase*3.)
				v=.25*sin(vroom)+.09*sin(vroom*2.)+.075*sin(vroom*3.)+.296*low+.072*mid
			"airbrake":
				v=(.392*mid+.223*noise+.66*low)*pow(1.-t/seconds,.66)
				v+=sin(phase*(176.+t*68.))*.112*sin(t/seconds*PI)
			"chime":
				for j in 3:
					var dt=t-j*.282
					if dt>=0.:
						var note=[587.33,440.,493.88][j]
						v+=(.243*sin(phase*note)+.079*sin(phase*note*2.017))*exp(-dt*3.4)*smoothstep(0.,.026,dt)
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
	if kind in ["wind","buzz","chain","idle","rain","hiss","yardbed","carrier","coals"]:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = n
	return clip

func loop(key,db):
	var p = AudioStreamPlayer.new()
	add_child(p)
	p.stream = bank[key]
	p.volume_db = db
	if audible: p.play()
	return p

# The room may already be playing the same waveform in a loop. A short
# effect must still finish, without changing that room's stream.
var once={}

func single(key):
	var clip=bank[key]
	if not clip is AudioStreamWAV or clip.loop_mode==AudioStreamWAV.LOOP_DISABLED:return clip
	if not once.has(key):
		var one=clip.duplicate()
		one.loop_mode=AudioStreamWAV.LOOP_DISABLED
		once[key]=one
	return once[key]

func fx(key,db=-10.0,pitch=1.0,at=null,in_book=false):
	if silent or not audible: return
	var p
	if at == null:
		p = AudioStreamPlayer.new()
		add_child(p)
	else:
		p = AudioStreamPlayer3D.new()
		add_child(p)
		p.global_position = at
		p.unit_size = 3.
	if in_book:p.process_mode=Node.PROCESS_MODE_ALWAYS
	p.stream = single(key)
	p.pitch_scale = pitch
	p.volume_db = db
	p.finished.connect(p.queue_free)
	p.play()

