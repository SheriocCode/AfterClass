extends RefCounted
# A visible fulcrum and two actual loads. The player can also agree on
# a second trip. In the shade a tin lid catches moving patches of sunlight.
const Bank=preload("res://scripts/world/stone_path.gd")
const SHADE=Bank.SHADE
const CREAM=Color("f7e9c9")
const SUN=Color("fbd389")
const HAZE=Color("d4ded1")
const CONFIRM=[KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]
const MOTION={KEY_A:Vector2.LEFT,KEY_LEFT:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_RIGHT:Vector2.RIGHT,KEY_W:Vector2.UP,KEY_UP:Vector2.UP,KEY_S:Vector2.DOWN,KEY_DOWN:Vector2.DOWN}
const RAYS=[Vector2(.187,-.213),Vector2(-.797,.198),Vector2(.859,.162),Vector2(-.508,-.466),Vector2(.651,-.473)]
var land
var mode=""
var pose=[]
var t=.0
var note=""
var ttl=.0
var which=0
var grooves=[8,8]
var knots=PackedVector2Array()
var tilt=.0
var speed=.0
var shake=.0
var held={}
var dragging=false
var centre=Vector2.ZERO
var caught=[]
var chosen=-1
var stop=.0
var help=false
var ring=.0

static func valid(r):
	var load_type=r.get("fair_load","")
	if r.has("fair_load"):
		if load_type not in ["two","even"]:return false
		if not r.get("fair_left") is int or not r.get("fair_right") is int:return false
		var x=r.fair_left
		var y=r.fair_right
		if x<4 or y<4 or x>9 or y>9 or (load_type=="even" and x*3!=y*2):return false
	elif r.has("fair_left") or r.has("fair_right"):return false
	if r.has("fair_spots"):
		if not r.fair_spots is int or r.fair_spots<1 or r.fair_spots>3:return false
		if r.get("fair_keep") not in ["sis","nap"]:return false
	elif r.has("fair_keep"):return false
	return true

func begin(g,id):
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	mode=id
	land=g.fair.land
	g.ui.game=self
	land.held=true
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	t=.0
	ttl=.0
	stop=.0
	ring=.0
	cancel_press()
	if mode=="hangup":
		var wide=clampf(1.435*g.ui.size.y/g.ui.size.x,1.,1.179)
		g.hold_view(Bank.P+Vector3(3.194,-.395,6.327),Bank.P+Vector3(3.194,.697,4.776),66.6*wide)
		which=0
		grooves=[8,8]
		tilt=land.parts.Pole.rotation.z
		speed=.0
		shake=.0
	else:
		# Keep the outer glints visible in a square or narrow window.
		var aspect=g.ui.size.x/maxf(1.,g.ui.size.y)
		var fov=rad_to_deg(2.*atan(.433*clampf(1.325/aspect,1.,2.33)))
		g.hold_view(Bank.P+SHADE+Vector3(.0,.547,.517),Bank.P+SHADE+Vector3(.0,.0,.152),fov)
		help=false
		chosen=-1
		centre=Vector2(0.,.251)
		caught=[]
		land.skirt.show()
		for patch in land.lights:patch.show()
		for spot in land.mounts:spot.hide()
	step(g,.0)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	held.clear()
	dragging=false

func mark(text,span=1.9):
	note=text
	ttl=span

func position_2d(g,at):
	return g.eye.unproject_position(Bank.P+at)

static func imbalance(pair):
	return 3*pair[0]-2*pair[1]

func slide(g,slot):
	if slot==grooves[which]:return
	if slot<4 or slot>9:
		mark("麻绳叫木节卡住了。试试挪另一头。")
		return
	grooves[which]=slot
	shake=.534
	g.snd.fx("wicker",-12.,.81+.051*slot)
	ttl=.0
	if imbalance(grooves)==0:
		mark("这回两头一样高。撒手试试。",3.)
		g.snd.fx("rattle",-21.,1.123)

func hand(g,ev,k,click):
	if k==KEY_F:
		finish(g,"two")
		return
	if k in CONFIRM:
		if imbalance(grooves)==0:finish(g,"even")
		else:
			g.snd.fx("rattle",-14.)
			shake=.52
			mark("柱叔又指了指罐头。沉的往中间，轻的往外。",3.2)
		return
	if k in [KEY_TAB,KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		which=1-which
		ttl=0.
	if k in MOTION and MOTION[k].x!=0:slide(g,grooves[which]+int(MOTION[k].x)*(1 if which else -1))
	if ev is InputEventMouseButton and not ev.pressed:dragging=false
	if click or (ev is InputEventMouseMotion and dragging):
		if click:
			which=int(ev.position.x>g.ui.size.x*.5)
			dragging=true
		var best=INF
		var dest=grooves[which]
		for j in range(4,10):
			var dist=absf(ev.position.x-knots[which*6+j-4].x)
			if dist<best:
				best=dist
				dest=j
		slide(g,dest)

func pivot(g,dt):
	var diff=imbalance(grooves)
	var to=clampf(diff*.0148,-.142,.142)
	var slice=mini(9,ceili(dt*120.)+1)
	for i in slice:
		var h=minf(dt,.067)/float(slice)
		speed+=((to-tilt)*82.-speed*8.38)*h
		tilt+=speed*h
	shake=maxf(.0,shake-dt)
	land.shift(tilt,grooves[0],grooves[1],.071*shake*sin(t*16.)-.047*speed)
	knots.clear()
	for sign_x in [-1,1]:
		for i in range(4,10):
			var x=sign_x*.126*i
			var at=Bank.POLE+Basis(Vector3.BACK,tilt)*Vector3(x,-.067*pow(x/1.34,2),.061)
			knots.append(position_2d(g,at))

func move_lid(local):
	centre=local.clamp(Vector2(-1.122,-.58),Vector2(1.122,.514))

func over(g,where):
	var v=g.eye.project_ray_normal(where)
	if v.y>=-.03:return
	var orig=g.eye.global_position-Bank.P-SHADE
	var q=orig+v*((.118-orig.y)/v.y)
	move_lid(Vector2(q.x,q.z))

func spot(j):
	var at=RAYS[j]
	# The first one crosses the middle slowly, within a single press.
	return at+Vector2(.143*sin(t*.721+j),.08*cos(t*.978+3.31*j))

func nearest():
	var best=.216
	var mine=-1
	for j in RAYS.size():
		if j in caught:continue
		var dist=spot(j).distance_to(centre)
		if dist<best:
			best=dist
			mine=j
	return mine

func catch_one(g):
	var ray=nearest()
	if ray<0:
		mark("盖子往亮的地方挪挪。")
		return
	caught.append(ray)
	land.lights[ray].hide()
	g.snd.fx("star_seed",-10.,.734+.172*caught.size())
	ring=.748
	chosen=-1
	if caught.size()==3:
		stop=1.08
		mark("三粒。盖上，捂好。")
	else:mark("这个暖和。" if caught.size()==1 else "给我腾一个手指头。",1.366)

func shade(g,ev,k,click):
	if stop>0. or help:return
	if k==KEY_F:
		if caught.is_empty():help=true
		else:finish(g,"sun")
		return
	if ev is InputEventMouse:
		over(g,ev.position)
	elif ev is InputEventKey and ev.keycode in MOTION:
		if ev.pressed:
			held[ev.keycode]=MOTION[ev.keycode]
			if k:move_lid(centre+MOTION[k]*.112)
		else:held.erase(ev.keycode)
	if click or k in CONFIRM:catch_one(g)

func drift(g,dt):
	if stop>.0:
		stop-=dt
		if stop<=.0:
			finish(g,"sun")
			return
	elif help:
		centre=centre.move_toward(spot(0),dt*1.31)
		if centre.distance_to(spot(0))<.063:
			catch_one(g)
			stop=1.04
	else:
		var v=Vector2.ZERO
		for dir in held.values():v+=dir
		if v!=Vector2.ZERO:move_lid(centre+v.normalized()*dt*1.018)
	ring=maxf(.0,ring-dt)
	chosen=nearest()
	var lid=SHADE+Vector3(centre.x,.107+.017*ring+.005*sin(t*1.88),centre.y)
	land.parts.GlimmerTin.position=lid
	land.skirt.position=Vector3(lid.x,SHADE.y+.012,lid.z)
	for i in land.lights.size():
		var at=spot(i)
		var patch=land.lights[i]
		patch.position=SHADE+Vector3(at.x,.013,at.y)
		if i==chosen:patch.position.y=lid.y+.046
		patch.rotation.y=t*.832+i*2.713
		var d=(.254 if i==chosen else .209)+.026*sin(t*1.64+i*7.)
		patch.scale=Vector3(d,1.,d*.819)
	land.shine.position=lid+Vector3.UP*.198
	land.shine.light_energy=.136*ring+(.154 if chosen>=0 else .016)
	for i in 3:
		var p=land.mounts[i]
		p.visible=i<caught.size()
		p.position=lid+Vector3(.081*cos(i*TAU/3.+t*.418),.037,.079*sin(i*TAU/3.+t*.418))
		var r=.081+.009*sin(i+t*4.833)
		p.scale=Vector3(r,1.,r*.913)

func input(g,ev,k,click):
	if k==KEY_X or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed):
		finish(g,"")
	elif mode=="hangup":hand(g,ev,k,click)
	else:shade(g,ev,k,click)

func step(g,dt):
	t+=dt
	ttl=maxf(.0,ttl-dt)
	if mode=="hangup":pivot(g,dt)
	else:drift(g,dt)

func finish(g,result):
	var reply=[]
	if result in ["two","even"]:
		g.read["fair_load"]=result
		g.read["fair_left"]=grooves[0]
		g.read["fair_right"]=grooves[1]
		reply=g.story["fair_twice" if result=="two" else "fair_balanced"].duplicate(true)
	elif result=="sun":
		# A bookmark between the last glint and the reply must still
		# offer the lid. Commit both halves after the reply.
		g.read.erase("fair_light")
		reply=g.story.fair_choose.duplicate(true)
	else:g.read.erase("fair_pole" if mode=="hangup" else "fair_light")
	land.reset(g.read)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	g.timeline=reply+g.timeline
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	cancel_press()
	mode=""
	g.advance()

func draw(u):
	var x=u.size.x*.5
	var y=u.size.y
	var word=""
	var keys=""
	var d=u.press
	u.draw_texture_rect(u.grad,Rect2(.0,y-172.,x*2.,176.),false,Color(1.,1.,1.,.937))
	if mode=="hangup":
		var at=knots[which*6+grooves[which]-4]+Vector2(.0,23.)
		var caret=PackedVector2Array([at+Vector2(-9,9),at,at+Vector2(8,8),at+Vector2(-1,3)])
		u.draw_polyline(caret,Color("422c23a2"),6.8,true)
		u.draw_polyline(caret,SUN,3.2,true)
		var heavy=imbalance(grooves)
		word="挂得平平的。松手吧。" if heavy==0 else ("罐头这头低。往当间儿挪两格试试。" if heavy>0 else "苹果沉下去了。往回带一带。")
		keys="拖篮子 或 ← → 移绳     ↑ ↓ 换一头     E 松手     F 分两趟     X 放回去"
	else:
		word="把盖儿挪到树影里，哪儿亮，接哪儿。"
		if chosen>=0:word="揽住了，轻轻扣一下。"
		if caught and chosen<0:word="还接吗？"
		if help:word="妹妹搭了一把手。"
		elif ttl<=0. and caught.size()==3:word="盖上，捂好。"
		keys="移动鼠标 或 方向键     左键 或 E 接住     F "+("先存着" if caught else "妹妹帮忙")+"     X 放回去"
		if stop>0.:keys=""
	d.print_ink(u,note if ttl>.0 else word,Vector2(x,y-77),32 if u.large else 28,CREAM,d.hand,1,4,x*1.834)
	d.print_ink(u,keys,Vector2(x,y-34),26 if u.large else 22,HAZE,d.hand,1,3,x*1.829)
