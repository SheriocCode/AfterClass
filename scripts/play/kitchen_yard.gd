extends RefCounted
# At the press the handle, dough, strands and drying pole move in one
# direction together. At the well the player looks into the actual basin.
const Land=preload("res://scripts/world/mill_yard.gd")
const P=Land.ORIGIN
const C=Color("faedcf")
const LIGHT=Color("f7d691")
const PEARL=Color("cee4da")
const SPOTS=[Vector2(-.124,-.037),Vector2(.073,.104),Vector2(.117,-.098)]
const TAGS=["楼下","远家","东屋"]
var yard
var pose=[]
var state=""
var mouse=false
var prev=Vector2.ZERO
var centre=Vector2.ZERO
var turn=.0
var held=0
var count=0
var feed=.0
var beat=-1
var last_sound=-.31
var age=.0
var message=""
var hint=.0
var assist=false
var pressed={}
var aim=Vector2.ZERO
var spoon=Vector2.ZERO
var shrimp=Vector2.ZERO
var calm=.0
var moved=.0
var dart=0
var settle=.0
var swirl=.0
var wait=.0
var screen=Vector2.ZERO

func begin(g,id):
	yard=g.north.land.mill
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	state=id
	age=.0
	turn=-.584
	held=0
	feed=.0
	beat=-1
	last_sound=-.31
	count=int(g.read.get("mill_sets",0))
	mouse=false
	assist=false
	hint=.0
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	if id=="wind":
		g.hold_view(P+Vector3(8.832,1.465,-6.654)-Vector3.UP*1.58,P+Land.HANDLE+Vector3(-.036,-.004,.097),42.)
		yard.turn(turn,count,.0)
	else:
		spoon=Vector2(.127,-.031)
		aim=spoon
		dart=0
		moved=.0
		swirl=.0
		wait=.0
		settle=.0
		calm=.0
		shrimp=SPOTS[0]
		g.hold_view(P+Land.WATER+Vector3(0,.714,.298)-Vector3.UP*1.58,P+Land.WATER+Vector3(0,.048,.045),51.)
		yard.parts.GlassShrimp.show()
		rings(shrimp)
		water()
	resize(g)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func resize(g):
	screen=g.ui.size
	centre=g.eye.unproject_position(P+(Land.HANDLE+Vector3(0,0,.38) if state=="wind" else Land.WATER))

func cancel_press():
	held=0
	mouse=false
	pressed.clear()
	assist=false

func finish(g,keep):
	var mill=state=="wind"
	if not keep:
		g.read.erase("mill_press" if mill else "mill_pool")
		g.timeline=[]
	yard.rest(g.read)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	state=""
	pose.clear()
	cancel_press()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func say(text,sec=2.3):
	message=text
	hint=sec

func rotate(g,add):
	var before=feed
	feed=clampf(feed+add/(TAU*1.31),.0,1.)
	turn+=(feed-before)*TAU*1.31
	if before!=feed and floori(turn*1.39)!=beat and age-last_sound>.067:
		beat=floori(turn*1.39)
		var speed=clampf(.147/maxf(.067,age-last_sound),.65,1.35)
		last_sound=age
		g.snd.fx("roller",-17.47,(.969+.033*float(posmod(beat,4)))*speed*(.826 if add<.0 else 1.))
	if feed>=1. and before<1.:say("到底了。搭上去，还是往回收一点儿？",1.9)
	yard.turn(turn,count,feed)

func hang(g):
	if feed<.43:
		say("再放长点儿，够不着竹竿。",1.38)
		return
	var short_one=feed<.736
	g.snd.fx("paper",-17.,.866+.076*count)
	if short_one:g.read["mill_fold"]=true
	count+=1
	g.read["mill_sets"]=count
	yard.turn(turn,count,.0)
	feed=.0
	cancel_press()
	if count==3:
		if g.read.has("mill_fold"):g.timeline.push_front("陈小满|那根短的，我拿筷子替你挑上去了。")
		finish(g,true)
	else:
		say("隔着半条巷子，听见有人喊，楼下的面好了。" if count==1 else "小满把第二把挂在中间。牌子上写着咱家的姓。",2.86)

func flat(g,pixel):
	var normal=g.eye.project_ray_normal(pixel)
	var eye=g.eye.project_ray_origin(pixel)-(P+Land.WATER)
	var m=eye-normal*eye.y/minf(normal.y,-.01)
	return Vector2(m.x,m.z).limit_length(.177)

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		finish(g,false)
		return
	var ok=k in [KEY_E,KEY_SPACE,KEY_ENTER]
	if state=="wind":
		if k==KEY_F:
			rotate(g,TAU*1.389)
			hang(g)
			return
		if ok:
			hang(g)
			return
		if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
			held=-1 if k in [KEY_A,KEY_LEFT] else 1
			rotate(g,.263*held)
		if e is InputEventKey and not e.pressed and e.keycode in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:held=0
		if click:
			if feed>=.43 and (e.position.y>screen.y*.728 or e.position.distance_to(centre)<screen.y*.073):
				hang(g)
				return
			prev=e.position-centre
			mouse=true
		if e is InputEventMouseButton:
			if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:mouse=false
			if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
				rotate(g,.618 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -.618)
		if mouse and e is InputEventMouseMotion:
			var v=e.position-centre
			if minf(v.length(),prev.length())>screen.y*.027:
				rotate(g,clampf(prev.angle_to(v),-.899,.899))
			prev=v
		return
	if state=="seen":
		if click or ok or k==KEY_F:finish(g,true)
		return
	if k==KEY_F:
		assist=true
		aim=shrimp
		say("小满    我把勺子挨过去。你替我瞧着。",1.632)
		return
	if e is InputEventKey and e.keycode in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		if k!=0:
			pressed[k]=true
			assist=false
			aim=(aim+axis()*.011).limit_length(.177)
		else:pressed.erase(e.keycode)
	if click or (e is InputEventMouseMotion and not assist):
		aim=flat(g,e.position)
		assist=false
	if ok and calm<.74:say("把勺子停在小虾旁边，等它自己游过来。")

func axis():
	return Vector2(int(pressed.has(KEY_D) or pressed.has(KEY_RIGHT))-int(pressed.has(KEY_A) or pressed.has(KEY_LEFT)),int(pressed.has(KEY_S) or pressed.has(KEY_DOWN))-int(pressed.has(KEY_W) or pressed.has(KEY_UP))).normalized()

func rings(at):
	swirl=.81
	yard.parts.Rings.position=Land.WATER+Vector3(at.x,.006,at.y)

func water():
	var bowl=yard.parts
	bowl.SlottedSpoon.position=Land.WATER+Vector3(spoon.x,.003,spoon.y)
	bowl.SlottedSpoon.rotation.y=.293*spoon.x/.156
	bowl.GlassShrimp.position=Land.WATER+Vector3(shrimp.x,.014,shrimp.y)
	bowl.GlassShrimp.rotation.y=.923*sin(age*3.63)+dart
	bowl.Rings.visible=swirl>.0
	bowl.Rings.scale=Vector3.ONE*maxf(.045,(.817-swirl)*1.011)

func skim(g,dt):
	swirl=maxf(.0,swirl-dt)
	wait=maxf(.0,wait-dt)
	if state=="seen":
		shrimp=spoon+Vector2(.011*sin(age*4.76),.006*cos(age*2.7))
		water()
		return
	if assist:aim=shrimp
	elif pressed:aim=(aim+axis()*dt*.149).limit_length(.177)
	var old=spoon
	spoon=spoon.move_toward(aim,dt*(.193 if assist else .407))
	var speed=old.distance_to(spoon)/maxf(.0001,dt)
	var near=shrimp.distance_to(spoon)<.081
	if speed>.32 and near and dart<2 and wait<=.0 and not assist:
		rings(shrimp)
		dart+=1
		g.snd.fx("crockdrop",-23.,1.473)
		say("扑棱一下，倒着弹到盆那头去了。",1.484)
		wait=.504
		calm=.0
		settle=.0
	var drift=Vector2(.016*sin(age*2.03),.019*cos(age*2.48))
	if speed<.079 and near and wait<=.0:
		calm+=dt
		settle=smoothstep(.0,1.026,calm)
		drift*=1.-settle
	else:calm=.0;settle=.0
	shrimp=shrimp.move_toward((SPOTS[dart]+drift).lerp(spoon,settle),dt*(.63 if wait>.0 else .129))
	if calm>=1.236:
		state="seen"
		hint=.0
		rings(spoon)
		g.snd.fx("crockdrop",-20.,.94)
		pressed.clear()
	elif swirl<=.0 and not near and wait<=.0 and moved>2.:
		rings(shrimp)
		moved=.0
	moved+=dt
	water()

func step(g,dt):
	age+=dt
	hint=maxf(.0,hint-dt)
	if screen!=g.ui.size:resize(g)
	if state=="wind":
		if held!=0:rotate(g,dt*held*4.83)
	else:skim(g,dt)

func draw(u):
	var d=u.press
	var h=u.size.y
	var w=u.size.x
	var warm=C
	var first=""
	var second=""
	var last=""
	if state=="wind":
		first="第%s绺     给%s"%[["一","二","三"][count],TAGS[count]]
		second="转顺了，等面垂下来。" if feed<.43 else ("接下这一小把，或是再摇长点儿。" if feed<.736 else "接住两头，送上竹竿。")
		last="按住 D 摇    A 回转    空格 接面    鼠标顺时针摇    F 搭把手    X 搁下"
		var tip=centre+Vector2(0,-.152*h)
		if age<4. and feed<.43 and not mouse:
			u.draw_arc(centre,h*.16,-2.401,-.624,32,Color("f4db9eaf"),2.184,true)
			tip=centre+Vector2.from_angle(-.624)*h*.16
			u.draw_polyline(PackedVector2Array([tip+Vector2(-11,-1),tip,tip+Vector2(2,-11)]),LIGHT,2.77,true)
		warm=LIGHT
	else:
		first="看见了" if state=="seen" else "井水里的逗号"
		second="须子慢慢地打开了。" if state=="seen" else ("在这儿。别动。" if calm>.042 else "看水纹。把勺子挪到旁边，停一停。")
		last="空格 或 点一下    喊人来看" if state=="seen" else "鼠标 或 方向键 移勺    F 请小满来    X 拿开"
		warm=PEARL
	u.draw_texture_rect(u.grad,Rect2(0,h-214.,w,215.),false,Color(1.,1.,1.,.97))
	d.print_ink(u,first,Vector2(w*.5,h-124),30 if u.large else 28,warm,d.hand,1,3,w*.88)
	d.print_ink(u,message if hint>.0 else second,Vector2(w*.5,h-79),27 if u.large else 24,C,d.hand,1,3,w*.963)
	d.print_ink(u,last,Vector2(w*.5,h-36),20 if u.large else 19,Color("e1e1cd"),d.hand,1,3,w*.952)
