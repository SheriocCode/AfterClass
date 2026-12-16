extends RefCounted
# Lift the actual luggage off the planks. The cursor is projected from
# its resting place even as the player turns the object.
const PLACES=["oldfair","longstreet","backhill"]
const TITLE=["过会","镇上","后山"]
const NAME=["奶奶的红提篮","两封饼和一只兔子","爸爸的旧外套"]
const FOOT=Vector3(-2.31,.0,10.714)
const VIEW=Vector3(1.716,1.631,.042)
const CENTRE=Vector3(0.,.621,.0)
const RISE=[.216,.129,.129]
var old=[]
var parts=[]
var shadow=[]
var lifted=[]
var ground=[]
var turn=[]
var current=1
var time=.0
var face=""
var age=.0
var pressed=false
var host

func load_bench(w,supper,v):
	var stool=w.load_set("ParcelSeat08")
	supper.root.add_child(stool)
	stool.position=FOOT
	supper.block.append(v.wall(w,FOOT.x,FOOT.z,.526,1.844))
	for i in 3:
		var part=stool.find_child("Bundle"+str(i),true,false)
		parts.append(part)
		shadow.append(stool.find_child("BenchShadow"+str(i),true,false))
		ground.append(part.position)
		turn.append(.0)
		lifted.append(.0)
	w.lamp(FOOT.x+.311,1.244,FOOT.z,.089,"f8d4a2",2.293,supper.root)

func reset():
	time=.0
	age=.0
	face=""
	pressed=false
	for i in parts.size():
		parts[i].position=ground[i]
		parts[i].rotation=Vector3.ZERO
		lifted[i]=.0
		turn[i]=.0
		shadow[i].scale=Vector3.ONE

func begin(g):
	host=g
	var lane=g.north.land
	old=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	g.hold_view(lane.P+FOOT+VIEW-Vector3.UP*1.58,lane.P+FOOT+CENTRE,42.)
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	reset()
	current=1
	if g.read.get("husk_stories",[]):
		current=(PLACES.find(g.read.husk_stories.back())+1)%3
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	pressed=false

func aim(g,i):
	return g.eye.unproject_position(g.north.land.P+FOOT+ground[i]+Vector3.UP*RISE[i])

func choose(g,i):
	var id=posmod(i,3)
	if current==id:return
	current=id
	age=.0
	g.snd.fx("paper",-22.,.934+i*.039)

func input(g,e,k,click):
	if face!="":return
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed):
		done(g,"")
		return
	if k==KEY_R:
		turn[current]+=PI*.5
		g.snd.fx("paper",-19.,1.18)
	if e is InputEventKey and e.keycode==KEY_SPACE:pressed=e.pressed
	if k in [KEY_A,KEY_LEFT]:choose(g,current-1)
	if k in [KEY_D,KEY_RIGHT]:choose(g,current+1)
	if k>=KEY_1 and k<=KEY_3:choose(g,k-KEY_1)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:choose(g,current+1)
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:choose(g,current-1)
		if e.button_index==MOUSE_BUTTON_LEFT:
			for j in 3:
				var p=aim(g,j)
				var q=(e.position-p)/Vector2(g.ui.size.y*.141,g.ui.size.y*.193)
				if q.length()<=1.:
					if j==current:take(g)
					else:choose(g,j)
					break
			return
	if k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:take(g)

func take(g):
	face=PLACES[current]
	pressed=false
	age=.0
	g.snd.fx("paper",-16.,.83)

func step(g,dt):
	time+=dt
	age+=dt
	if pressed:turn[current]+=dt*2.419
	for i in 3:
		var on=i==current
		var part=parts[i]
		lifted[i]=lerpf(lifted[i],1. if on else .0,1.-exp(-9.*dt))
		var amount=lifted[i]
		var closer=smoothstep(.0,.358,age) if face!="" and on else .0
		part.position=ground[i]+Vector3(.054*amount+.251*closer,(.096+.008*sin(time*2.086))*amount+.105*closer,.0)
		part.rotation.y=lerp_angle(part.rotation.y,turn[i] if on else .0,1.-exp(-9.*dt))
		part.rotation.z=.055*amount+.046*closer
		shadow[i].scale=Vector3(1.-.338*amount,1.,1.-.237*amount)
	if face!="" and age>=.393:done(g,face)

func done(g,place):
	reset()
	g.player.transform=old[0]
	g.eye.transform=old[1]
	g.eye.fov=old[2]
	g.girl.visible=old[3]
	g.focusing=false
	old.clear()
	host=null
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if place!="":
		g.play_lines("parcel_"+place)
	else:g.advance()

func draw(u):
	if face!="":return
	var g=host
	var w=u.size.x
	var h=u.size.y
	var d=u.press
	var pick=aim(g,current)
	var arrow=pick+Vector2(.0,h*(.171+.006*sin(time*3.27)))
	var warm=Color("ffdb95")
	var white=Color("e4dfc9")
	u.draw_texture_rect(u.grad,Rect2(.0,h-224.,w,225.),false,Color(1.,1.,1.,.974))
	var q=PackedVector2Array([arrow+Vector2(-12,8),arrow+Vector2(-1,-3),arrow+Vector2(12,8)])
	u.draw_polyline(q,Color("2e2219a1"),5.,true)
	u.draw_polyline(q,warm,2.53,true)
	for j in 3:
		var at=Vector2(aim(g,j).x,h-128.)
		var text=TITLE[j] if j!=current else TITLE[j]+("  ·  再走走" if PLACES[j] in g.read.get("husk_stories",[]) else "  ·  回去看看")
		d.print_ink(u,text,at,31 if j==current else 24,warm if j==current else white,d.hand,1,3,.236*w)
	d.print_ink(u,NAME[current]+"    ·    "+g.parcels.glance(g.read,current),Vector2(w*.5,h-82),27 if u.large else 25,Color("fff0cc"),d.hand,1,3,w*.925)
	d.print_ink(u,"左右挑一件    空格转一转    E 回到那儿    X 放下等车",Vector2(w*.5,h-38.),21,white,d.hand,1,3,w*.91)
