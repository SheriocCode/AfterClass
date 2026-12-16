extends RefCounted
# Roots are directly under the four remaining yellow leaves. Uncovered
# stones, the lost marble and the half eaten by a parent all survive loading.
const Hill=preload("res://scripts/world/terrace.gd")
const ROOTS=(1<<1)|(1<<4)|(1<<7)|(1<<10)
const MARBLE=1<<2
const ALL=(1<<12)-1
const INK=Color("f8e7c6")
const SUN=Color("f6cc86")
const MILK=Color("c6d9cf")
var mode=""
var land
var stage=""
var pose=[]
var aim=0
var clock=.0
var press=false
var timer=.0
var note=""
var spread=.0
var taken=[]
var keep_mask=0
var turn=0
var peel=.0
var to_angle=.0
var heat=[]
var helped=false
var starting=Vector2.ZERO
var oil=[]
var steam=[]
var steam_on=false
var closest=Vector2.ZERO
var nibs=[]
var ash_at

static func valid(r):
	var bits=r.get("field_loam",0)
	if not bits is int or bits<0 or bits>ALL:return false
	var pick=r.get("field_hot",-1)
	if not pick is int or pick< -1 or pick>2:return false
	if r.has("field_hot") and pick<0:return false
	if not r.get("field_half","") in ["","him","her"]:return false
	if r.has("field_half")!=(pick>=0):return false
	return r.get("field_sour",false) is bool and r.get("field_goose",false) is bool

func begin(g,id):
	mode=id
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	land=g.field.land
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	taken=[]
	keep_mask=g.read.get("field_loam",0)
	clock=.0
	timer=.0
	press=false
	helped=false
	steam_on=false
	spread=.0
	aim=1
	reframe(g,id)
	if id=="dig":
		stage="find"
		if lifted(aim):next_clod(aim)
	else:
		stage="choose"
		if steam.is_empty():
			for i in 12:steam.append(land.haze(g.room,Hill.ASH,Vector3.ONE,Color(.97,.951,.874,.0)))
			for i in 3:oil.append(land.haze(g.room,Vector3.ZERO,Vector3(.049,.013,.035),Color(.973,.647,.283,.0)))
		heat=[.0,.0,.0,.0]
		turn=0
		peel=.0
		to_angle=.0
	targets(g)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func reframe(g,id):
	var at=Hill.ROW+Vector3(.0,1.261,.371) if id=="dig" else Hill.ASH+Vector3(.0,.953,.923)
	var to=Hill.ROW+Vector3(.0,.115,.047) if id=="dig" else Hill.ASH+Vector3(.0,.148,.097)
	g.hold_view(Hill.P+at-Vector3.UP*1.58,Hill.P+to,56. if id=="dig" else 48.)

func targets(g):
	nibs.clear()
	for i in (12 if mode=="dig" else 3):
		var point=land.heap[i].origin+Vector3.UP*.133 if mode=="dig" else land.parts["Baked"+str(i)].position
		nibs.append(g.eye.unproject_position(Hill.P+point))
	closest=nibs[aim]

func lifted(i):return keep_mask&(1<<i)!=0

func next_clod(i):
	for j in 12:
		var spot=posmod(i+j+1,12)
		if lifted(spot):continue
		aim=spot
		return

func mark(text,stay=2.16):
	timer=stay
	note=text

func lift(g):
	if lifted(aim):return
	keep_mask|=1<<aim
	taken.append([aim,.0])
	g.snd.fx("turnsoil",-12.,.826+.089*(aim%5))
	if ROOTS&(1<<aim):
		mark("父亲    别提着根抖啊，底下还带了个小的。")
		if keep_mask&ROOTS==ROOTS:mark("远然    一窝两个。咱家一人两个，正好。")
	elif aim==2:
		g.snd.fx("lit",-15.,.873)
		mark("远然    ……蓝的！爸，去年那颗玻璃球！",3.)
	elif aim==6:mark("远然    土疙瘩。外头那层皮跟真的一模一样。")
	else:mark("父亲    那撮叶子，看见没？顺着秧子走。",1.37)
	if keep_mask==ALL:
		stage="found"
		clock=.0

func cancel_press():
	press=false

func select_at(g,p):
	var distance=g.ui.size.y*(.179 if mode=="dig" else .236)
	for j in nibs.size():
		var d=nibs[j].distance_to(p)
		if d<distance:
			aim=j
			distance=d
	return nibs[aim].distance_to(p)<distance+.002

func input(g,e,key,click):
	var confirm=key in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]
	var left=key in [KEY_LEFT,KEY_A]
	var right=key in [KEY_RIGHT,KEY_D]
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		press=click
		if press:starting=e.position
	if e is InputEventKey and e.keycode in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]:press=e.pressed
	if mode=="dig":
		if key in [KEY_X,KEY_F] or (stage=="found" and (confirm or click) and clock>.423):
			finish(g,true)
			return
		if stage=="found":return
		if left or right:aim=floori(aim/4.)*4+posmod(aim%4+(1 if right else -1),4)
		if key in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:aim=posmod(aim+(4 if key in [KEY_DOWN,KEY_S] else -4),12)
		if key==KEY_TAB:next_clod(aim)
		if e is InputEventMouseMotion or click:
			if select_at(g,e.position) and press:lift(g)
		elif confirm:
			if lifted(aim):next_clod(aim)
			lift(g)
		return
	if key==KEY_X and stage!="split":
		finish(g,false)
		return
	match stage:
		"choose":
			if left or right:aim=posmod(aim+(1 if right else -1),3)
			if e is InputEventMouseMotion or click:
				if not select_at(g,e.position):return
			if confirm or click or key==KEY_F:
				stage="bake"
				helped=key==KEY_F
				clock=.0
				ash_at=land.parts["Baked"+str(aim)].position
				g.snd.fx("coals",-19.,1.241)
		"bake":
			if key==KEY_F:helped=true
			if left or right or confirm or click:rotate_spud(g,-1 if left else 1)
		"crack":
			if e is InputEventMouseMotion and press:spread=maxf(spread,minf(1.,absf(e.position.x-starting.x)/(g.ui.size.x*.164)))
			if left or right or key==KEY_F or confirm or click:spread=minf(1.,spread+(.991 if key==KEY_F else .236))
		"split":
			if (confirm or click) and clock>.514:finish(g,true)

func rotate_spud(g,direction):
	if absf(to_angle-peel)>.105:return
	turn=posmod(turn+direction,4)
	to_angle+=direction*PI*.5
	g.snd.fx("turnsoil",-21.,1.552)
	if heat[turn]>=1.:mark("父亲    这面已经好了，翻个生的过来。",1.36)

func dig_step(dt):
	for i in range(taken.size()-1,-1,-1):
		var action=taken[i]
		var j=action[0]
		var bit=land.marks[j]
		if j==2:land.stones[j].position.y=land.heap[j].origin.y+.052*smoothstep(.06,.52,action[1])
		action[1]=minf(1.,action[1]+dt*1.71)
		var t=action[1]
		var arc=sin(PI*t)
		bit.position=land.heap[j].origin+Vector3((-.69 if j%4<2 else .694)*t,.283*arc-.099*t,.128*arc)
		bit.rotation=Vector3(-1.77*t,.713*arc,1.74*t)
		bit.scale=Vector3.ONE*(1.-smoothstep(.6,1.,t)*.964)
		if t>=1.:
			bit.hide()
			taken.remove_at(i)

func bake_step(g,dt):
	var t=land.parts["Baked"+str(aim)]
	if stage=="choose":return
	if stage=="bake":
		peel=move_toward(peel,to_angle,dt*6.714)
		var turned=absf(peel-to_angle)
		t.rotation.x=peel
		t.position.y=ash_at.y+sin(turned)*.043
		var prev=heat[turn]
		if turned<.118:heat[turn]=minf(1.,prev+dt*(1.27 if helped else .915))
		if prev<1. and heat[turn]>=1.:
			g.snd.fx("lit",-23.,1.53-.169*heat.count(1.))
			g.snd.fx("coals",-22.,1.677)
		if heat.count(1.)==4:
			stage="crack"
			press=false
			timer=.0
			clock=.0
		elif helped and prev==1. and turned<.125:rotate_spud(g,1)
	if stage=="crack":
		if press and clock>.287:spread=minf(1.,spread+dt*.924)
		if spread>.978:
			stage="split"
			g.snd.fx("snip",-19.,.736)
			g.snd.fx("lit",-16.,.578)
			clock=.0
			spread=1.
		var point=Hill.ASH+Vector3(.0,.324,.311)
		t.position=ash_at.lerp(point,smoothstep(.0,.411,clock))
	if stage in ["crack","split"]:
		if spread>.061:
			t.hide()
			var pivot=Hill.ASH+Vector3(.0,.324,.311)
			for k in [-1,1]:
				var half=land.parts.HalfLeft if k<0 else land.parts.HalfRight
				half.show()
				half.position=pivot+Vector3(k*(.073+.127*spread),.036*sin(spread*PI),.0)
				half.rotation=Vector3(.17*spread,k*.812*spread,-k*.646*spread)
	steam_on=stage!="bake" or heat[turn]>.74
	var point=t.position if stage=="bake" else Hill.ASH+Vector3(.0,.324,.311)
	for j in steam.size():
		var a=fposmod(land.time*1.114+.181*j,1.)
		var s=steam[j]
		var radius=.055+.128*a
		s.scale=Vector3(radius,.079+.139*a,radius)
		s.position=point+Vector3(.048*sin(j*2.381+land.time*2.)+.155*a+.143*spread*(-1 if j%2 else 1),.041+.347*a,.031*cos(2.32*j))
		s.material_override.albedo_color=Color(.972,.932,.818,(.143 if steam_on else .007)*sin(PI*a))
	for j in oil.size():
		var q=oil[j]
		q.position=point+Vector3((j-1)*.053,.095,.017)
		q.material_override.albedo_color=Color(1.,.758,.443,.461*heat[turn] if stage=="bake" else 0.)

func step(g,dt):
	timer=maxf(.0,timer-dt)
	clock+=dt
	targets(g)
	if mode=="dig":dig_step(dt)
	else:bake_step(g,dt)

func finish(g,keep):
	var ret=[]
	if mode=="dig":
		var prev=g.read.get("field_loam",0)
		g.read["field_loam"]=keep_mask
		if keep_mask!=prev:
			if (keep_mask&ROOTS) and not (prev&ROOTS):
				ret+=["父亲|看着挺像咱爷俩。","远然|底下那个小土豆想跑，白白的一根须子拴着它。"]
			if (keep_mask&MARBLE) and not (prev&MARBLE):
				ret+=["远然|去年跟我妹说，埋一颗玻璃球，来年能长一串。","父亲|听，里头响。","远然|他往我兜里又塞了一颗。两个一碰，当啷。"]
		elif keep_mask==0:g.read.erase("field_furrow")
	else:
		for bit in steam+oil:bit.material_override.albedo_color=Color.TRANSPARENT
		if keep:
			g.read["field_hot"]=aim
			ret=g.story.field_share.duplicate(true)
		else:g.read.erase("field_coals")
	land.update_objects(g.read)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	g.timeline=ret+g.timeline
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	mode=""
	g.advance()

func underline(u,pos):
	var width=u.size.y*.048
	var pts=PackedVector2Array([pos+Vector2(-width,0),pos+Vector2(-width*.113,3.),pos+Vector2(width*.967,-.715)])
	u.draw_polyline(pts,Color("362820a6"),4.,true)
	u.draw_polyline(pts,SUN,2.,true)

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var h=y-minf(y*.051,39.)
	var line=""
	var keys=""
	match stage:
		"find":
			underline(u,closest+Vector2.DOWN*y*.049)
			line="父亲    找枯秧。底下一窝，最少两个。"
			if keep_mask&ROOTS==ROOTS:line="远然    小的全刨出来了。那年我把玻璃球埋哪儿了？"
			if keep_mask&ROOTS==ROOTS and keep_mask&MARBLE:line="远然    去看看爸爸烤得怎么样了。"
			keys="左键划过土堆    或方向键选、E 翻土    F 先去别处"
		"found":
			line="远然    嘿，正好够装一兜。"
			keys="E 抖抖袖口"
		"choose":
			underline(u,closest+Vector2.DOWN*y*.094)
			line="远然    我每回都想挑个长得像什么东西的。"
			keys="点一颗或 ← → 选、E 照看    F 跟着爸爸烤    X 起身"
		"bake":
			if helped:line="父亲    看，转半圈。那头再来一下。"
			elif heat[turn]>=1.:line="父亲    白气冒出来了！给它翻个面。"
			else:line="父亲    再听一听。响了一声才该翻。"
			keys="左键或 ← → 翻面    F 让爸爸接手    X 先起来"
			if helped:keys="等一会儿，爸爸正翻着。    X 起身"
			# Four pencil strokes only show sides already touching the ash.
			for j in 4:
				var a=PI*.5*j-.901-peel
				var c=SUN if heat[j]==1. else Color(INK,.696 if j==turn else .314)
				var radius=y*.125
				u.draw_arc(closest,radius,a,a+.299+heat[j]*.854,12,c,2.67 if j==turn else 1.88,true)
		"crack":
			line="父亲    妈妈叫我给你留着这一下。"
			keys="按住空格或用鼠标向两边掰    也可连按 E"
		"split":
			line="远然    爸，你听见了吗？"
			keys="E 分一半"
	if timer>.0:line=note
	u.draw_texture_rect(u.grad,Rect2(0,y-152.,x*2,153.),false,Color(1.,1.,1.,.976))
	d.print_ink(u,line,Vector2(x,h-44.),28 if u.large else 25,SUN if stage in ["found","split"] else INK,d.hand,1,4,x*1.82)
	d.print_ink(u,keys,Vector2(x,h),23 if u.large else 21,MILK,d.hand,1,3,x*1.878)
