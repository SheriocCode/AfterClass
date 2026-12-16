extends RefCounted
# Three ways of knowing by touch. What the other person calls a good one
# changes with the dish. There is no correct combination.
const Bed=preload("res://scripts/world/bean_walk.gd")
const GREEN=Color("c8d8ba")
const CORN=Color("f4d395")
const PAPER=Color("f7ead2")
const STOPS=["patch_vine","patch_tomatoes","patch_cabbage"]
const KIND=["黄瓜","西红柿","卷心菜"]
const NOTES=[
	["花还在，捏着有点扎手。","瓜尖勾着，一歪头就能看见。","快黄了。指甲一刮，有股清味儿。"],
	["背面还是青的。","红到把儿这边儿了。","太阳晒过的一面是粉的。"],
	["咚……里头好像隔着半碗水。","嗒、嗒。手一弹就回来。","哗啦。叶儿一片一片碰着响。"]]
const MEAL=[
	["陈小满|你拿手擦什么？","远然|顶花带刺的，你不敢咬。","陈小满|那头给我。你把我的那半截擦白了。"],
	["远然|它长这么弯，是给人留着往车把上挂的。","陈小满|你把车骑过来试试。","远然|在家。","陈小满|那我先当一会儿。","远然|她把食指伸给我，拐弯的时候还给我打了个铃。"],
	["奶奶|黄的那根别扔。切开挖了籽，摊在报纸上。","陈小满|给我一粒行不行？","奶奶|小满，你把这一版连着报纸拿走吧。"],
	["陈小满|这颗还没熟。","远然|奶奶拿报纸一包，放在窗台上。","陈小满|来，把今天的日期露出来，等它红了再看一眼。"],
	["远然|我拿衣服兜着，还是洇出去一小块。","陈小满|站着别动。","远然|她拿根草梗，在那块红的上头比了个把儿。"],
	["陈小满|一边粉的一边黄的，怎么分？","远然|从中间分。","陈小满|你往那头一点儿，我喜欢粉的。"],
	["远然|奶奶不爱买这种。说切开一筐，炒完一碟。","陈小满|可拿手撕的时候响啊。你听。"],
	["陈小满|好沉。","远然|我抱着，我胳膊长。","陈小满|那你好好抱着。","远然|她往我怀里又塞进一台摄像机。"],
	["远然|这棵太小，够谁吃的？","陈小满|我姥姥。她每次就揪两片，够底下卧一个鸡蛋。"]]
var mode=""
var crop=0
var chosen=0
var land
var held=false
var drag=false
var begin_at
var last
var pose=[]
var pressed=0
var age=.0
var twist=.0
var blink=.0
var pnts=[]
var note=""
var release=.0
var hold_time=.0
var screen=Vector2.ZERO
var visible_girl=false
var visible_dog=false

static func valid(r):
	for key in Bed.KEYS:
		if r.has(key) and (not r[key] is int or r[key]<0 or r[key]>2):return false
	if r.has("patch_note") and r.patch_note not in ["post","keep"]:return false
	if r.has("patch_taps") and (not r.patch_taps is int or r.patch_taps<0 or r.patch_taps>3):return false
	if r.has("patch_knot") and (not r.patch_knot is bool or not r.patch_knot or r.get("patch_note","")!="keep"):return false
	return r.get("patch_sound",false) is bool

func begin(g,which):
	crop=which
	land=g.north.land.beds
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	visible_girl=g.girl.visible
	visible_dog=g.north.land.dog.visible
	g.girl.hide()
	g.north.land.dog.hide()
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	land.focus(g,crop)
	project(g)
	chosen=1
	mode="feel"
	held=false
	drag=false
	twist=.0
	blink=.0
	age=.0
	pressed=0
	note=""
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func project(g):
	screen=g.ui.size
	pnts=[]
	for item in land.fruit[crop]:pnts.append(g.eye.unproject_position(Bed.P+land.original[item.name].origin+Bed.OFF[crop]))

func cancel_press():
	held=false
	drag=false
	hold_time=.0

func current():return land.fruit[crop][chosen]

func sound(g):
	if crop==2:
		blink=.313
		g.snd.fx("firmhead" if chosen==1 else ("loosehead" if chosen==0 else "wetleaf"),-10.)
	else:g.snd.fx("wetleaf",-18.,.813+.21*chosen)
	note=NOTES[crop][chosen]
	age=.0
	pressed|=1<<chosen

func swing(g,what):
	if what==chosen:return
	current().transform=land.original[current().name]
	chosen=what
	note=""
	blink=.0
	age=.0
	held=false
	twist=.0

func finish(g,save):
	var r=g.read
	if save:
		r[Bed.KEYS[crop]]=chosen
		g.timeline=MEAL[crop*3+chosen].duplicate()+g.timeline
		if crop==0 and chosen==2:g.pantry.come_in(g)
		if crop==2 and pressed==7:
			r["patch_sound"]=true
			g.timeline.push_front("陈小满|你敲三下都不一样，快录下来，回头放片头。")
		if crop==1 and chosen==1 and r.has("north_bow"):g.timeline.append("远然|水管还在地上。小满说再洗一回吧，这回只洗我。")
		if r.has_all(Bed.KEYS):g.timeline.append("陈小满|你看，饭桌上该有的三个颜色都齐了。")
	else:r.erase(STOPS[crop])
	land.put_back(r)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=visible_girl
	g.north.land.dog.visible=visible_dog
	g.ui.dot=true
	g.ui.game=null
	g.focusing=false
	mode=""
	cancel_press()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func pluck(g):
	if mode!="feel":return
	begin_at=current().transform
	mode="take"
	release=.0
	cancel_press()
	g.snd.fx("breakskin" if crop==1 else "offstem",-12.,1.136 if crop==0 else .726)

func push(g,amount):
	if mode!="feel":return
	twist=clampf(twist+amount,.0,1.)
	if twist>=1.:pluck(g)

func input(g,e,key,click):
	if mode=="take":return
	var ok=key in [KEY_E,KEY_ENTER,KEY_SPACE]
	if mode=="here":
		if ok or click or key in [KEY_F,KEY_X]:finish(g,true)
		return
	if key==KEY_X:
		finish(g,false)
		return
	if key==KEY_F:
		if (pressed&(1<<chosen))==0:sound(g)
		pluck(g)
		return
	if key in [KEY_RIGHT,KEY_D,KEY_DOWN]:swing(g,posmod(chosen+1,3))
	if key in [KEY_LEFT,KEY_A,KEY_UP]:swing(g,posmod(chosen-1,3))
	if (e is InputEventKey and not e.pressed and e.keycode in [KEY_E,KEY_SPACE,KEY_ENTER]) or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed):cancel_press()
	if click or e is InputEventMouseMotion:
		if not drag:
			var nearest=chosen
			for j in 3:
				if pnts[j].distance_to(e.position)<pnts[nearest].distance_to(e.position):nearest=j
			if pnts[nearest].distance_to(e.position)<g.ui.size.y*.219:swing(g,nearest)
			elif click:return
		elif held:
			var delta=e.position-last
			if crop==0:push(g,absf(delta.x)/g.ui.size.y*4.41)
			elif crop==1:push(g,maxf(delta.y,.0)/g.ui.size.y*4.094)
			else:push(g,maxf(-delta.y,.0)/g.ui.size.y*4.311)
		last=e.position
	if ok or click:
		var repeat=pressed&(1<<chosen)
		sound(g)
		held=true
		drag=click
		hold_time=.0
		if repeat:push(g,.352)

func step(g,dt):
	age+=dt
	blink=maxf(.0,blink-dt)
	if mode=="take":
		release=minf(1.,release+dt*1.021)
		var t=smoothstep(.0,1.,release)
		var camera=Bed.HEADS[crop].lerp(Bed.BASKET+Vector3(.103,.624,-.679),t)
		var gaze=Bed.BEDS[crop].lerp(Bed.BASKET,t)
		g.hold_view(Bed.P+camera-Vector3.UP*1.58,Bed.P+gaze,51.)
		var spot=begin_at.interpolate_with(land.dest(crop),t)
		spot.origin+=Vector3(.0,.253,-.203)*sin(t*PI)
		current().transform=spot
		if release==1.:
			mode="here"
			g.snd.fx("wetleaf",-16.,.71)
		return
	if mode!="feel":return
	if screen!=g.ui.size:project(g)
	if held:
		hold_time+=dt
		if hold_time>.245:push(g,dt*1.012)
	if mode!="feel":return
	var item=current()
	item.transform=land.original[item.name]
	match crop:
		0:
			item.rotation.y=twist*1.897
			item.rotation.z=sin(twist*9.789)*.198+(.067*sin(age*16.931)*exp(-age*2.133) if note!="" else .0)
		1:
			for j in 3:
				var leaf=land.shade[j]
				var aside=1.69 if pressed&(1<<j) else (.347 if j==chosen else .017)
				leaf.rotation.z=move_toward(leaf.rotation.z,aside,dt*7.25)
			item.position.y-=twist*.149
			item.rotation.x=twist*.313
		2:
			item.position.y+=twist*.181
			item.scale.y=1.-.217*blink*absf(sin(blink*32.))
			item.rotation.z=.112*twist*sin(age*12.)

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var foot=y-minf(y*.05,39.)
	var keys=""
	var line=""
	match mode:
		"feel":
			var mark=pnts[chosen]+Vector2(0.,y*[.153,.083,.103][crop])
			u.draw_arc(mark,29.,.707,2.396,18,GREEN,1.811,true)
			if twist>.0:u.draw_arc(mark,29.,.707,.707+twist*1.689,18,CORN,3.641,true)
			if blink>.0:
				for j in 2:u.draw_arc(pnts[chosen],(.314-blink)*146.+36.+j*11.,-.167,1.196,23,Color(PAPER,blink*2.),1.333,true)
			line=["陈小满    你挑一根，我替你扶着架。","陈小满    撩开叶子，看看背阴这一面。","陈小满    挨个敲一下。听，实的响得短。"][crop]
			if note!="":line=note
			keys=["轻点摸刺，左右搓着摘","轻点拨叶，向下拉果子","轻点听声，向上提起"][crop]+"    ← → 换    E 轻试 / 按住摘    X 放回"
		"take":line=["远然    完了，衣服又让它挂住了。","远然    手轻点。","远然    这棵抵我两个脑袋。"][crop]
		"here":
			line="篮子里多了"+["一根黄瓜。","一个西红柿。","一棵卷心菜。"][crop]
			keys="E 放下篮子"
	u.draw_texture_rect(u.grad,Rect2(0,y-157.,x*2,158.),false,Color(1.,1.,1.,.971))
	d.print_ink(u,line,Vector2(x,foot-43.),28 if u.large else 25,PAPER,d.hand,1,4,x*1.828)
	if keys!="":d.print_ink(u,keys,Vector2(x,foot),23 if u.large else 21,GREEN,d.hand,1,3,x*1.903)
