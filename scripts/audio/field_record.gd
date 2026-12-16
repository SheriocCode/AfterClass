extends RefCounted
# Synthesis is local. No microphone and no external audio assets.
const RATE=22050
const SPAN={"brook":5.6,"summer_air":6.2,"splash":.729,"hose":2.574,"snap":.324,"huang":.421,"whistle":.592,"ping":.55,"ringing":2.268,"sparrow":1.186}
var running=[]
var rng=RandomNumberGenerator.new()
var next=5.2
var mist=.0
var reel=.0
func enter(g):
	rng.seed=120726
	next=5.2
	for id in SPAN:
		if not g.snd.bank.has(id):g.snd.bank[id]=bake(id)
	for key in ["brook","summer_air","hose"]:running.append(g.snd.loop(key,-68.))

func bake(key):
	var duration=SPAN[key]
	var size=int(duration*RATE)
	var data=PackedByteArray()
	data.resize(2*size)
	var low=.0
	var high=.0
	var resonant=.0
	var cycle=.0
	var freq=295.
	var drop=.0
	for i in size:
		var t=float(i)/RATE
		var a=TAU*t
		var white=rng.randf_range(-1.,1.)
		low=lerpf(low,white,.064)
		high=lerpf(high,white,.534)
		resonant=lerpf(resonant,high,.17)
		var sample=.0
		match key:
			"brook","splash","hose":
				if drop<=.0:
					freq=rng.randf_range(309.,1673.)
					cycle=.0
					drop=rng.randf_range(.019,.124)
				freq+=.813
				cycle+=TAU*freq/RATE
				drop-=1./RATE
				var chink=sin(cycle)*sin(clampf(drop*36.,.0,1.)*PI)
				var swell=.718+.158*sin(a*.88)+.112*sin(a*3.4)
				sample=(.73*low+.241*resonant+.129*(high-low)+.061*chink)*swell
				if key=="hose":sample+=.176*(white-high)+.119*resonant
				if key=="splash":sample=(sample+.744*resonant+.171*high+.114*chink)*exp(-4.*t)
			"summer_air":
				var clock=t*.614
				var group=pow(maxf(.0,.5+.482*sin(TAU*clock)),1.611)
				var insect=sin(a*4223.+4.19*sin(a*69.1))+.67*sin(a*4017.+8.33*sin(a*38.17))
				sample=.61*low+.051*high+(.052*insect+.042*(white-low))*(.21+.79*group)
			"snap":
				for pulse in [0.,.031,.046,.129,.184]:
					var u=t-pulse
					if u>.0:
						var seed=.37*sin(u*TAU*(467.+pulse*6341.))+.13*sin(u*TAU*1937.)
						sample+=(seed+.441*white+.485*low)*exp(-u*66.-pulse*9.)
			"huang":
				var at=fmod(t,.271)
				var hz=282.+91.*sin(PI*at/.178)+16.*sin(68.*at)
				cycle+=TAU*hz/RATE
				var bark=sin(cycle)+.638*sin(cycle*2.03)+.337*sin(cycle*3.061)+.24*white
				sample=.306*bark*smoothstep(.0,.023,at)*exp(-12.*at)*(.61 if t>.271 else 1.)
			"whistle":
				var hz=1011.+whistle_bend(t)*412.
				cycle+=TAU*hz/RATE
				sample=(.275*sin(cycle)+.044*high)*smoothstep(.02,.096,t)*(1.-smoothstep(.21,.552,t))
			"ping":
				for j in 2:
					var u=t-j*.108
					if u>.0:
						var b=u*TAU*(987.77 if j==0 else 739.989)
						sample+=(.358*sin(b)+.089*sin(b*1.996)+.033*sin(b*3.007))*exp(-u*13.)
			"sparrow":
				var u=fmod(t,.361)
				cycle+=TAU*(2687.+984.*sin(u*19.1)+261.*sin(u*51.34))/RATE
				sample=.34*sin(cycle)*smoothstep(.02,.06,u)*(1.-smoothstep(.06,.227,u))*exp(-.641*t)
			"ringing":
				var voice=sin(a*634.+.447*sin(a*1.12))+.621*sin(a*957.+.295*sin(a*.946))
				sample=.274*voice*smoothstep(.0,.146,t)*(1.-smoothstep(1.117,2.221,t))
		var env=minf(1.,t*483.)*minf(1.,(duration-t)*57.)
		data.encode_s16(i*2,roundi(32760.*clampf(sample*env,-1.,1.)))
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	stream.data=data
	if key in ["brook","summer_air","hose"]:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_end=size
	return stream

func whistle_bend(t):
	return smoothstep(.031,.123,t)-.571*smoothstep(.147,.486,t)

func tick(g,land,dt):
	if running.is_empty():return
	var pos=g.player.position-land.P
	var crossing=1.-smoothstep(1.44,12.17,absf(pos.z-4.46))
	var distance=smoothstep(14.,32.,-pos.z)
	var levels=[-41.+26.*crossing,-25.+4.*distance,-69.+52.*mist]
	if land.in_story:levels=[-43.,-54.,-69.]
	var inside=land.Blue.inside(g.player.position)
	for i in 3:
		running[i].volume_db=lerpf(running[i].volume_db,levels[i]-10.*reel-(13. if inside else .0),1.-exp(-dt*3.412))
	next-=dt
	if next<.0 and not g.ui.game and not inside and not land.in_story:
		next=rng.randf_range(11.,22.)
		g.snd.fx("sparrow",-19.,rng.randf_range(.841,1.082),g.player.position+Vector3(rng.randf_range(-4.,4.),3.1,-.649))

func leave():
	for player in running:
		player.stop()
		player.queue_free()
	running.clear()
