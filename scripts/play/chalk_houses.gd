extends RefCounted
# Foot numbers stay in chalk-space even when the shoes turn around.
# Broken tile on a single square: hop over that row. On a split one:
# balance on the unoccupied side. No timer or losing the whole run.
const Yard=preload("res://scripts/world/flour_yard.gd")
const NUMBERS=[[1],[2],[3,4],[5],[6,7],[8]]
const VIEW=Vector3(1.19,4.257,18.471)
const LOOK=Vector3(-2.318,.0,18.437)
const LABELS=["","一","二","三","四","五","六","七","八"]
const LETTERS=["","一号。一个人住。","二号。一人一扇窗。","三号。我占了没晒着太阳那边。","四号。挨着卖冰棍的窗。","五号。我的房顶会漏雨。","六号。从两家墙上都够得着杏。","七号。七路正好到门口。","八号。八号挨着天。"]
const LINE_VARIANTS={"door":["远然|%s",LETTERS]}
var area
var pose=[]
var mode=""
var tile=2
var hand=0
var assisted=false
var path=[]
var feet=[]
var pick=[]
var age=.0
var dtick=.0
var release=.0
var slight=.0
var words=""
var from=[]
var toward=[]
var start=.0
var tilt=.0

static func itinerary(number):
	var steps=[]
	for i in range(NUMBERS.size()):
		var row=NUMBERS[i]
		if row==[number]:continue
		var side=0
		if row.size()==2:side=1 if row[0]==number else (-1 if row[1]==number else 2)
		steps.append([i,side,false])
	var back=steps.duplicate(true)
	back.reverse()
	steps.append([6,2,true])
	for step in back:
		step[2]=true
		steps.append(step)
	steps.append([-1,2,true])
	return steps

static func legal(step,foot):
	return abs(foot)==1 if step[1]==0 else (foot==0 if step[1]==2 else foot==step[1])

static func valid(r):
	if r.has("town_hop"):
		var n=r.town_hop
		if not n is int or n<1 or n>8 or r.has("town_stone"):return false
		if r.get("town_lead") not in ["left","right"] or not r.get("town_help") is bool:return false
	elif r.has("town_lead") or r.has("town_help"):return false
	if r.has("town_stone"):
		var a=r.town_stone
		if not a is Dictionary or not a.get("tile") is int or a.tile<1 or a.tile>8:return false
		if not a.get("feet") is Array:return false
		var road=itinerary(a.tile)
		if a.feet.size()>=road.size():return false
		for j in a.feet.size():
			var v=a.feet[j]
			if not v is int or not legal(road[j],v):return false
	return true

static func square(no):
	for j in NUMBERS.size():
		var a=NUMBERS[j]
		if no in a:return Yard.row(j,0 if a.size()==1 else (1 if a[1]==no else -1))
	return Yard.STONE

static func landing(step,foot):
	var centre=Yard.TWO if step[0]<0 else Yard.row(step[0])
	if step[0]==6:centre.x+=.106
	var split=step[0] in [2,4]
	var side=0 if not split or step[1]==2 else foot
	var reverse=-1 if step[2] else 1
	var gap=reverse*(Yard.HALF if step[1]==2 and split else .138)
	centre.z-=Yard.HALF*side
	var result=[]
	for k in [-1,1]:
		var point=centre
		if not foot:point.z-=k*gap
		elif k*reverse!=foot:
			point+=Vector3(reverse*.19,.153,-k*reverse*.141)
		result.append(point)
	return result

func begin(g):
	area=g.town.south.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.transform]
	g.girl.stand(false)
	g.girl.position=Yard.P+Vector3(-3.188,.023,16.354)
	g.girl.rotation.y=.416
	g.girl.update_contact()
	g.hold_view(Yard.P+VIEW-Vector3.UP*1.58,Yard.P+LOOK,53.)
	pick.clear()
	for n in range(1,9):pick.append(g.eye.unproject_position(Yard.P+square(n)))
	mode="choose"
	tile=2
	feet=[]
	age=.0
	dtick=.0
	slight=.0
	release=.0
	assisted=false
	words=""
	area.tile.position=Yard.STONE
	area.tile.rotation=Vector3.ZERO
	if g.read.has("town_stone"):
		var saved=g.read.town_stone
		tile=saved.tile
		feet=saved.feet.duplicate()
		area.tile.position=square(tile)
		mode="wait"
	path=itinerary(tile)
	var previous=landing(path[feet.size()-1],feet[-1]) if feet else landing([-1,2,false],0)
	for j in 2:
		area.slippers[j].show()
		area.slippers[j].position=previous[j]
		area.slippers[j].rotation.y=PI if feet and path[feet.size()-1][2] else .0
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	g.ui.date_time=.0
	g.ui.hint_time=.0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():pass

func throw_tile(g):
	mode="throw"
	path=itinerary(tile)
	dtick=.0
	g.snd.fx("paper",-17.,1.247)

func reset(g):
	feet=[]
	assisted=false
	mode="choose"
	area.tile.position=Yard.STONE
	area.tile.rotation=Vector3.ZERO
	var here=landing([-1,2,false],0)
	for j in 2:
		area.slippers[j].position=here[j]
		area.slippers[j].rotation=Vector3.ZERO
	g.snd.fx("tile_land",-15.,1.34)
	words=""
	slight=.0

func input(g,e,key,click):
	if key==KEY_X:
		close(g,false)
		return
	if key==KEY_F:
		assisted=true
		if mode=="choose":throw_tile(g)
		return
	if mode=="choose":
		if key in [KEY_LEFT,KEY_A,KEY_DOWN,KEY_S]:tile=posmod(tile-2,8)+1
		if key in [KEY_RIGHT,KEY_D,KEY_UP,KEY_W]:tile=posmod(tile,8)+1
		if key>=KEY_1 and key<=KEY_8:tile=key-KEY_1+1
		if click or e is InputEventMouseMotion:
			var dist=g.ui.size.y*.084
			var choice=0
			for j in 8:
				var d=pick[j].distance_to(e.position)
				if d<dist:
					choice=j+1
					dist=d
			if choice:tile=choice
			elif click:return
		if click or key in [KEY_E,KEY_ENTER,KEY_SPACE]:throw_tile(g)
		return
	if mode=="done":
		if key in [KEY_E,KEY_ENTER,KEY_SPACE] or click:close(g,true)
		return
	if mode!="wait":return
	if key in [KEY_R,KEY_BACKSPACE]:
		reset(g)
		return
	if click:
		var x=e.position.x/g.ui.size.x
		jump(g,-1 if x<.375 else (1 if x>.625 else 0))
	elif key in [KEY_A,KEY_LEFT]:jump(g,-1)
	elif key in [KEY_RIGHT,KEY_D]:jump(g,1)
	elif key in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_DOWN,KEY_S]:jump(g,0)

func hint(step):
	var split=step[1]
	if split==-1:return "右边有瓦片，用左脚。"
	if split==1:return "左边有瓦片，用右脚。"
	if split==2:
		if step[0]==6:return "到屋顶了。双脚落地，转个身。"
		if step[0]<0:return "两只脚一块儿跳回来。"
		return "两间挨着，两脚分开。"
	return "单脚落地。左右脚都行。"

func jump(g,foot):
	var next=path[feet.size()]
	if not legal(next,foot):
		words="陈小满    "+hint(next)
		slight=1.473
		g.snd.fx("chalk_step",-19.,1.69)
		return
	mode="jump"
	from=[area.slippers[0].position,area.slippers[1].position]
	start=area.slippers[0].rotation.y
	tilt=PI if next[2] else .0
	toward=landing(next,foot)
	dtick=.0
	release=.438 if not assisted else .293
	if from[0].distance_to(toward[0])>1.1:release+=.128
	hand=foot
	slight=.0

func step(g,dt):
	age+=dt
	dtick+=dt
	slight=move_toward(slight,.0,dt)
	if mode=="throw":
		var a=minf(1.,dtick/.646)
		area.tile.position=Yard.STONE.lerp(square(tile),a)+Vector3.UP*.455*4.*a*(1.-a)
		area.tile.rotation=Vector3(.0,.381*a,TAU*a)
		if a>=1.:
			g.snd.fx("tile_land",-13.,1.12)
			mode="wait"
			dtick=.0
	elif mode=="jump":
		var t=minf(1.,dtick/release)
		for i in 2:
			var shoe=area.slippers[i]
			var a=clampf((t-.041*i)/(1.-.041*i),.0,1.)
			shoe.position=from[i].lerp(toward[i],smoothstep(.0,1.,a))+Vector3.UP*(.252+.044*i)*4.*a*(1.-a)
			shoe.rotation=Vector3(.047*sin(PI*a),lerpf(start,tilt,a),.264*sin(TAU*a))
		if t>=1.:
			g.snd.fx("chalk_step",-10.,.925 if hand else 1.126)
			feet.append(hand)
			dtick=.0
			mode="wait" if feet.size()<path.size() else "done"
			if mode=="done":area.tile.position=Yard.STONE
	elif mode=="wait" and assisted and dtick>.092:
		var kind=path[feet.size()][1]
		jump(g,0 if kind==2 else ((1 if feet.size()%2 else -1) if not kind else kind))
	elif mode=="done" and assisted and dtick>1.421:close(g,true)

func close(g,keep):
	for shoe in area.slippers:shoe.hide()
	area.tile.position=Yard.STONE
	area.tile.rotation=Vector3.ZERO
	g.girl.transform=pose[3]
	g.girl.stand(true)
	g.girl.update_contact()
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.read.erase("south_chalk")
	g.read.erase("town_stone")
	if keep or mode=="done":
		g.read["town_hop"]=tile
		g.read["town_lead"]="left" if feet[0]<0 else "right"
		g.read["town_help"]=assisted
		g.timeline=[LINE_VARIANTS.door[0]%LETTERS[tile]]+g.story.south_ink.duplicate(true)
		g.town.south.recall(g,"south_ink")
	elif mode not in ["choose","throw"]:
		g.read["town_stone"]={"tile":tile,"feet":feet.duplicate()}
	mode=""
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var c=Color("ffe3a4")
	var s="先扔块瓦片，落在哪间，哪间就是你的。"
	var keys="鼠标点格子，或左右选、E 扔    F 小满带着跳    X 歇一会儿"
	if mode=="choose":
		var p=pick[tile-1]
		var n=y*.022
		p.x-=n*1.97+.27*n*sin(4.*age)
		var curve=PackedVector2Array([p+Vector2(-n,-n*.67),p,p-Vector2(n,-n*.53)])
		u.draw_polyline(curve,Color("342817c3"),6.,true)
		u.draw_polyline(curve,c,2.5,true)
		s=LABELS[tile]+"号    "+s
	elif mode=="done":
		s=LABELS[tile]+"号归你了。"
		keys="E 拾起瓦片"
	elif mode=="throw":
		s="陈小满    哎，别扔太远。"
		keys=""
	else:
		var step_data=path[feet.size()]
		s=words if slight>0 else hint(step_data)
		keys="左脚 A    双脚 空格    右脚 D     ·     R 重扔    F 一起跳    X 歇会儿" if not assisted else "陈小满    跟着我。        X    歇会儿"
		if not assisted:
			for i in [-1,0,1]:
				var hue=c if legal(step_data,i) else Color("e6e5d6a1")
				var at=Vector2(x+x*.586*i,y*.637)
				d.print_ink(u,["左 脚","双 脚","右 脚"][1+i],at,23,hue,d.hand,1,3)
	u.draw_texture_rect(u.grad,Rect2(.0,y-162.,2.*x,163.),false,Color(1.,1.,1.,.964))
	d.print_ink(u,s,Vector2(x,y-82.),30 if u.large else 27,Color("ffebc2"),d.hand,1,3,x*1.79)
	d.print_ink(u,keys,Vector2(x,y-39.),23 if u.large else 20,Color("d9e2d6"),d.hand,1,3,x*1.84)
