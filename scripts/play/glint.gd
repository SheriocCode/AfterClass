extends RefCounted
# A memory game. When the eyes are open the light can move. When the
# eyes are closed, the missing drawing is still there on the inside.
const LIMIT=Vector2(2.304,.545)
const CUTS=3
var frame
var old
var aim=Vector2.ZERO
var pointer=Vector2.ZERO
var anchors=[]
var elapsed=.0
var hold=.0
var visible_for=.0
var squeeze=.0
var reached=.0
var spots=0
var edges=Vector3.ZERO
var reveal=.0
var crossing=0.
var hint=0.
var easy=false
var study=false
var shut_button=false
var use_key=false
var tapping=false
var pressed=false
var bar=0
var strikes=0
var recite=.0
var mode=""
var seen=false
var rubbed=.0
var handle=Vector2.ZERO
var timeout=.0
var amount=.0
var dry=0.
var spent=.0
var tempo=0
var paste=false

func begin(g,source,kind):
	frame=source
	old=[g.player.transform,g.eye.transform,g.eye.fov]
	g.player.velocity=Vector3.ZERO
	g.ui.game=self
	g.ui.dot=false
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.action=""
	g.ui.journal_tip=.0
	g.ui.guide=Vector2.ZERO
	g.active=""
	g.focusing=true
	mode=kind
	elapsed=.0
	pressed=false
	use_key=false
	shut_button=false
	tapping=false
	if mode=="sheet":
		g.hold_view(Vector3(-.028,.0,-3.646),Vector3(-.038,1.138,-3.824),40.5)
		g.eye.position.y=1.592
		frame.reset_paper(true)
		frame.eraser.position=Vector3(.073,.027,.115)
		g.snd.fx("paper",-11,1.012)
		handle=Vector2(.072,.11)
		rubbed=.0
		spent=.0
		tempo=0
		amount=.0
		dry=.0
		paste=false
		return
	g.place(Vector3(-2.767,0.,.671),Vector3(-.416,1.979,-4.718))
	g.eye.position.y=1.375
	g.eye.rotation.x=.0728
	g.eye.fov=30.
	frame.wake(g)
	aim=Vector2(-.25,.189)
	pointer=aim
	# Keep the three perches separated. Vary the exact chalk marks and
	# order, but keep the same three when the player puts the watch down.
	if anchors.is_empty():
		anchors=[Vector2(-1.517,-.208),Vector2(1.427,-.159),Vector2(.136,.243)]
		for i in CUTS:
			anchors[i]+=Vector2(randf_range(-.184,.184),randf_range(-.128,.128))
		if randi()%2:anchors.reverse()
		if randi()%2:
			for i in CUTS:anchors[i].x=-anchors[i].x
	for i in CUTS:frame.matte.set_shader_parameter(["first","second","third"][i],anchors[i])
	spots=0
	edges=Vector3.ZERO
	reveal=.0
	crossing=.0
	recite=.298
	strikes=0
	bar=1
	easy=false
	study=false
	seen=false
	hint=6.
	squeeze=.0
	reached=.0
	hold=.0
	visible_for=.0
	timeout=.0
	preview(g)
	g.snd.fx("tin",-12,1.32)

func cancel_press():
	# A release can be swallowed by the pause card or the radio.
	pressed=false
	shut_button=false
	use_key=false
	tapping=false

func input(g,ev,key,click):
	if ev is InputEventKey and not ev.echo:
		if ev.keycode==KEY_SPACE:use_key=ev.pressed
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_RIGHT:shut_button=ev.pressed
		if ev.button_index==MOUSE_BUTTON_LEFT:pressed=ev.pressed
	if key==KEY_C:
		finish(g,mode!="sheet" and spots==CUTS)
		return
	if elapsed<.12:return
	if mode=="sheet":
		if key in [KEY_E,KEY_ENTER,KEY_KP_ENTER] and not paste:
			finish(g,true)
		elif ev is InputEventMouseMotion and pressed and not paste:
			var travel=ev.relative.length()
			amount=minf(amount+.000827*g.sens*travel,.381)
		return
	if spots==CUTS:
		if key in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or click:finish(g,true)
		return
	if key in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
		easy=true
		seen=true
		timeout=.0
		g.snd.fx("knock",-12,.914)
	if key==KEY_H:hint=7.5
	if key==KEY_F:tapping=not tapping
	if ev is InputEventMouseMotion and squeeze<.5 and not easy:
		pointer+=ev.relative*.00422*g.sens
		pointer=pointer.clamp(-LIMIT,LIMIT)

func preview(g):
	frame.matte.set_shader_parameter("mark",anchors[mini(2,spots)])
	frame.matte.set_shader_parameter("peeled",edges)
	frame.matte.set_shader_parameter("trace",clampf(visible_for,0.,1.))
	frame.matte.set_shader_parameter("daybreak",smoothstep(.0,1.,reveal))
	frame.parallax(aim,elapsed,not g.bob,crossing)
	frame.light(aim,elapsed,squeeze,clampf(reached*3.,.0,1.),.0)
	g.ui.lens.set_shader_parameter("blink",squeeze)

func step(g,dt):
	elapsed+=dt
	if mode=="sheet":
		move_eraser(g,dt)
		return
	# The count continues after the first eight beats. No time limit, no miss.
	hint=maxf(.0,hint-dt)
	recite-=dt
	if recite<=.0 and spots<CUTS:
		bar=strikes%8+1
		strikes+=1
		recite=.634
		g.snd.fx("tick",-25 if bar not in [1,5] else -18,.634+.043*bar,frame.MIDDLE)
		if bar in [1,5]:
			g.snd.fx("note",-26,[.944,1.121,1.26,1.414][(strikes>>2)%4],frame.MIDDLE)
	for i in spots:edges[i]=minf(1.,edges[i]+dt*1.846)
	if spots==CUTS:
		reveal=minf(1.,reveal+dt*.627)
		crossing+=dt
		if crossing>=2.615 and crossing-dt<2.615:g.snd.fx("flick",-12,.712,frame.MIDDLE+Vector3(1.2,0.,0))
		g.eye.fov=lerpf(30.,26.3,smoothstep(.0,1.,reveal))
		preview(g)
		frame.strap.position.y-=.111*reveal
		return
	timeout+=dt
	# Space or the right button can be held. F toggles the same action.
	var close=use_key or shut_button or tapping
	if easy:close=timeout<.58
	squeeze=move_toward(squeeze,1. if close else .0,dt*4.642)
	if squeeze>.68:
		if not study:g.snd.fx("paper",-21,.661)
		study=true
		seen=true
		hold+=dt
		visible_for=1.051
	else:
		if study:
			g.snd.fx("flick",-19,.696)
			study=false
		visible_for=maxf(.0,visible_for-dt)
	var at=anchors[spots]
	if squeeze<.5:
		var h=float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		var v=float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		pointer=(pointer+dt*Vector2(h*2.46,v*1.57)).clamp(-LIMIT,LIMIT)
		if easy:pointer=pointer.move_toward(at,dt*4.27)
		aim=aim.lerp(pointer,1.-exp(-dt*15.681))
	var gap=aim.distance_to(at)
	if seen and squeeze<.36 and gap<.233:
		reached+=dt
		if reached>=.243:
			spots+=1
			g.snd.fx("note",-10,[.89,1.189,1.333][spots-1],frame.MIDDLE+Vector3(at.x,-at.y,0))
			g.snd.fx("flick",-12,1.077)
			if spots==CUTS:g.snd.fx("chime",-17,1.39)
			reached=.0
			hold=.0
			timeout=.0
			visible_for=.0
			study=false
			seen=false
			tapping=false
			hint=3.
			if spots==CUTS:
				g.read["sunspot"]=true
				g.saves.remember_walk(g)
	else:reached=maxf(.0,reached-dt*2.5)
	preview(g)

func move_eraser(g,dt):
	if paste:
		spent+=dt
		frame.unseen.visible=spent>.44
		frame.eraser.position=frame.eraser.position.lerp(Vector3(.064,.027,.088),1.-exp(-dt*5.))
		if spent>1.61:finish(g,true)
		return
	dry+=dt
	var working=(use_key or pressed) and elapsed>.34
	if working:
		var take=minf(amount,dt*.57)
		var growth=dt*.439+take
		rubbed=minf(1.,rubbed+growth)
		amount-=take
		var desired=Vector2(-.022-.037*rubbed+.017*sin(rubbed*51.4),-.026-.011*cos(rubbed*42.7))
		handle=handle.lerp(desired,1.-exp(-dt*11.6))
		if dry>.17:
			g.snd.fx("pencil",-14,.79+.461*abs(cos(rubbed*16.4)))
			dry=.0
		# The red paper sleeve never rests quite flat on the clip.
		frame.eraser.rotation.y=-.512+.146*sin(rubbed*34.9)
		tempo=mini(32,int(rubbed*32.))
		for j in tempo:
			var bit=frame.rubber[j]
			bit.show()
			bit.position=Vector3(-.039+sin(j*1.39)*.042,.0273,-.027+sin(j*2.398)*.015)
			bit.position.x-=.025*(rubbed-j/32.)
		if rubbed>=.999:
			paste=true
			pressed=false
			use_key=false
			g.snd.fx("paper",-15,.681)
	else:handle=handle.lerp(Vector2(.071,.081),1.-exp(-dt*9.1))
	frame.eraser.position=Vector3(handle.x,.0271,handle.y)
	for j in 2:
		var fade=clampf(rubbed*1.682-.568*(1-j),.0,1.)
		frame.notes[j].modulate=Color("363931").lerp(Color("d7cfb5"),fade)
		frame.notes[j].visible=fade<.934

func finish(g,deliver):
	g.ui.game=null
	g.ui.dot=true
	g.focusing=false
	g.player.transform=old[0]
	g.eye.transform=old[1]
	g.eye.fov=old[2]
	g.player.velocity=Vector3.ZERO
	g.ui.lens.set_shader_parameter("blink",.0)
	g.ui.action=""
	var action=mode
	mode=""
	cancel_press()
	if action=="sheet":
		frame.eraser.position=Vector3(.073,.027,.11)
		frame.eraser.rotation.y=-.413
		if deliver:
			g.sunny.collect(g,paste)
		else:
			g.read.erase("blink")
			frame.reset_paper(true)
			for mark in frame.notes:mark.modulate=Color("373836")
			g.ui.tip("表还在讲台上。",3.)
			g.update_target()
		return
	frame.put_down()
	if deliver:g.sunny.from_yard(g,crossing>2.48)
	else:
		g.ui.tip("她把表扣在桌上。",3.)
		g.update_target()

func draw(ui):
	var c=ui.size*.5
	var x=c.x
	var y=ui.size.y
	ui.draw_texture_rect(ui.grad,Rect2(.0,y-168.,ui.size.x,168.),false)
	if mode=="sheet":
		if paste:
			ui.say("下面还有三个字。",Vector2(x,y-66),27,ui.white,1,true)
			return
		ui.say("远然      ·      这不是我的字。",Vector2(x,y-99),23,ui.amber,1,true)
		ui.say("按住左键或空格   擦去名字       E   就这么交       C   先放下",Vector2(x,y-44),21,ui.white)
		return
	if spots==CUTS:
		var k=clampf((reveal-.41)*2.194,.0,1.)
		ui.say("小满把表蒙子往上又推了一点。" if crossing<3.2 else "再眨一下眼，燕子已经飞到电线上去了。",Vector2(x,y-83),25,Color(ui.white,k),1,true)
		ui.say("E     放下手表",Vector2(x,y-37),21,Color(ui.amber,k))
		return
	var words="闭眼记住燕子在哪儿，睁眼拿光斑去接。"
	if squeeze>.62:words="一、二、三、四。松开，再找它。"
	elif easy:words="小满握住表带，领我走了一遍。"
	elif seen:words="拿光斑去接。再闭眼，燕子还在原处。"
	elif spots>0:words="再闭一次眼。" if spots==1 else "还有一只。"
	if hint>0. or timeout>7. or squeeze>.62 or easy or seen:
		ui.say(words,Vector2(x,y-89),25,ui.white,1,true)
	var keys="E  小满帮忙        C  离开"
	if not easy:
		keys="鼠标或方向键   移光      "+("F   睁眼" if tapping else "按住空格   闭眼") + "      "+keys
	ui.say(keys,Vector2(x,y-38),19,ui.white)
	var k0=clampf(1.-recite/.634,.0,1.)
	var col=Color(ui.amber,.8)
	ui.draw_set_transform(Vector2(.0,108.),PI,Vector2.ONE)
	ui.draw_texture_rect(ui.grad,Rect2(-ui.size.x,.0,ui.size.x,108.),false,Color(1.,1.,1.,.61))
	ui.draw_set_transform(Vector2.ZERO)
	for i in range(8):
		var p=Vector2(x-114.+i*33.,51.)
		var a=.413 if i>=bar else 1.
		if bar==i+1:
			ui.draw_arc(p,14.+k0*4.,.087,6.14,27,Color(col,.827-k0*.58),1.47,true)
		ui.say("一二三四五六七八"[i],p+Vector2(0,7),20,Color(ui.white,a),1,true)
