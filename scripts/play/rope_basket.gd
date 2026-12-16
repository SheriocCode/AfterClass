extends RefCounted
# The two houses share a beam. Deliver to either sill first. Bringing
# the basket down early only defers the other stop.
const Place=preload("res://scripts/world/flour_yard.gd")
const STOPS=Place.FLOOR
const CALLS={2:["楼上    你们谁捎上来的？","陈小满    别说话。","楼上    小哑巴？那捎包红糖下去吧。"],
	3:["楼上    帮我瞅瞅，浆洗过的那块布掉下去了没？","远然    没有啊。","楼上    哦。那就在我这儿呢。"]}
var area
var pose=[]
var height=.0
var speed=.0
var wind=.0
var sway=.0
var joint=.0
var hold=.0
var pause=.0
var second=.0
var waiting=0
var seen=[]
var before=0
var pulled={}
var mouse_on=false
var mouse_y=.0
var moving_to=-1
var quote=""
var assisted=false
var echo=.0
var retreat=false

static func valid(r):
	var saved=r.get("town_baskets",[])
	if not saved is Array or saved.size()>2 or (r.has("town_baskets") and saved.is_empty()):return false
	var slots={}
	for v in saved:
		if not v is int or v not in [2,3] or slots.has(v):return false
		slots[v]=true
	if r.has("town_delivery") and (r.town_delivery not in ["ahead","wait"] or saved.size()!=2):return false
	return true

func begin(g):
	area=g.town.south.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.girl.hide()
	g.hold_view(Place.P+Place.NEAR,Place.P+Vector3(5.382,2.477,20.278),54.)
	seen=g.read.get("town_baskets",[]).duplicate()
	area.set_load(seen)
	before=seen.size()
	height=STOPS[0]
	speed=.0
	wind=.0
	sway=.0
	joint=.0
	hold=.0
	pause=.0
	second=.0
	waiting=0
	quote=""
	echo=.0
	moving_to=-1
	assisted=false
	retreat=false
	cancel_press()
	g.ui.game=self
	g.ui.hint_time=.0
	g.ui.dot=false
	g.ui.action=""
	g.ui.date_time=.0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	aim(g,1.)

func cancel_press():
	pulled.clear()
	mouse_on=false
	if not assisted and not retreat:moving_to=-1
	speed=.0

func next(stop):
	if stop in seen or stop<=1:return
	moving_to=stop-1

func route():
	if 2 not in seen:next(2)
	elif 3 not in seen:next(3)
	else:moving_to=0

func input(g,e,key,_click):
	if key==KEY_X:
		close(g)
		return
	if key==KEY_F:
		assisted=true
		route()
		return
	if key==KEY_R:
		retreat=true
		moving_to=0
		return
	if key in [KEY_2,KEY_KP_2,KEY_3,KEY_KP_3]:
		assisted=false
		retreat=false
		next(2 if key in [KEY_2,KEY_KP_2] else 3)
		return
	if retreat or assisted:return
	if e is InputEventKey:
		var value=1 if e.keycode in [KEY_E,KEY_SPACE,KEY_UP,KEY_W] else (-1 if e.keycode in [KEY_S,KEY_DOWN] else 0)
		if value:
			if e.pressed:
				moving_to=-1
				pulled[e.keycode]=value
			else:pulled.erase(e.keycode)
		if key in [KEY_ENTER,KEY_KP_ENTER]:
			if seen.size()==2:
				retreat=true
				moving_to=0
			elif moving_to<0:route()
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		mouse_on=e.pressed
		mouse_y=e.position.y
		if mouse_on:moving_to=-1
	if mouse_on and e is InputEventMouseMotion:mouse_y=e.position.y

func aim(g,s):
	var dest=Place.P+Vector3(5.382,clampf(height+.398,1.403,6.467),20.148)
	var focus=g.eye.global_position.lerp(dest,.74)
	var aim_dir=(focus-g.eye.global_position).normalized()
	var pitch=asin(clampf(aim_dir.y,-1.,1.))
	g.eye.rotation.x=lerpf(g.eye.rotation.x,pitch,s)

func deliver(g,id):
	waiting=id
	height=STOPS[id-1]
	hold=.0
	speed=.0
	pause=3.429
	seen.append(id)
	second=.0
	area.ring(g,id)
	moving_to=-1
	cancel_press()
	quote=CALLS[id][0]

func step(g,dt):
	if pause>.0:
		second+=dt
		quote=CALLS[waiting][mini(2,int(second/1.08))]
		pause=move_toward(pause,.0,dt)
		if second>2.32:area.set_load(seen)
		if pause==.0:
			quote=""
			waiting=0
			if assisted:route()
			elif seen.size()==2 or retreat:moving_to=0
	else:
		var force=.0
		if moving_to>=0:
			var dist=STOPS[moving_to]-height
			force=clampf(dist*3.67,-1.,1.)
		elif mouse_on:
			var p=g.eye.unproject_position(area.woven.global_position)
			force=clampf((p.y-mouse_y)/(g.ui.size.y*.214),-1.,1.)
			if absf(force)<.163:force=.0
		else:
			for k in pulled:force+=pulled[k]
		force=clampf(force,-1.,1.)
		var last=speed
		speed=move_toward(speed,force*2.274,dt*(14.82 if absf(force)<.317 else 8.739))
		joint+=.084*(last-speed)
		height=clampf(height+speed*dt,STOPS[0],STOPS[2])
		if height>=STOPS[2] or height<=STOPS[0]:speed=.0
		if height<=STOPS[0]+.024 and (moving_to==0 or (force<.0 and seen.size()>before)):
			close(g)
			return
		var at=0
		for i in [2,3]:
			if i in seen:continue
			if absf(height-STOPS[i-1])<.362 and absf(speed)<.393 and (moving_to<0 or i-1==moving_to):
				at=i
		if at>1:
			hold+=dt
			height=lerpf(height,STOPS[at-1],1.-exp(-dt*8.203))
			if hold>.284:deliver(g,at)
		else:hold=.0
		echo=move_toward(echo,.0,dt)
		if absf(speed)>.593 and echo<=0.:
			g.snd.fx("rope_turn",-14.,.869+height*.071)
			echo=.361
	# Pendulum, integrated as angular velocity so short pulls leave a sway.
	wind+=dt
	var length=maxf(.677,Place.ANCHOR.y-height-.571)
	joint+=(.017*sin(2.541*wind)-9.8/length*sway-1.527*joint)*dt
	sway=clampf(sway+joint*dt,-.103,.103)
	area.lift(height+length*(1.-cos(sway)),length*sin(sway),sway)
	aim(g,1.-exp(-dt*10.361))

func close(g):
	area.set_load(seen)
	area.lift(Place.BOTTOM,.0,.0)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.girl.show()
	g.ui.game=null
	g.ui.dot=true
	cancel_press()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.read.erase("south_basket")
	if seen:
		g.read["town_baskets"]=seen.duplicate()
		if seen.size()>before:
			if seen.size()==2:
				g.timeline=g.story.south_both.duplicate(true)
				g.town.south.recall(g,"south_both")
				if seen.front()==3:g.timeline[0]="陈小满|红糖包在上头。别把下面那支小花压瘪了。"
			else:g.timeline=g.story["south_floor"+str(seen.front())].duplicate(true)
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var tone=Color("fff0ce")
	u.draw_texture_rect(u.grad,Rect2(0.,y-172.,x*2.,179.),false,Color(1.,1.,1.,.963))
	var line="松手在窗沿停一下。"
	if seen.size()==2:line="都有人在，等篮子下来。"
	elif seen.size()==1:line="三楼也探了下头。" if seen.front()==2 else "二楼还在喊呢。"
	if quote!="":line=quote
	elif hold>0:line="靠窗那个人朝咱招手。"
	elif retreat:line="小满托着底儿呢。"
	var keys="上面拉，下面放    ↑ ↓ 或鼠标按住    2、3 选楼层    R 收回来    F 一起拉    X 离开"
	if assisted or retreat:keys="X   先收起来"
	d.print_ink(u,line,Vector2(x,y-81.),30 if u.large else 26,tone,d.hand,1,3,x*1.752)
	d.print_ink(u,keys,Vector2(x,y-37.),23 if u.large else 21,Color("c5dcda"),d.hand,1,3,x*1.86)
