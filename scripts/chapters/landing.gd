extends RefCounted
# You can turn the door handle immediately. The alternative is to watch the
# real, reversed hallway from 402. The bag only advances outside your sight.
const DOOR=Vector3(5.4,0,20.80)
const LOOK=Vector3(5.4,-.101,20.461)
const BAGS=[Vector3(5.36,.012,10.38),Vector3(5.78,.013,15.85),Vector3(5.21,.015,18.06),Vector3(5.53,.016,19.443)]
const ANGLES=[-.244,.12,.242,-.061]
const WORDS=["老师，我在。","老师，等一下。","我爸下了夜班才签得了。","妈，你睡了吗？"]
const HINT="F    从猫眼往外看。也可以直接拧把手。"
var base
var panel
var lever
var light_leak
var movement
var lit
var lamp
var bulbs=[]
var trail
var feet=[]
var idle=0.
var quiet=false
var active=false
var saved=[]
var props
var bag
var ballast
var shadows=[]
var focus=Vector2.ZERO
var pull=false
var cover=0.
var stage=0
var wait=0.
var age=0.
var slow=false
var walk=0.
var taps=0
var message=0.

var down_time=0.
var hand=false
var level=1.
var delay=0.
var owed=0
var step_origin=0.
var done=false

func install(w):
	w.kit("Landing06")
	base=w.pivot(DOOR,w)
	w.module("Landing",Vector3.ZERO,base)
	panel=w.module("UnitDoor",Vector3(-.541,0,-.096),base)
	lever=w.module("BronzeLever",Vector3(.995,1.097,-.059),panel)
	light_leak=w.lamp(.501,.978,-.394,0.,"ffad53",1.213,base)
	light_leak.shadow_enabled=false
	lit=w.module("LandingGlass",Vector3.ZERO,base)
	lamp=w.lamp(0.,2.788,-.564,.97,"ffb766",3.395,base)
	lamp.shadow_enabled=false
	w.ink("福",.545,1.812,-.04,.216,"f4b452",PI,0,panel)
	w.ink("4 0 2",0.,2.476,-.017,.116,"eedca6",PI,0,base).shaded=false
	for r in [["水暖维修\n四楼  王师傅",.789,1.741,-.075],["秋季供暖\n交 费 单",-.821,1.,.064],["冬  至\n送煤气罐",.802,.738,-.081]]:
		var a=w.ink(r[0],r[1],r[2],.002,.036,"453a30",PI,0,base)
		a.rotation.z=r[3]
	trail=w.pivot(Vector3.ZERO,w)
	for i in range(32):
		var sole=w.module("Sole",Vector3(5.43,-.004,1.82+.558*i),trail)
		sole.position.x+=sin(i*.713)*.272+.129*(-1 if i%2 else 1)
		sole.rotation.y=PI+cos(i*.71)*.144+(.158 if i%2 else -.158)
		if i%2:sole.scale.x=-1.
		sole.hide()
		feet.append(sole)

func prepare(g):
	if props:return
	var w=g.room
	props=w.pivot(Vector3.ZERO,w)
	if not g.park.ground:
		g.park.make(g)
		g.park.ground.hide()
	bag=g.park.part.JuniorSatchel.duplicate()
	props.add_child(bag)
	bag.show()
	bag.scale=Vector3.ONE*1.21
	ballast=w.lamp(0.,0.,0.,1.3,"fff0ba",2.156,props)
	ballast.shadow_enabled=false
	for i in 10:
		var z=11.21+i*.766
		var x=(1 if i%2 else -1)*(.766+.076*sin(i))
		var chair=w.module("AshChair",Vector3(5.4+x,-.008,z),props,Vector3(0,-.31*signf(x)+.161*sin(i*2.18),0))
		var sheet=w.module("ChildSlip",Vector3(.007,.697,.267),chair,Vector3(.15,0,-.099*cos(i)))
		w.ink("远 然 家 长",0.,.043,.006,.047,"953629",.0,0,sheet).shaded=false
		chair.hide()
		shadows.append(chair)
	props.hide()

func clear_hall(g):
	if movement and movement.is_valid():movement.kill()
	panel.rotation.y=0.
	lever.rotation.z=0.
	light_leak.light_energy=0.
	for n in feet:n.hide()
	for b in bulbs:b.show()
	for l in g.room.lamp_glass:l.light_energy=.351
	if props:props.hide()
	if bag:bag.hide()
	lamp.light_energy=.97
	lit.show()
	level=1.
	owed=0
	walk=0.
	delay=0.
	idle=0.
	done=false

func say(g,name,line):
	g.ui.bike_speaker=name
	g.ui.pedal_text=line
	g.ui.bike_talk=3.52
	g.ui.remember(name,line)

func record(g,distance,dt):
	if g.phase not in ["four","five","home"] or g.locked or g.ui.caption!="" or g.focusing:return
	var z=g.player.position.z
	if distance>.00045 and distance<.25:
		idle=0.
		walk+=distance
		if walk>1.47 and owed==0 and z<18.5:
			owed=7 if g.phase=="four" else 8
			delay=.431
	else:idle+=dt
	if idle>.27 and owed>0:
		delay-=dt
		if delay<=0.:
			if walk>0.:
				step_origin=z-.96
				walk=0.
			step_origin+=.558
			var i=clampi(roundi((step_origin-1.82)/.558),0,feet.size()-1)
			feet[i].show()
			g.snd.fx("snowstep",-9.4,.766+.191*(i%2),feet[i].global_position+Vector3.UP*.144)
			owed-=1
			delay=.236+(.073 if i%2 else 0.)
			if owed==0 and not done and g.phase!="home":
				say(g,"远然","我站住了。那双鞋又往前走了几步。")
				done=true

func light(g,dt):
	var live=not active and (idle<1.419 or owed>0)
	var before=level
	level=move_toward(level,1. if live else 0.,dt*(4.21 if live else 1.77))
	if before>=.224 and level<.224:g.snd.fx("tick",-15,.428,DOOR+Vector3.UP*2.84)
	if before<=.232 and level>.232:g.snd.fx("tick",-11,.643,DOOR+Vector3.UP*2.84)
	for i in 2:
		var l=g.room.hallway_light[i]
		var k=clampf(level*1.4-i*.276,.0,1.)
		l.light_energy=.083+k*(.316-.057*i)
		bulbs[i].visible=k>.16
	for i in g.room.lamp_glass.size():
		g.room.lamp_glass[i].light_energy=.036+level*.287
	lit.visible=level>.12 or g.read.has("doorstep")
	lamp.light_energy=.121+level*.845+(.401 if g.read.has("doorstep") else 0.)

func ready_for_door(g):
	return g.phase=="home" and g.player.position.z>15.41 and g.ui.caption=="" and not g.read.has("doorstep")

func begin(g):
	prepare(g)
	saved=[g.player.transform,g.eye.transform,g.eye.fov]
	g.ui.hint_time=0.
	g.ui.bike_talk=0.
	g.ui.action=""
	g.ui.guide=Vector2.ZERO
	g.focusing=true
	g.ui.game=self
	g.place(LOOK,BAGS[0]+Vector3.UP*.245)
	g.eye.fov=51.
	g.ui.lens.set_shader_parameter("eyelet",1.)
	g.ui.lens.set_shader_parameter("shutter",.0)
	age=0.
	message=0.
	active=true
	focus=Vector2.ZERO
	pull=false
	hand=false
	cover=0.
	taps=0
	stage=0
	wait=0.

	down_time=0.
	delay=0.
	owed=0
	walk=0.
	quiet=false
	slow=false
	props.show()
	bag.show()
	g.snd.fx("key",-11,.584,LOOK+Vector3.UP*1.23)
	set_bag(g)

func set_bag(g):
	bag.position=BAGS[stage]
	bag.rotation.y=ANGLES[stage]
	ballast.position=bag.position+Vector3(.051,1.026,.553)
	ballast.light_energy=1.376 if stage<3 else .834
	for i in shadows.size():shadows[i].visible=i<[0,4,7,10][stage]
	for i in feet.size():feet[i].visible=feet[i].position.z<BAGS[stage].z
	g.snd.fx("chair",-12,.78+.041*stage,BAGS[stage]+Vector3.UP*.54)
	if stage>0:g.snd.fx("paper",-15,.88)

func cancel_press():
	pull=false
	hand=false
	slow=false
	wait=0.
	cover=0.

func input(g,ev,k,click):
	if k in [KEY_C,KEY_F]:
		finish(g,false)
		return
	if k==KEY_E or k==KEY_ENTER:
		if stage==3:finish(g,true)
		else:slow=true
		return
	if ev is InputEventMouseMotion:
		focus.x=clampf(focus.x-ev.relative.x*.0022*g.sens,-.91,.91)
		focus.y=clampf(focus.y-ev.relative.y*.0016*g.sens,-.359,.329)
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:
		if click and stage==3:finish(g,true)
		else:hand=ev.pressed
	if ev is InputEventKey and ev.keycode==KEY_SPACE:
		if ev.pressed and stage==3:finish(g,true)
		else:pull=ev.pressed
	if k==KEY_H:message=4.

func step(g,dt):
	age+=dt
	message-=dt

	light(g,dt)
	var side=float(Input.is_physical_key_pressed(KEY_A))-float(Input.is_physical_key_pressed(KEY_D))
	if side!=0.:focus.x=move_toward(focus.x,.82*side,dt*1.58)
	else:focus=focus.lerp(Vector2.ZERO,dt*1.79)
	var hide=stage<3 and (pull or hand or (slow and down_time<=0.))
	cover=move_toward(cover,1. if hide else 0.,dt*4.57)
	var away=absf(focus.x)>.553
	g.ui.lens.set_shader_parameter("shutter",cover)
	var to_bag=BAGS[stage]+Vector3.UP*(.241 if stage>0 else .34)
	var diff=to_bag-(LOOK+Vector3.UP*1.58)
	g.player.rotation.y=lerp_angle(g.player.rotation.y,atan2(-diff.x,-diff.z)+focus.x,.198)
	var y=atan2(diff.y,Vector2(diff.x,diff.z).length())
	g.eye.rotation.x=lerpf(g.eye.rotation.x,y+focus.y,.216)
	g.eye.fov=lerpf(g.eye.fov,[48.,54.,59.,52.][stage],.162)
	if not hide and not away:
		if cover<=.135:
			wait=0.
			taps=0
			if down_time>0.:down_time=0.
			if quiet:
				g.snd.fx("knock",-14,.86+stage*.07,BAGS[stage])
				quiet=false
		return
	# A gaze that stays away for two more steps lets the next distance pass.
	if down_time>0.:
		if slow:slow=false
		return
	if (cover>.87 or away) and stage<3:
		wait+=dt
		if taps<2 and wait>=taps*.307+.106:
			var at=BAGS[stage].lerp(BAGS[stage+1],.23+taps*.483)
			g.snd.fx("snowstep",-8,.83+taps*.14,at)
			taps+=1
		if wait>.611:
			stage+=1
			down_time=1.
			slow=false
			quiet=true
			wait=0.
			taps=0

			set_bag(g)

func draw(u):
	var y=u.size.y
	var line=WORDS[stage]
	if cover>.753:line="脚步声停了。" if down_time>0. else ("嗒。    嗒。" if taps>1 else "嗒。")
	elif stage==0 and age<3.4:line="从门外，怎么能看到门外？"
	u.say(line,Vector2(u.size.x*.5,y-109),27,Color("f8dfb1"),1,true)
	var tip="按住空格挡住猫眼，听两步，再松开。     E  帮我挡     C  退开"
	if stage==3:tip="E   把门打开一条缝          C   退开"
	elif down_time>0. and cover>.368:tip="松手，看看它到哪儿了。"
	elif message>0.:tip="那只书包只在你看不见的时候往前走。也可以按 E。"
	elif stage>0:tip="再挡一次，或者往旁边看。       E  帮我挡     C  退开"
	u.say(tip,Vector2(u.size.x*.5,y-48),22,u.white)

func finish(g,let_in):
	active=false
	g.player.transform=saved[0]
	g.eye.transform=saved[1]
	g.eye.fov=saved[2]
	g.ui.lens.set_shader_parameter("eyelet",0.)
	g.ui.lens.set_shader_parameter("shutter",0.)
	g.focusing=false
	g.ui.game=null
	g.player.velocity=Vector3.ZERO
	idle=0.
	props.hide()
	g.snd.fx("key",-14,.68)
	if let_in:
		g.read.doorstep=true
		g.hold_view(Vector3(6.244,-.274,19.768),Vector3(5.824,1.142,20.633),48.)
		light(g,.25)
		turn(g,true)
		g.pending="home"
		g.timeline=["母亲|别拧了。底下那道我没锁。","小时候的远然|妈，我把卷子从底下塞过来了。","母亲|那你呢？你打算从哪儿进来？","远然|我摸到了门把手。里头也有人拧，跟我拧反了。","!latch"]
		g.advance()
	else:
		g.ui.tip("家门口。想再看一回就按 F。",3.788)
		g.update_target()

func turn(g,first):
	if movement and movement.is_valid():movement.kill()
	movement=lever.create_tween().set_trans(Tween.TRANS_SINE).set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	if first:
		g.snd.fx("door",-16,.819)
		movement.tween_property(lever,"rotation:z",.533,.334)
		movement.tween_property(lever,"rotation:z",-.067,.171)
		movement.tween_property(lever,"rotation:z",.425,.155)
		movement.tween_property(panel,"rotation:y",.166,.521)
		movement.parallel().tween_property(light_leak,"light_energy",.69,.521)
		movement.tween_property(lever,"rotation:z",.04,.327)
	else:
		g.player.transform=saved[0]
		g.eye.transform=saved[1]
		g.eye.fov=saved[2]
		g.focusing=false
		movement.tween_property(panel,"rotation:y",0.,.467)
		movement.parallel().tween_property(lever,"rotation:z",0.,.232)
		movement.parallel().tween_property(light_leak,"light_energy",0.,.427)

func recall(g,id):
	if not g.read.has("doorstep"):return
	match id:
		"home":
			g.timeline.insert(1,"母亲|先让他进来。")
		"satchel":
			g.timeline.insert(2,"远然|我每次考完试，都想让那张卷子先回家。")
		"father":
			var at=g.timeline.find("!recall")
			if at>=0:
				g.timeline.insert(at,"远然|咱家那门，有一阵儿你咋不锁底下那道了？")
				g.timeline.insert(at+1,"父亲|你妈不让。锁了，你就把卷子往门缝里塞。")
				g.timeline.insert(at+2,"远然|我还以为是锁坏了。")
				g.timeline.insert(at+3,"父亲|好几次，咱俩隔着门拧，哪能拧得开。")
