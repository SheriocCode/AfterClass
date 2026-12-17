extends RefCounted
# Turn the long stones to deflect the current. The leaf can be freed in
# place. Nothing resets on a snag and there is no countdown or score.
const Site=preload("res://scripts/world/water_lane.gd")
const P=Site.P
const HAND=[1,-1,1]
const BASE=-4.725
const POSTS=[Vector2(4.998,-5.237),Vector2(3.794,-4.207),Vector2(2.638,-5.172)]
const STOP=2.588
const BEGIN=6.336
const MILK=Color("f4eddc")
const GLOW=Color("ffcf83")
var pose=[]
var selected=0
var state=""
var turn=[]
var floats=[]
var centres=[]
var numbers=[]
var pins=[]
var wisp=Vector2.ZERO
var age=.0
var start=.0
var latch=-1
var at=Vector2.ZERO
var help=.0
var screen=Vector2.ZERO
var carried=false
var helped=false
var site

static func valid(r):
	var distance=r.get("creek_drift",0)
	if not distance is int or distance<0 or distance>roundi((BEGIN-STOP)*1000.):return false
	if not r.has("creek_slats"):return distance==0
	var stones=r.creek_slats
	if not stones is Array or stones.size()!=3:return false
	for angle in stones:
		if not angle is int or angle not in [-1,1]:return false
	return true

func begin(g):
	site=g.creek.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	state="ready"
	age=.0
	selected=0
	latch=-1
	start=.0
	help=.0
	helped=false
	carried=g.read.has("creek_leaf")
	turn=g.read.get("creek_slats",[-1,1,-1]).duplicate()
	if not carried and g.read.get("creek_drift",0)>0:
		start=g.read.creek_drift*.001
		state="move"
	floats=[site.parts.Boat0,site.parts.Boat1,site.parts.Boat2]
	for j in 3:
		site.parts["Sluice"+str(j)].rotation.y=turn[j]*.604
		floats[j].show()
	g.ui.game=self
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.action=""
	g.ui.dot=false
	g.hold_view(P+Vector3(4.449,2.592,-3.236)-Vector3.UP*1.58,P+Vector3(4.43,.063,-4.484),53.)
	resize(g)
	move_leaf(g,.0)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func resize(g):
	screen=g.ui.size
	centres=[]
	numbers=[]
	pins=[]
	for j in 3:
		var p=site.parts["Sluice"+str(j)].position
		centres.append(g.eye.unproject_position(P+p))
		numbers.append(g.eye.unproject_position(P+p+Vector3(.0,.244,-.272)))
		pins.append(g.eye.unproject_position(P+Vector3(POSTS[j].x,.185,POSTS[j].y)))
	wisp=g.eye.unproject_position(P+Vector3(2.541,.123,-4.272))

func cancel_press():
	helped=false

func save(g):
	g.read["creek_slats"]=turn.duplicate()
	g.read["creek_at"]="leaf"
	if not carried:g.read["creek_drift"]=roundi(start*1000.)

func finish(g,arrived):
	save(g)
	if arrived:
		g.read["creek_boat"]=true
		g.read.erase("creek_drift")
	if not arrived or carried:
		g.timeline=[]
		if not arrived and not carried:g.read.erase("creek_leafboat")
	site.refresh(g.read)
	site.flow.set_shader_parameter("leaf",Vector3(0,0,2))
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	state=""
	pose.clear()
	floats.clear()
	site=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func rotate(g,index):
	selected=index
	if state=="rest":return
	turn[index]*=-1
	site.ripple(site.parts["Sluice"+str(index)].position)
	save(g)
	g.snd.fx("turnsoil",-15.,.694+.143*index)
	if latch==index and turn[index]==HAND[index]:
		state="move"
		latch=-1
		g.snd.fx("paddle",-14.,1.164)

func release(g):
	if state=="rest":
		finish(g,true)
		return
	if state=="stuck":
		rotate(g,latch)
		return
	if state=="move":return
	g.snd.fx("paddle",-14.,.973)
	state="move"
	selected=0
	start=.0

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		finish(g,state=="rest")
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE]:
		release(g)
		return
	if k==KEY_F:
		helped=true
		help=.269
		if state=="ready":release(g)
		elif state=="rest":finish(g,true)
		return
	if k in [KEY_1,KEY_2,KEY_3]:rotate(g,k-KEY_1)
	if k in [KEY_LEFT,KEY_A]:selected=posmod(selected+1,3)
	if k in [KEY_RIGHT,KEY_D]:selected=posmod(selected-1,3)
	if k in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:rotate(g,selected)
	if click:
		if state!="rest":
			for j in 3:
				if minf(centres[j].distance_to(e.position),numbers[j].distance_to(e.position))<screen.y*.168:
					rotate(g,j)
					return
		release(g)

func move_leaf(g,dt):
	# A wake just off the upstream edge. A bad turn traps the leaf before
	# the fixed stone, then the same leaf circles until the water opens.
	if state=="move":
		start+=dt*(1.251 if helped else .941)
		if BEGIN-start<STOP:
			state="rest"
			start=BEGIN-STOP
			g.snd.fx("paddle",-19.,1.221)
	var x=BEGIN-start
	var z=BASE+.211
	var vector=.0
	for j in 3:
		var ledge=5.521-j*1.112
		var t=smoothstep(ledge-.102,ledge+.512,x)
		var drift=BASE+float(turn[j])*.488
		if x<=ledge+.511 and x>ledge-.602:
			vector=atan2(drift-z,.839)
			if state=="move" and turn[j]!=HAND[j] and x<ledge-.266:
				latch=j
				save(g)
				state="stuck"
				selected=j
				g.snd.fx("paddle",-15.,.797)
				site.ripple(Vector3(x,.0,drift))
		z=lerpf(drift,z,t)
	if state=="stuck":
		x+=.023*sin(age*5.641)
		z+=.039*cos(age*5.641)
		vector+=.353*sin(age*5.)
	if state=="rest":vector=.111
	elif state=="move" and start>.472:vector*=.755
	var twig=floats[0]
	twig.position=Vector3(x,.064+.004*cos(age*5.),z+.022*sin(age*3.37))
	twig.rotation.y=lerp_angle(twig.rotation.y,vector+.048*sin(age*3.),.215)
	at=g.eye.unproject_position(P+twig.position)
	var ring=site.flow.get_shader_parameter("leaf")
	if ring.z>.457 and state in ["move","stuck"]:
		site.flow.set_shader_parameter("leaf",Vector3(x,z,.0))
	for j in [1,2]:
		var q=fposmod(.261*j+.147*age,1.)
		floats[j].position=Vector3(6.823-4.788*q,.06,BASE-1.017+.118*sin(8.97*q+j*7.73)-.14*j)
		floats[j].rotation.y=.566*sin(age*1.297+j*7.)
		floats[j].visible=q>.04 and q<.99

func step(g,dt):
	age+=dt
	if screen!=g.ui.size:resize(g)
	if helped:
		help-=dt
		if help<=.0:
			if state=="rest":
				finish(g,true)
				return
			for i in 3:
				if turn[i]!=HAND[i]:
					rotate(g,i)
					break
			help=.624
	for i in 3:
		var stone=site.parts["Sluice"+str(i)]
		stone.rotation.y=lerpf(stone.rotation.y,turn[i]*.604,1.-exp(-dt*12.))
	move_leaf(g,dt)

func draw(u):
	var h=u.size.y
	var w=u.size.x
	var d=u.press
	var instruction="水往左。拨动长石头，带着叶子绕开青苔。"
	var action="空格   放叶子"
	match state:
		"stuck":
			instruction=["第一块绊住了。红头朝自己拨。","第二块把水挡回来了。往对岸拨。","芦苇窝在近处。最后一下，往自己这边。"][latch]
			action="空格   拨松"
		"move":
			instruction="水流快了。听。"
			action=""
		"rest":
			instruction="停在最边上那棵草根底下。"
			action="空格   伸手够一够"
	if state!="rest":
		for i in 3:
			var marked=i==selected or i==latch
			var hue=GLOW if marked else Color("f2edd5e8")
			var p=numbers[i]
			d.print_ink(u,str(1+i),p,27 if u.large else 25,hue,d.hand,1,2)
			if marked:u.draw_arc(p+Vector2(.0,-8.),19.73,.46,TAU+.209,34,Color(hue,.826),1.684,true)
		if state=="stuck":
			u.draw_arc(pins[latch],h*.049,-2.4,1.571,22,Color("ead88879"),1.72,true)
		if state=="ready":
			d.print_ink(u,"草窝",wisp+Vector2(.01,-56.),21,Color("f2ead4"),d.hand,1)
			u.draw_line(wisp+Vector2(.0,-43.),wisp+Vector2(-3,-18),Color("f2ead483"),1.38,true)
	if state in ["ready","stuck"]:
		u.draw_arc(at+Vector2(-.022*h,.0),h*(.056+.006*sin(age*3.32)),.017,4.72,36,Color("ffc77d9d"),1.376,true)
	u.draw_texture_rect(u.grad,Rect2(0,h-191.,w,192.),false,Color(1.,1.,1.,.96))
	d.print_ink(u,instruction,Vector2(w*.5,h-88.),25 if u.large else 23,MILK,d.hand,1,3,w*.897)
	var controls=action if state=="rest" else "1  2  3   或点石头转向      "+action+"      F   搭手     X   上岸"
	d.print_ink(u,controls,Vector2(w*.5,h-38.),21 if u.large else 19,GLOW,d.hand,1,3,w*.94)
