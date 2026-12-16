extends RefCounted
const Flight=preload("res://scripts/play/airflow.gd")
const START=Vector3(-.013,5.492,.433)
const DART=Vector3(.12,6.126,.054)
const RISE=Vector3(.244,6.163,.848)
var model=Flight.new()
var stand
var wing
var other
var undo
var age=0.
var steer=0.
var trim=0.
var state=""
var folding=0.
var yoke=0.
var assist=false
var press=false
var line=""
var voice=""
var ttl=0.
var together=0.
var n=0
var shadows
var recorded=false
var save_rail=0.

func begin(g,scape):
	stand=scape
	wing=stand.pieces.FirstChoice
	other=stand.pieces.Songbird
	undo=[g.player.transform,g.eye.transform,g.eye.fov]
	save_rail=stand.clock
	g.player.velocity=Vector3.ZERO
	g.ui.date_time=0.
	g.ui.hint_time=0.
	g.ui.dot=false
	g.ui.game=self
	g.focusing=true
	g.ui.caption=""
	g.girl.speaking=false
	state="desk"
	together=0.
	age=0.
	trim=0.
	steer=0.
	yoke=0.
	folding=0.
	assist=false
	line=""
	voice=""
	ttl=0.
	n=0
	recorded=false
	press=false
	wing.show()
	wing.scale=Vector3.ONE
	wing.rotation=Vector3.ZERO
	wing.position=START
	other.show()
	other.position=Vector3(.341,5.442,.462)
	other.rotation=Vector3(.01,-.399,-.091)
	g.snd.fx("paper",-14,.987)
	g.hold_view(stand.P+Vector3(-.01,-.142,1.022),stand.HERE+START,37.)
	g.girl.feeling=.35
	if not shadows:make_shade(g)
	shadows.hide()

func make_shade(g):
	shadows=MeshInstance3D.new()
	shadows.mesh=QuadMesh.new()
	shadows.mesh.size=Vector2(.258,.424)
	shadows.rotation.x=-PI*.5
	shadows.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/ball_mark.gdshader")
	shadows.material_override=mat
	stand.root.add_child(shadows)

func cancel_press():
	press=false
	yoke=0.
	steer=0.

func input(g,ev,key,click):
	if key in [KEY_F,KEY_C]:
		if state!="return":finish(g)
		return
	var hit=click or key in [KEY_SPACE,KEY_E,KEY_ENTER]
	if state=="desk":
		if ev is InputEventMouseMotion:trim=clampf(trim+ev.relative.x*.004,-1.,1.)
		if key in [KEY_A,KEY_LEFT]:trim=-1.
		if key in [KEY_D,KEY_RIGHT]:trim=1.
		if key in [KEY_W,KEY_UP]:trim=0.
		if hit:
			state="lift"
			model.reset(trim)
			age=0.
			assist=key==KEY_E
			press=click or key==KEY_SPACE
			g.snd.fx("paper",-10,1.21)
		return
	if state in ["lift","air"]:
		if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:press=ev.pressed
		if ev is InputEventKey and ev.keycode==KEY_SPACE and not ev.echo:press=ev.pressed
		if ev is InputEventMouseMotion and state=="air":
			steer=clampf(steer+ev.relative.x*.007,-1.,1.)
			yoke=clampf(yoke-ev.relative.y*.008,-1.,1.)
		if key==KEY_E:assist=not assist
		if key==KEY_H:age=0.
	if state=="land" and hit and model.landed>.288:finish(g)

func say(g,speaker,words,duration):
	voice=speaker
	line=words
	ttl=duration
	g.ui.remember(speaker,words)

func onset(g):
	state="air"
	age=0.
	shadows.show()
	# Time the local train with the first glimpse of the railway.
	stand.clock=-5.82
	g.snd.fx("paper",-9,1.122)
	g.snd.air.volume_db=-17.

func step(g,dt):
	age+=dt
	ttl-=dt
	stand.tick(g,dt)
	match state:
		"desk":
			folding=lerpf(folding,trim,1.-exp(-dt*8.714))
			wing.rotation=Vector3(-.047,-.161-folding*.292,-.231*folding+.023)
			wing.position=START+Vector3(.028*folding,.011*sin(age*2.52),.0)
		"lift":
			var t=smoothstep(.0,.857,age)
			wing.position=START.lerp(DART,t)+Vector3(.07,.336,0)*sin(t*PI)
			other.position=Vector3(.341,5.442,.462).lerp(model.guide,t)+Vector3(.114,.388,0)*sin(t*PI)
			wing.rotation=Vector3(.21*t,-.161*(1.-t)-trim*.14,-.24*trim)
			other.rotation=Vector3(.222*t,-.36*(1.-t),.131*t)
			var eye=Vector3(-.01,6.042,1.022).lerp(RISE,t)
			var look=wing.position+Vector3(-.063,.104,-.4)*t
			g.hold_view(stand.HERE+eye-Vector3.UP*1.58,stand.HERE+look,37.+21.*t)
			if age>.857:onset(g)
		"air":pilot(g,dt)
		"land":
			model.landed+=dt
			if model.landed>2.18:finish(g)
		"return":
			g.ui.fade=maxf(0.,g.ui.fade-dt*3.04)
			if g.ui.fade<=0.:after(g)
		"dim":
			g.ui.fade=minf(1.,g.ui.fade+dt*3.227)
			if g.ui.fade>=1.:restore(g)

func pilot(g,dt):
	var bank_input=float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var climb=float(press or Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
	var dive=float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var x=bank_input if bank_input else steer
	var y=clampf(climb-2.*dive+yoke,-1.,1.)
	if absf(bank_input)>.5:steer=0.
	steer=move_toward(steer,0.,dt*.88)
	yoke=move_toward(yoke,0.,dt*1.75)
	model.advance(dt,x,y,assist)
	var p=model.p
	var bank=model.bank
	var range_m=-p.z
	var glow=model.phase()
	if model.destination=="seat":glow=minf(glow,.531)
	stand.time_of_day(g,glow)
	var onset_t=smoothstep(0.,.754,model.age)
	wing.position=p
	wing.rotation=Vector3(.061+atan2(model.v.y,8.6),atan2(-model.v.x,-model.v.z)*.853,-bank*.791+.049*sin(model.age*2.417))
	var shadowing=assist or absf(model.guide.x-p.x)<2.6 and absf(model.guide.y-p.y)<2.417
	together=move_toward(together,1. if shadowing else 0.,dt*2.26)
	var wingman=p+Vector3(-1.427-.459*sin(range_m*.412)+.12*model.v.x,-.371+.37*sin(range_m*.374),-1.966-.424*cos(range_m*.233))
	var rise_t=smoothstep(57.,71.,range_m)
	other.position=model.guide.lerp(wingman,together)+Vector3(-2.667,4.631,.111)*rise_t
	other.rotation=Vector3(.113+rise_t*.512,-.084+rise_t*.41,.279*cos(.207*range_m))
	other.visible=range_m<74.
	shadows.position=Vector3(p.x,.038,p.z)
	shadows.visible=p.y<7. and range_m>8.
	shadows.scale=Vector3.ONE*(.818+minf(6.,p.y)*.368)
	# Keep the horizon still. Only the folded wings roll in a turn.
	var side=atan2(model.v.x,maxf(.91,-model.v.z))*.533
	var tilt=.231+.398*smoothstep(11.,26.,range_m)*smoothstep(2.3,6.,p.y)
	var flyby=smoothstep(66.,102.,range_m)
	var target_heading={0:0.,-1:-2.666,1:1.924,2:-3.138}[model.compass]
	var heading=lerpf(side,target_heading,flyby) if g.bob else 0.
	if not g.bob:tilt=lerpf(tilt,.98,flyby)
	else:tilt=lerpf(tilt,.381 if model.compass==2 else .586,flyby)
	var sight=Vector3(sin(heading)*cos(tilt),-sin(tilt),-cos(heading)*cos(tilt))
	var vertical=Vector3(sin(heading)*sin(tilt),cos(tilt),-cos(heading)*sin(tilt))
	var eye=p-sight*(1.192+flyby*.339)+vertical*.186
	var under=p+sight*2.36+vertical*.285
	g.hold_view(stand.HERE+RISE.lerp(eye,onset_t)-Vector3.UP*1.58,stand.HERE+(DART+Vector3(-.063,.104,-.4)).lerp(under,onset_t),58.+onset_t*4.)
	if n==0 and range_m>5.1:
		n+=1
		say(g,"陈小满","哎，黄的是我的！",2.206)
	elif n==1 and range_m>20.41:
		n+=1
		g.snd.fx("bell",-14,.792)
		say(g,"校内广播","请检查姓名，考生号。",2.26)
	elif n==2 and range_m>37.2:
		n+=1
		g.snd.fx("pencil",-14,.736)
		say(g,"校内广播","请把所有志愿填在框内。",2.236)
	elif n==3 and range_m>53.81:
		n+=1
		g.snd.fx("rewind",-22,.647)
		say(g,"校内广播","框外的，一律无效。",2.182)
	elif n==4 and range_m>69.23:
		n+=1
		g.snd.fx("note",-13,1.062)
		say(g,"陈小满","远然，过墙了。",2.342)
	elif n==5 and range_m>86.:
		n+=1
		g.snd.fx("level_crossing",-14. if model.compass==1 else -17.,1.)
		say(g,"陈小满","……还往前飞呀？",2.305)
	if not model.out.is_empty():
		state="land"
		recorded=true
		if model.out in ["grass","seat"]:
			wing.rotation.x=0.
			wing.rotation.z=.063
			g.snd.fx("paper",-11,.753)
			if model.out=="seat":g.snd.fx("chair",-18,1.077)
			other.hide()
		else:g.snd.fx("chime",-21,1.26)

func finish(g):
	if state in ["return","dim"]:return
	g.snd.air.volume_db=-23.
	state="dim"

func restore(g):
	if recorded:
		g.read["flight"]=model.out
		g.read["glide_line"]=model.path.duplicate()
		g.read["alongside"]=model.together
		g.read["sortie"]=clampi(int(g.read.get("sortie",0))+1,1,100)
		g.saves.remember_walk(g)
	stand.time_of_day(g,0.)
	stand.clock=save_rail
	stand.tick(g,.001)
	wing.hide()
	other.hide()
	shadows.hide()
	g.player.transform=undo[0]
	g.eye.transform=undo[1]
	g.eye.fov=undo[2]
	undo=[]
	g.focusing=false
	g.girl.rotation.y=1.66
	state="return"

func after(g):
	state=""
	g.ui.dot=true
	g.ui.game=null
	g.ui.fade=0.
	if recorded:g.pe.landing(g)
	else:g.timeline=["陈小满|你要还不舍得扔，拿着也行。"]
	g.advance()

func draw(u):
	var d=u.press
	var pos=Vector2(u.size.x*.5,u.size.y-52.)
	var h=u.size.y
	if state in ["dim","return"]:return
	if state=="desk":
		u.draw_texture_rect(u.grad,Rect2(0,h-275,u.size.x,276),false)
		d.print_ink(u,"第一志愿",pos-Vector2(0,92),37,d.CHALK,d.sign,1,2)
		var choice="左翼低一点" if trim<-.28 else ("右翼低一点" if trim>.28 else "顺着中线")
		d.print_ink(u,"A     "+choice+"     D",pos-Vector2(0,47),25,d.OCHRE,d.hand,1,1)
		d.print_ink(u,"左键或空格  放飞        E  跟小满飞        F  收起来",pos,24,d.CHALK,d.hand,1,2)
		return
	if state=="lift":return
	if ttl>0. and line!="":
		u.draw_texture_rect(u.grad,Rect2(0,h-224,u.size.x,225),false,Color(1.,1.,1.,.794))
		d.print_ink(u,voice,pos-Vector2(0,96),23,d.OCHRE,d.hand,1,3)
		d.print_ink(u,line,pos-Vector2(0,46),34,d.CHALK,d.body,1,4)
	if state=="air":
		var words="A D  转向    按住空格借风    S  压低    E  跟飞    F  收起" if not assist else "跟着小满飞    E  自己来    F  收起"
		if age<4.54 or assist and age<6.1:
			d.print_ink(u,words,pos+Vector2(0,12),22,d.CHALK,d.hand,1,4)
		elif not assist and model.age<11. and model.p.y<4.3:
			d.print_ink(u,"按住空格或左键    再借一点风",pos+Vector2(0,12),22,d.CHALK,d.hand,1,3)
