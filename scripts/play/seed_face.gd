extends RefCounted
# Remove a few seeds and draw in the gaps. Keep the holes, not a score.
const Tray=preload("res://scripts/world/after_sun.gd")
const P=preload("res://scripts/world/bean_walk.gd").P
const R=.0149
var tray
var here=[]
var moves=[]
var centre=Vector2.ZERO
var direction=Vector2.ZERO
var holding=false
var dragged=false
var blink=.0
var code=""
var wait=.0
var dry=.0
var spot=Vector2.ZERO
var view
var played=.0
var printout

static func valid(r):
	if r.has("husk_wave") and r.husk_wave not in ["me","both","shut"]:return false
	if not r.get("husk_trace",PackedByteArray()) is PackedByteArray:return false
	if r.has("husk_trace"):
		if r.husk_trace.size()!=Tray.AMOUNT or r.husk_trace.count(1)<1:return false
		if r.husk_trace.count(1)+r.husk_trace.count(0)!=Tray.AMOUNT:return false
	if r.has("husk_to") and (r.husk_to not in ["her","home"] or not r.has("husk_trace")):return false
	return true

func begin(g):
	tray=g.north.land.supper
	view=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.north.land.dog.visible]
	g.girl.hide()
	g.north.land.dog.hide()
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	g.hold_view(P+Vector3(-3.571,.029,-7.302),P+Tray.CENTRE+Vector3(-.071,.0,.123),55.)
	code="etch"
	here=[]
	moves=[]
	centre=Vector2.ZERO
	blink=.0
	dry=.0
	wait=.0
	played=.0
	cancel_press()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	direction=Vector2.ZERO
	holding=false
	dragged=false
	if here.size():
		moves.append(here)
		here=[]

func mark(g,p):
	var hit=Plane(Vector3.UP,Tray.CENTRE.y).intersects_ray(g.eye.project_ray_origin(p),g.eye.project_ray_normal(p))
	if hit==null:return null
	var rel=hit-P-Tray.CENTRE
	return Vector2(rel.x,rel.z)

func pluck(g,to):
	var count=0
	var stroke=centre.distance_to(to)
	for k in Tray.AMOUNT:
		if tray.hidden[k]:continue
		var at=Tray.pos(k)
		var seed=Vector2(at.x,at.z)
		var closest=Geometry2D.get_closest_point_to_segment(seed,centre,to) if stroke>.0001 else centre
		if seed.distance_squared_to(closest)<=R*R:
			tray.scoop(k)
			count+=1
			here.append(k)
	if count>0:
		blink=.309
		if dry<=0.:
			g.snd.fx("seed_dry",-16.,.824+.382*absf(centre.x)/Tray.RADIUS)
			dry=.063
		if wait<=0.:wait=.361
	centre=to

func undo(g):
	cancel_press()
	if not moves:return
	var keys=tray.hidden.duplicate()
	for k in moves.pop_back():keys[k]=0
	tray.reset(keys)
	wait=.0
	g.snd.fx("paper",-23.,.962)

func close(g,take):
	cancel_press()
	code=""
	if take and tray.bowl>0:
		g.read["husk_trace"]=tray.hidden.duplicate()
		g.timeline=g.story.husk_after.duplicate(true)+g.timeline
		if tray.bowl==Tray.AMOUNT:g.timeline.push_front("陈小满|都让你抠光了。把打算画的留在背面吧。")
		elif tray.bowl==1:g.timeline.push_front("远然|就抠这一粒。我妹管它叫肚脐眼。")
		elif tray.bowl>117:g.timeline.push_front("奶奶|还以为你俩光顾着玩呢。这都够我炒一锅了。")
		else:g.timeline.push_front("远然|小满把花盘转了半圈，偏着头看。")
	else:
		g.read.erase("husk_seeds")
		g.timeline.push_front("奶奶|搁窗台上吧。打完这把牌我自己来。")
	tray.restore(g.read)
	g.player.transform=view[0]
	g.eye.transform=view[1]
	g.eye.fov=view[2]
	g.girl.visible=view[3]
	g.north.land.dog.visible=view[4]
	g.ui.dot=true
	g.ui.game=null
	g.focusing=false
	view.clear()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func move_key(g,key,down):
	var s=1. if down else .0
	match key:
		KEY_LEFT,KEY_A:direction.y=-s
		KEY_RIGHT,KEY_D:direction.y=s
		KEY_UP,KEY_W:direction.x=s
		KEY_DOWN,KEY_S:direction.x=-s
		_:return
	if not down:return
	var to=(centre+direction*.007).limit_length(Tray.RADIUS)
	if holding:pluck(g,to)
	else:centre=to

func input(g,e,key,click):
	if code=="print":
		if key in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_F] or click:close(g,true)
		elif key in [KEY_X,KEY_BACKSPACE]:code="etch"
		return
	if key==KEY_X:close(g,false);return
	if key in [KEY_BACKSPACE,KEY_Z] or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		undo(g)
		return
	if key in [KEY_F,KEY_ENTER]:
		if tray.bowl==0:close(g,false);return
		cancel_press()
		printout=tray.impression(tray.hidden)
		code="print"
		return
	if e is InputEventKey:
		if e.echo:return
		move_key(g,e.keycode,e.pressed)
		if e.keycode in [KEY_SPACE,KEY_E]:
			if e.pressed:
				holding=true
				pluck(g,centre)
			else:cancel_press()
	if click or e is InputEventMouseMotion:
		var point=mark(g,e.position)
		if point==null:return
		if point.length()>Tray.RADIUS+.02:
			if dragged:cancel_press()
			return
		if click:
			dragged=true
			centre=point
		if dragged:pluck(g,point)
		elif not holding:centre=point
	elif e is InputEventMouseButton and not e.pressed and dragged:cancel_press()

func step(g,dt):
	played+=dt
	dry=maxf(.0,dry-dt)
	blink=maxf(.0,blink-dt)
	if wait>0.:
		wait-=dt
		if wait<=0.:g.snd.fx("seed_hit",-23.,.85+.261*absf(centre.y)/Tray.RADIUS)
	if code=="etch" and direction.length_squared()>.0:
		var to=(centre+direction.normalized()*dt*.167).limit_length(Tray.RADIUS)
		if holding:pluck(g,to)
		else:centre=to
	spot=g.eye.unproject_position(P+Tray.CENTRE+Vector3(centre.x,.009,centre.y))

func draw(u):
	var d=u.press
	var mid=u.size.x*.5
	var y=u.size.y
	var line="陈小满    你试试，抠掉几粒，画个东西。"
	if tray.bowl>0:line="轻轻一搓，瓜子就落进盆里。"
	var keys="拖动画    方向键移动，按住 E 抠    右键 / Z 撤一笔    F 看看    X 放回"
	var chalk=Color("fbe8bd")
	if code=="print":
		var size=minf(mid*.554,y*.472)
		var r=Rect2(mid*1.554-size*.5,y*.391-size*.5,size,size)
		for j in 4:u.draw_rect(Rect2(r.position+Vector2(-3,6),r.size).grow(14.+1.75*j),Color("23170421"))
		u.draw_rect(r.grow(13.),Color("e7d8b9"))
		u.draw_texture_rect(printout,r,false)
		line="陈小满    这样就行？"
		keys="E 给她看    X 再改两笔"
	else:
		var span=14.+sin(played*3.)*1.104
		u.draw_arc(spot,span+blink*21.,-1.669,3.455,21,Color("282215a6"),3.866,true)
		u.draw_arc(spot,span+blink*21.,-1.727,3.557,22,chalk,1.861,true)
	u.draw_texture_rect(u.grad,Rect2(0,y-147.,mid*2,148.),false)
	d.print_ink(u,line,Vector2(mid,y-80.),27 if u.large else 24,chalk,d.hand,1,4,mid*1.821)
	d.print_ink(u,keys,Vector2(mid,y-37.),23 if u.large else 20,Color("d8e3c7"),d.hand,1,3,mid*1.914)
