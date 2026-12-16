extends RefCounted
# The skin stays attached at the base. Rounding the corner opens a new flap,
# it never resets the previous ones. Stopping at any point is allowed.
const Path=preload("res://scripts/world/upland.gd")
const ALL=255
var pose=[]
var hill
var clock=.0
var goal=.0
var which=0
var mask=0
var curl=.0
var held=false
var contact=Vector2.ZERO
var helping=false
var resting=.0
var opened=false
var done=.0
var sight=Vector2.ZERO

static func valid(r):
	var bits=r.get("field_petals",0)
	if not bits is int or bits<0 or bits>ALL:return false
	if r.has("field_help") and (not r.field_help is bool or not r.field_help or bits==0):return false
	var answer=r.get("field_name","")
	if r.has("field_name") and (answer not in ["call","pocket"] or bits!=ALL):return false
	if r.has("field_shared") and (not r.field_shared is bool or not r.field_shared or not answer):return false
	if r.has("field_whisper") and (not r.field_whisper is bool or not r.field_whisper or answer!="call" or not r.has("field_shared")):return false
	return true

func begin(g):
	hill=g.field.land.up
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	var centre=hill.p+hill.FRUIT
	g.hold_view(centre+Vector3(.0,.277-1.58,.341),centre-Vector3.UP*.022,35.762)
	sight=g.eye.unproject_position(centre)
	mask=g.read.get("field_petals",0)
	which=0
	while mask!=ALL and mask&(1<<which):which+=1
	goal=-TAU*which/8.
	hill.pivot.rotation.y=goal
	hill.apply_skin(mask)
	helping=false
	resting=.0
	opened=mask==ALL
	done=.0
	clock=.0
	curl=.0
	held=false
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	held=false
	curl=.0

func next_skin(direction):
	if mask==ALL:return
	while true:
		which=posmod(which+direction,8)
		goal-=direction*TAU/8.
		if not mask&(1<<which):break
	curl=.0

func pull(g):
	if opened or resting>.0:return
	mask|=1<<which
	held=false
	g.snd.fx("rind",-15.,.842+.067*(which%6))
	if helping:g.read["field_help"]=true
	resting=.162 if helping else .095
	if mask==ALL:
		opened=true
		done=.0
		return
	next_skin(1)

func input(g,e,key,click):
	var confirm=key in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]
	if key==KEY_X:
		close(g,false)
		return
	if opened:
		if done>.374 and (confirm or click or key==KEY_F):close(g,true)
		return
	if key==KEY_F:
		helping=true
		cancel_press()
		return
	if helping:return
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			if held and curl>.63:pull(g)
			cancel_press()
			return
	if resting>.0:return
	if confirm:
		pull(g)
	elif key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		cancel_press()
		next_skin(1 if key in [KEY_RIGHT,KEY_D] else -1)
	elif click:
		sight=g.eye.unproject_position(hill.p+hill.FRUIT)
		if e.position.distance_to(sight)<g.ui.size.y*.326:
			held=true
			contact=e.position
			curl=.032
		elif absf(e.position.y-sight.y)<g.ui.size.y*.329:next_skin(1 if e.position.x>sight.x else -1)
	elif held and e is InputEventMouseMotion:
		curl=clampf((e.position.y-contact.y)/(g.ui.size.y*.214),.0,1.)
		if curl>.987:pull(g)

func step(g,dt):
	clock+=dt
	resting=maxf(.0,resting-dt)
	var angle=hill.pivot.rotation.y
	hill.pivot.rotation.y=lerpf(angle,goal,1.-exp(-dt*12.66))
	if opened:
		done+=dt
		if done<1.24:goal+=dt*.633
	elif helping and resting<=.0:
		curl=minf(1.,curl+dt*4.87)
		if curl>=.99:pull(g)
	for i in 8:
		var flap=hill.peel[i]
		var target=1.474 if mask&(1<<i) else (curl*1.474 if i==which else .0)
		if not opened and i==which and curl==.0:target=.018+.028*(1.+sin(4.*clock))
		hill.bend(i,lerpf(flap.rotation.x,target,1.-exp(-dt*18.)))

func close(g,keep):
	if mask:g.read["field_petals"]=mask
	if keep:
		g.timeline=g.story.field_orange.duplicate(true)
	else:g.read.erase("field_fruit")
	hill.set_fruit(g.read)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	cancel_press()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var h=y-minf(y*.051,39.)
	var ink=Color("f2e6cf")
	var line="远然    手指一掐，这个味儿。"
	var keys="向下拖或 E 剥一瓣    ← → 转一转    F 爸爸帮我    X 等会儿再剥"
	if held:line="父亲    底下别扯断了。"
	elif opened:
		line="远然    橘子底下，开了一朵花。"
		keys="E  把手绢留在石头上"
	elif helping:
		line="远然    他留一只手给我。橘子皮压在我指头底下。"
		keys="X  先起来"
	elif mask:line="远然    手上溅了几滴。有一块儿小倒刺，疼。"
	if not helping and not opened and not held and resting<=.0:
		var dot=sight+Vector2.DOWN*(.05+.022*sin(3.2*clock))*y
		var pts=PackedVector2Array([dot+Vector2(-6.,-6.),dot+Vector2(.0,1.),dot+Vector2(6.,-6.)])
		u.draw_polyline(pts,Color("813d24bb"),4.44,true)
		u.draw_polyline(pts,Color("fff1c0d5"),2.17,true)
	u.draw_texture_rect(u.grad,Rect2(.0,y-152.,x*2,153.),false,Color(1.,1.,1.,.961))
	d.print_ink(u,line,Vector2(x,h-44.),28 if u.large else 25,ink,d.hand,1,4,x*1.824)
	d.print_ink(u,keys,Vector2(x,h),23 if u.large else 21,Color("c2d5ce"),d.hand,1,3,x*1.892)
