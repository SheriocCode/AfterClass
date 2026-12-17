extends RefCounted
# Keep these small pieces of the flat in the actual room. Leaving the scene
# during a close shot must be equivalent to closing the book and reopening it.
const Tune=preload("res://scripts/audio/banister.gd")
const CALL="winter_imitate"
const PENCIL="winter_pencil"
var p
var rest={}
var scene=""
var age=.0
var marks=[]
var until=.0
var day
var middle
var nudge=-1.

func settle(g,site):
	p=site.parts
	for name in ["ButtonCloth","Sparrow0","Sparrow1","Sparrow2","MarkingPencil","MothersBike","WorkersTin","TinLid","FirstMouthful","FlyingChen","SummerTicket","CoatButton","FarLetter","MothersGate"]:
		rest[name]=p[name].transform
	for h in [0,1]:
		marks.append(site.label_at(g,"快十八了" if not h else "还有我",-1.951,6.154,-3.347+.269*h,.056,"564236",PI*.5,.0,true))
	letters(g)
	make_sound(g.snd)

func reset(g):
	scene=""
	age=.0
	until=.0
	store(g)
	# The pair of marks stays on the wall after the close shot.
	update_marks(g.read.has("loft_strip"),g.read.get("pipe_later")=="loft_strip")
	p.MarkingPencil.hide()
	p.ButtonCloth.visible=not g.read.has("loft_sill")
	p.ButtonCloth.transform=rest.ButtonCloth

func update_marks(one,two):
	for i in 2:
		var line=p["NewMark"+str(i)]
		line.scale.z=1.
		line.visible=one if i==0 else two
		marks[i].visible=line.visible

func view(g,action):
	scene=action
	age=.0
	match action:
		"cloth":
			p.ButtonCloth.transform=rest.ButtonCloth
			p.ButtonCloth.show()
			g.snd.fx("paper",-24.,.81)
		"growth":
			update_marks(false,false)
			p.MarkingPencil.show()
		"write","join":
			if action=="join":update_marks(true,false)
			p.MarkingPencil.show()
			g.snd.fx(PENCIL,-9.)
		"call","echo":
			if action=="call":
				g.snd.fx(CALL,-13.,1.091,g.eye.global_position+Vector3(.74,-.113,.14))
			else:
				g.snd.fx(CALL,-18.,.883,g.loft.P+Vector3(.893,1.646,-2.261))
			until=.841
	on_view(g,action)
	step(g,.0)

func step(g,dt):
	age+=dt
	step_props(g)
	var clock=g.loft.land.time
	if scene=="cloth":
		var t=smoothstep(.0,.978,age)
		p.ButtonCloth.position=rest.ButtonCloth.origin+Vector3(-.13*t,.298*t,.238*t)
		p.ButtonCloth.rotation=Vector3(-t*1.412,.483*t,.36*t)
		p.ButtonCloth.visible=t<1.
	if scene in ["write","join","growth"]:
		var more=scene=="join"
		var line=p.NewMark1 if more else p.NewMark0
		var t=.0 if scene=="growth" else smoothstep(.062,.927,age)
		line.visible=t>.01
		line.scale.z=maxf(.01,t)
		p.MarkingPencil.position=line.position+Vector3(.004,.0017*sin(34.*t),t*(.251 if more else .224))
		p.MarkingPencil.rotation=Vector3(.0,-.948+.169*t,-.27+.059*sin(9.*t))
		if t>.994:
			marks[1 if more else 0].show()
			p.MarkingPencil.position.x+=.093*smoothstep(1.,1.263,age)
			p.MarkingPencil.visible=age<1.222
	until=maxf(.0,until-dt)
	# Exactly one sparrow keeps hopping back across its own footprints.
	for i in 3:
		var obj=p["Sparrow"+str(i)]
		var a=fposmod(clock+2.434*i,4.17)
		var pos=rest[obj.name].origin
		var close=clampf(until*1.7,.0,1.)
		if not i:
			var b=smoothstep(.0,.311,a)-smoothstep(3.37,3.73,a)
			pos+=Vector3(.229*b,0,-.394*b)
			if a<.311:pos.y+=.183*sin(PI*a/.311)
			if a>3.37 and a<3.73:pos.y+=.17*sin(PI*(a-3.37)/.36)
		obj.position=pos
		var tilt=smoothstep(.814,1.071,a)-smoothstep(1.325,1.473,a)
		obj.rotation=Vector3(tilt*.514*(1.-close),.192*sin(a*4.524)+close*.381,close*.077)

func ink(g,obj,text,pos,h,dye,tilt=.0,hand=false):
	var l=g.room.ink(text,pos.x,pos.y,pos.z,h,dye,.0,tilt,obj)
	if hand:l.font=g.ui.press.hand
	return l

func letters(g):
	ink(g,p.SummerTicket,"县 客  运",Vector3(-.003,.021,.001),.0084,"8a3528")
	ink(g,p.SummerTicket,"贰角",Vector3(.052,.011,.001),.008,"7b4832")
	day=ink(g,p.SummerTicket,"07  26",Vector3(.052,-.014,.001),.0052,"764337")
	ink(g,p.SummerTicket,"0 4 1 9 7",Vector3(.0,-.024,.001),.0047,"874635")
	ink(g,p.FarLetter,"远    方",Vector3(.0,.011,.003),.024,"4c5063",.0,true)
	middle=ink(g,p.FlyingChen,"陈",Vector3(.0,.024,.035),.052,"354359",-PI*.5,true)
	ink(g,p.FlyingChen,"远",Vector3(-.047,.024,.038),.022,"536a7b",-PI*.5,true)
	ink(g,p.FlyingChen,"然",Vector3(.047,.024,.038),.022,"536a7b",-PI*.5,true)
	ink(g,p.TinLid,"吴 秋 兰",Vector3(.0,.031,.0),.019,"443f31",-PI*.5,true)

func store(g):
	for key in ["MothersBike","WorkersTin","TinLid","FirstMouthful","FlyingChen","SummerTicket","CoatButton","FarLetter","MothersGate"]:
		p[key].transform=rest[key]
		p[key].visible=key=="MothersGate"
	day.text="07  29" if g.read.get("north_shift",false) else "07  26"
	var sent=g.read.get("pipe_later")=="loft_mail"
	p.FarLetter.rotation=Vector3(.169,PI,.071)
	p.FarLetter.visible=not sent
	middle.show()
	p.FlyingChen.visible=sent
	p.FlyingChen.rotation=Vector3(.023,-.134,-.047)
	p.SummerTicket.visible=g.read.get("pipe_kept")=="wind" and not g.read.has("pipe_later")
	p.SummerTicket.rotation=Vector3(.0,PI*.5,.308)

func prop_at(g,obj,pos,rot):
	obj.global_transform=g.eye.global_transform*Transform3D(Basis.from_euler(rot),pos)
	obj.show()

func on_view(g,action):
	match action:
		"letter":
			g.loft.focus(g,Vector3(-1.356,1.642,3.786),Vector3(-1.451,1.704,4.449),38.)
			p.FarLetter.show()
			p.FlyingChen.hide()
		"folded":
			middle.hide()
			p.FarLetter.hide()
			g.snd.fx("paper",-16.,1.09)
		"surname":
			middle.show()
			g.snd.fx(PENCIL,-14.,1.244)
		"send":
			g.loft.focus(g,Vector3(.874,1.486,3.62),Vector3(1.056,.636,1.257),42.)
			g.snd.fx("paper",-17.,.748)
		"ticket":
			g.loft.focus(g,Vector3(.714,6.236,-3.687),Vector3(.712,6.244,-4.33),23.)
			g.snd.fx("paper",-19.,1.22)
			p.SummerTicket.show()
			p.CoatButton.hide()
		"shade":
			nudge=-1.
			g.ui.margin_note="←   挪一挪扣子   →"
		"meal":
			g.loft.focus(g,Vector3(6.434,1.469,9.332),Vector3(6.203,.918,8.756),43.)
			p.MothersBike.show()
			p.WorkersTin.show()
			p.TinLid.show()
		"taste":
			p.TinLid.hide()
			p.FirstMouthful.show()

func step_props(g):
	match scene:
		"roll","rattle":
			p.MothersGate.position.y=absf(sin(age*31.))*exp(-5.6*age)*.057
		"folded","surname":
			prop_at(g,p.FlyingChen,Vector3(.012,-.018+.021*sin(age),-.444),
				Vector3(1.239+.144*cos(age),.073,-.27+.064*sin(2.16*age)))
		"send":
			var f=clampf(age/1.29,.0,1.)
			var z=lerpf(3.218,.907,1.41*f-.41*f*f)
			var x=lerpf(.986,1.072,f)+.13*sin(TAU*f)
			var y=lerpf(1.293,.361,f)+.338*sin(PI*f)
			p.FlyingChen.position=Vector3(x,y,z)
			p.FlyingChen.rotation=Vector3(-.408*f+.31*cos(PI*f)+.727*smoothstep(.9,1.,f),-.137+.302*sin(f*TAU),-.054+.371*sin(TAU*f))
			p.FlyingChen.show()
		"ticket","shade":
			var tilt=Basis.from_euler(Vector3(-.023,.038,-.084+.013*sin(g.loft.land.time)))
			var view=g.eye.global_transform*Transform3D(tilt,Vector3(.0,.006,-.307))
			p.SummerTicket.global_transform=view
			if scene=="shade":
				var cut=nudge if nudge>=.0 else .062+.866*smoothstep(.0,2.414,age)
				var at=Vector3(.04-.019*cut,-.004,-.0034)
				p.CoatButton.global_transform=view*Transform3D(Basis(Vector3.BACK,.46*cut),at)
				p.CoatButton.show()
		"meal","taste":
			var f=smoothstep(.0,1.17,age) if scene=="meal" else 1.
			p.WorkersTin.position=rest.WorkersTin.origin+Vector3(.041,.184,.089)*f
			p.WorkersTin.rotation=Vector3(.27*f,.023+.16*f,-.085*f)
			p.TinLid.position=p.WorkersTin.position+Vector3(-.275*f,.071+.172*f,.087*f)
			p.TinLid.rotation=Vector3(-f*1.34,f*.822,.0)
			p.TinLid.visible=f<.986
			if scene=="taste":
				var t=smoothstep(.0,2.263,age)
				p.FirstMouthful.position=p.WorkersTin.position+Vector3(-.29*t,.078+.409*t,.056*t)
				p.FirstMouthful.rotation=Vector3(-.223,.999*t,.0)
				p.FirstMouthful.visible=t<.948

func adjust(ev,key):
	if scene!="shade":return false
	var sign_x=.0
	if key in [KEY_A,KEY_LEFT]:sign_x=-.182
	if key in [KEY_D,KEY_RIGHT]:sign_x=.182
	if ev is InputEventMouseMotion:sign_x=ev.relative.x*.0037
	if not sign_x:return false
	if nudge<.0:nudge=.062+.866*smoothstep(.0,2.414,age)
	nudge=clampf(nudge-sign_x,.0,1.)
	return true

func make_sound(snd):
	if snd.bank.has(CALL):return
	# A wavering two-note imitation from the stairs. The return comes
	# from below, slower and a little lower. It never takes a music voice.
	var n=int(Tune.RATE*.812)
	var voice=PackedByteArray()
	var graphite=PackedByteArray()
	voice.resize(n*2)
	graphite.resize(n*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=20020101
	var phase=.0
	var dull=.0
	for i in n:
		var t=i/float(Tune.RATE)
		var tone=327.+222.*smoothstep(.026,.224,t)-246.*smoothstep(.238,.691,t)+6.*sin(t*36.)
		phase+=TAU*tone/Tune.RATE
		var lip=smoothstep(.073,.299,t)-smoothstep(.392,.77,t)
		var air=rng.randf_range(-1.,1.)
		var env=smoothstep(.0,.079,t)*(1.-smoothstep(.348,.748,t))
		var note=.394*sin(phase)+lip*(.219*sin(phase*2.01)+.061*sin(phase*3.))+air*.012
		voice.encode_s16(i*2,int(note*29217.*env))
		dull+=.317*(air-dull)
		var press=(.143+.081*sin(t*32.)+.038*cos(t*78.))*smoothstep(.0,.08,t)*(1.-smoothstep(.659,.807,t))
		graphite.encode_s16(i*2,int((air-dull)*21761.*press))
	snd.bank[CALL]=Tune.wave(voice)
	snd.bank[PENCIL]=Tune.wave(graphite)
