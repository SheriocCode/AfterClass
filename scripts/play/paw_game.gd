extends RefCounted
const Cat=preload("res://scripts/world/canteen_cat.gd")
const Gold=Color("f8d28d")
const Ivory=Color("f4efd9")
const Mint=Color("c9ded2")
const EYE=Vector3(4.177,-.467,-.889)
const LOOK=Vector3(4.156,.553,-.16)
const PLACE=["你代领","小满代领","本人签收"]
var cat
var dragging=false
var drag_start=.0
var aim_at=.0
var slide=.0
var choice=1
var tapped=.0
var elapsed=-1.
var stamped=-1
var size=Vector2.ZERO
var tip=""
var time_left=.0

func angle(g):
	var extent=g.eye.get_viewport().get_visible_rect().size
	if size==extent:return
	size=extent
	g.hold_view(EYE+g.meal.CENTER,LOOK+g.meal.CENTER,maxf(33.4,42.3/extent.aspect()))

func start(g,animal):
	cat=animal
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	g.ui.bike_talk=.0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.meal.remember(g,EYE,LOOK,33.4)
	size=Vector2.ZERO
	angle(g)
	choice=1
	slide=.0
	aim_at=Cat.PAW
	tapped=.0
	elapsed=-1.
	stamped=-1
	cancel_press()
	cat.rest=1.
	time_left=.0
	cat.roll(slide,-1,choice)
	g.snd.fx("paper",-14.,.791)

func cancel_press():
	dragging=false
	tapped=.0
	aim_at=Cat.PAW-Cat.PADS[choice]

func brief(s):
	tip=s
	time_left=1.65

func choose(g,i):
	var old=choice
	choice=clampi(i,0,2)
	aim_at=Cat.PAW-Cat.PADS[choice]
	if choice!=old:
		tapped=.0
		g.snd.fx("paper",-19.,1.25-.083*choice)

func knock(g,together):
	if dragging:return
	var second=tapped>.0 or together
	g.snd.fx("key",-16.,.781 if second else .871)
	cat.wake()
	if second:
		elapsed=.0
		tapped=.0
		time_left=.0
	else:tapped=1.81

func tick(g,dt):
	if elapsed>=.0:
		elapsed+=dt
		if elapsed>=.551 and stamped==-1:
			stamped=choice
			g.snd.fx("pencil",-9.,.603)
		cat.jump=sin(PI*clampf((elapsed-.161)/.39,.0,1.))+.69*sin(PI*clampf((elapsed-.814)/.538,.0,1.))
		cat.swat=smoothstep(.164,.539,elapsed)-smoothstep(.84,1.35,elapsed)
		cat.fish(sin(PI*clampf(elapsed/.362,.0,1.)))
		if elapsed>=1.287:aim_at=.0
	slide=lerpf(slide,aim_at,1.-exp(-18.*dt))
	if absf(slide-aim_at)<.0002:slide=aim_at
	cat.point=clampf((slide+Cat.PADS[choice]+.01)*2.3,-.482,.414)+.29*tapped
	cat.roll(slide,stamped,choice)
	cat.tick(g,dt)

func step(g,dt):
	angle(g)
	time_left-=dt
	if tapped>.0:
		tapped-=dt
		if tapped<=.0:brief("远然    它歪着头，等着下一声。")
	tick(g,dt)

func close(g,done):
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	cat.rest=.0
	cat.swat=.0
	cat.jump=.0
	cat.fish(.0)
	cat.roll(.0,stamped if done else -1)
	if done:g.read.paw_mark=stamped
	else:g.read.erase("calico")
	g.meal.put_back(g)
	g.snd.fx("paper",-15.,.701)
	g.timeline=g.magazine.reply(g,stamped if done else -1)
	g.advance()

func input(g,ev,key,click):
	if key==KEY_X:
		close(g,false)
		return
	if key in [KEY_Z,KEY_BACKSPACE] or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed):
		if elapsed>=.0:
			g.snd.fx("paper",-12.,1.263)
			brief("远然    李佳从底下又抽出一张。")
		cancel_press()
		stamped=-1
		elapsed=-1.
		cat.jump=.0
		cat.swat=.0
		cat.fish(.0)
		return
	var hit=key in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
	if elapsed>=.0:
		if elapsed>=1.493 and (hit or click):close(g,true)
		return
	if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_1,KEY_2,KEY_3,KEY_TAB]:
		dragging=false
		if key in [KEY_1,KEY_2,KEY_3]:choose(g,key-KEY_1)
		else:choose(g,posmod(choice+(-1 if key in [KEY_LEFT,KEY_A] else 1),3))
		return
	if hit or key==KEY_F:
		knock(g,key==KEY_F)
		return
	if not ev is InputEventMouse:return
	var local=cat.where(g,ev.position)
	if click:
		if absf(local.z-Cat.SLIP)<.078 and absf(local.x-slide)<.179:
			dragging=true
			drag_start=local.x-slide
			choose(g,roundi(drag_start/.104)+1)
		else:knock(g,false)
	elif dragging:
		if ev is InputEventMouseButton and not ev.pressed:
			dragging=false
			choose(g,choice)
		elif ev is InputEventMouseMotion and ev.relative.length()>.0:
			var to=clampf(local.x-drag_start,Cat.PAW-.104,Cat.PAW+.104)
			choose(g,1+roundi((Cat.PAW-to)/.104))
			aim_at=to

func draw(u):
	var who=Cat.SIGNERS[choice]
	var line="李佳    「"+who+"」领？挪到爪子底下，敲两下。"
	var keys="拖纸或 1 2 3 选名    空格或点纸外敲一下    F 连敲两下    X 收手"
	if elapsed>=.0:
		line="远然    它好像知道这是给它的。"
		keys="Z 换张纸    X 收手"
		if elapsed>=1.493:
			line="李佳    "+["收条给你啊。鱼还给它。","这爪印一会儿我给她送去。","行。猫这栏我给改成亲领。"][stamped]
			keys="E 收好    Z 换张纸再来    X 收手"
	elif tapped>.0:line="远然    右耳朵动了。再敲一下。"
	elif dragging:line="远然    "+PLACE[choice]+"。"
	elif time_left>.0:line=tip
	var bottom=minf(u.size.y*.169,120.)
	var x=u.size.x*.5
	var y=u.size.y
	var sz=clampi(int((u.size.x-54.)/(keys.length()*.81)),16,22 if u.large else 19)
	u.draw_texture_rect(u.grad,Rect2(0,y-bottom-26.,u.size.x,bottom+26.),false,Color(1.,1.,1.,.98))
	u.say(line,Vector2(x,y-bottom*.601),clampi(int(y*.038),20,30 if u.large else 26),Gold if tapped>.0 or stamped>=0 else Ivory,1,true)
	u.say(keys,Vector2(x,y-bottom*.214),sz,Mint)
