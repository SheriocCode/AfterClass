extends RefCounted
# A Friday-night show for three room-mates. The fish pushes a paper skiff.
# Steering is continuous. Light or darkness changes the play, never a score.
var on=false
var fish=Vector2.ZERO
var boat=Vector2.ZERO
var flow=Vector2.ZERO
var aim=Vector2.ZERO
var flick=0.
var dark=0.
var beam=0.
var angle=0.
var ally=0.
var facing=1.
var lightning=0.
var inspection=0.
var arrived=false
var uncovered=false
var port=""
var waves=[]
var held=false
var timer=0.
var chosen=""
var act=0
var curtain=0.
var assist=false
var caught=0.
var old
var help=0.
var enough=false
var times=0
var warning=false
const START=Vector2(151,485)
const LAUNCH=Vector2(297,458)
const BANK={"home":Vector2(982,359),"bridge":Vector2(1041,570)}

func begin(g):
	old=[g.player.transform,g.eye.transform,g.eye.fov]
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=0.
	g.ui.date_time=0.
	g.ui.guide=Vector2.ZERO
	g.ui.bike_talk=0.
	g.dorm.kettle.visible=not g.dorm.carried
	g.hold_view(g.dorm.HERE+Vector3(.358,.107,.216),g.dorm.HERE+Vector3(.371,1.56,-2.82),33.9)
	g.player.velocity=Vector3.ZERO
	on=true
	aim=START
	fish=START
	boat=LAUNCH
	flow=Vector2.ZERO
	flick=.0
	dark=.0
	beam=.0
	angle=.0
	ally=.0
	facing=1.
	lightning=0.
	inspection=0.
	arrived=false
	uncovered=false
	held=false
	port=""
	waves=[]
	timer=.0
	chosen=""
	act=0
	curtain=.0
	assist=false
	caught=0.
	help=5.4
	times=0
	enough=false
	warning=false
	g.snd.fx("key",-14,.863)
	g.dorm.refresh(g)

func cancel_press():
	held=false

func move_to(p):
	aim.x=clampf(p.x,73.,1110.)
	aim.y=clampf(p.y,310.,661.)
	assist=false

func input(g,ev,k,click):
	if k==KEY_C:
		finish(g,arrived)
		return
	if k==KEY_H:
		help=6.4
		return
	if arrived:
		if (k in [KEY_E,KEY_ENTER,KEY_SPACE] or click) and curtain>.38:finish(g,true)
		return
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT:held=ev.pressed
	if ev is InputEventKey and ev.keycode==KEY_F:held=ev.pressed
	if act==1:return
	if ev is InputEventMouseMotion and ev.relative.length()>1.:
		move_to(aim+ev.relative*1.238)
	if click or k==KEY_SPACE:
		assist=false
		kick(g)
	if k in [KEY_E,KEY_ENTER]:
		assist=not assist
		if assist:
			chosen="bridge" if aim.y>516. else "home"
			facing=1.
	if k in [KEY_1,KEY_2]:
		assist=true
		chosen="home" if k==KEY_1 else "bridge"

func kick(g):
	if flick>.278:return
	flick=1.
	times+=1
	waves.append([fish+Vector2(facing*37.,7.),0.])
	var offset=boat-fish
	g.snd.fx("paddle",-19,1.48 if offset.length()>233 else .996)
	# The pressure wave goes sideways and away from the tail. It loses force
	# quickly outside the range of a single long piece of card.
	var power=clampf((291.-offset.length())/109.,0.,1.)
	var dir=Vector2(1.,clampf(offset.y/82.,-1.04,1.04)).normalized()
	flow+=dir*power*343.
	flow=flow.limit_length(421.)
	if power<.11:help=4.3
	else:
		help=minf(help,1.536)
		enough=true
		g.snd.fx("paper",-22,1.18)
	if offset.x< -87.:flow.x*=.347

func slosh(g,dt):
	var d=Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	if d.length()>.0:move_to(aim+d.normalized()*dt*349.)
	if assist:
		var desired=clampf(boat.y-BANK[chosen].y,-64.,64.)
		aim=boat+Vector2(-103.,desired)
		if (fish-aim).length()<59. and flow.length()<145.:kick(g)
	if absf(aim.x-fish.x)>5.1:facing=signf(aim.x-fish.x)
	fish=fish.lerp(aim,1.-exp(-dt*11.3))
	flow*=exp(-dt*1.821)
	boat+=flow*dt
	if not assist:boat.x=maxf(LAUNCH.x-22.,boat.x-dt*6.7)
	boat.y=clampf(boat.y,321.,603.)
	angle=lerpf(angle,clampf(flow.y*.0008,-.231,.23),dt*5.3)
	if boat.x>568. and act==0:
		boat.x=568.
		flow=Vector2.ZERO
		act=1
		beam=0.
		curtain=0.
		held=false
		help=.0
		g.snd.fx("step",-9,.677,g.dorm.HERE+Vector3(.03,1.16,3.086))
		g.ui.remember("楼道里","三〇六，灯。")
		return
	if act==2:
		ally=move_toward(ally,1.,dt*.791)
		if boat.x>=970.:
			port="home" if boat.y<464. else "bridge"
			flow=Vector2.ZERO
			arrived=true
			act=3
			curtain=0.
			g.snd.fx("chime",-15,.795 if port=="home" else 1.193)

func check_light(g,dt):
	curtain+=dt
	beam=clampf((curtain-.85)/5.833,0.,1.)
	inspection=smoothstep(.24,.97,curtain)*(1.-smoothstep(6.26,7.17,curtain))
	dark=move_toward(dark,1. if held else 0.,dt*3.767)
	if curtain>1.38 and not warning:
		warning=true
		g.snd.fx("knock",-12,.787,g.dorm.HERE+Vector3(.19,1.436,3.466))
	if beam>.29 and beam<.746 and dark>.591:caught+=dt
	if beam>=.5 and not uncovered and dark<.51 and beam<.67:
		uncovered=true
		lightning=.038 if g.ui.dim_flash else .418
		g.snd.fx("pipe",-15,.551)
	g.ui.lens.set_shader_parameter("fright",inspection*(.568-.451*dark))
	g.dorm.sound.volume_db=-26.-10.*inspection
	if curtain>=7.21:
		act=2
		uncovered=caught<.88
		inspection=.0
		beam=0.
		held=false
		g.snd.fx("key",-17,.774)
		assist=false
		g.dorm.sound.volume_db=-26.
		help=4.93
		aim=boat-Vector2(103,0)
		fish=aim
		facing=1.

func step(g,dt):
	g.dorm.elapsed+=dt
	timer+=dt
	flick=move_toward(flick,0.,dt*2.86)
	lightning=move_toward(lightning,0.,dt*.86)
	help-=dt
	if act!=1:dark=move_toward(dark,0.,dt*1.81)
	for w in waves:w[1]+=dt*1.616
	while waves.size()>0 and waves.front()[1]>=1.:waves.pop_front()
	if arrived:
		curtain+=dt
		boat=boat.lerp(BANK[port],1.-exp(-dt*4.))
		fish=fish.lerp(boat-Vector2(88.,-27.),1.-exp(-dt*3.4))
		angle*=exp(-dt*5.1)
		if curtain>3.18:
			finish(g,true)
			return
	elif act==1:check_light(g,dt)
	else:slosh(g,dt)
	g.dorm.refresh(g)

func finish(g,complete):
	if not on:return
	g.ui.lens.set_shader_parameter("fright",0.)
	on=false
	g.dorm.sound.volume_db=-26.
	g.player.transform=old[0]
	g.eye.transform=old[1]
	g.eye.fov=old[2]
	g.ui.game=null
	g.dorm.kettle.visible=true
	g.focusing=false
	if complete:
		g.read["ferry_port"]=port
		g.read["ferry_hidden"]=not uncovered
		g.dorm.after=true
		if g.read.has("field_cup"):
			g.timeline+=["远然|我朝床单吹了一口气。","田昊|你干啥呢？","远然|让它靠岸。"]
		if uncovered:
			g.timeline+=["宿管阿姨|三〇六！接着放呀。","田昊|咱俩都没动。她跟隔壁宿舍站门外就快看完了。","宿管阿姨|手伸出来。","远然|她给我一块桔子糖。糖纸是蓝的。"]
		else:g.timeline+=["田昊|你关灯的时候，我看见底下游出来三条。","远然|就剪了一条。","田昊|那你再关一次。","远然|这回黑着，什么也没出来。"]
		if port=="home":
			g.timeline+=["田昊|我家在路口第二间。你送过了。","远然|那我倒一下。","田昊|不用。我爸听见这点儿动静，早出来接我了。"]
		else:
			g.timeline+=["田昊|怎么不回家，停桥底下了？","远然|等雨小点儿。","田昊|也行。咱俩上回在桥底下躲雨，还捡了半斤桃儿。"]
	else:
		g.read["film_paused"]=true
		g.timeline+=["田昊|留着灯，想放了再叫我。"]
	g.dorm.refresh(g)
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var h=u.size.y
	var line=""
	var small=""
	u.draw_texture_rect(u.grad,Rect2(0,h-172,u.size.x,172),false)
	if arrived:
		line="宿舍门口有人在拍手。" if uncovered else "田昊    「关了灯，怎么鱼还亮着？」"
	elif act==1:
		line="三〇六，灯。" if curtain<2.7 else ("嘘。" if held else "王杰    「她还在门口吗？」")
		small="按住右键或 F 遮住灯    ·    也可以让它亮着" if curtain<5.92 else ""
	elif act==2 and help>0.:
		line="田昊    「还放不放了？窗户亮着那家，还是桥底下？」"
		small="1  送到家门口      2  停在桥底下      也可以自己把船推过去"
	elif not enough or help>0.:
		line="田昊    「凑近点儿，拿尾巴扇它。」" if not enough else "田昊    「哎，动了！」"
		small="鼠标 / WASD  游动      左键 / 空格  摆尾      E  搭把手      C  先不演"
	else:
		small="摆尾推船      E  搭把手      H  再看操作      C  起身" if not assist else "田昊在帮忙。挪一挪鱼，自己接着来。"
	if line!="":d.print_ink(u,line,Vector2(x,h-83),28,u.white,d.hand,1,2)
	if small!="":d.print_ink(u,small,Vector2(x,h-32),23,Color("efd9b1"),d.hand,1,2)
