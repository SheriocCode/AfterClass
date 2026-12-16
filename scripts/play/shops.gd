extends RefCounted
# The pointer is projected onto the table in the scene. Keyboard movement
# and the optional second pair of hands use the same bowl, drops and wood.
const Street=preload("res://scripts/world/town_lane.gd")
const P=Street.P
const MOTIF=["一条小鱼","一间屋","一只风筝","一朵牵牛花"]
const PAIR=[2,3,0,1]
const COMMENT=[
	"陈小满    鱼在水里。给我做个天上飞的吧。",
	"陈小满    窗户这么空，给它种点什么。",
	"陈小满    天上有风筝了，水里差一条。",
	"陈小满    嗯。爬到屋顶，说不定还要高。"]
const TOGETHER=[
	"陈小满|把风筝线系在鱼尾巴上，这两块谁也别想单买。",
	"陈小满|我的那朵种在你家窗户底下。等开学了，正好爬到窗台。",
	"陈小满|你在天上占那么大地方，我的小鱼得往上游一点。",
	"陈小满|你家牵牛花慢点儿长，等我给它盖个房子。"]
const LEAVING=[
	"远然|姑父问，鱼咋还有根线？小满说您看错了，这边是风筝。",
	"远然|她把两块饼挨着放好。院里的花刚好够到窗户。",
	"远然|车一颠，风筝从天上掉下来，落在了鱼背上。",
	"远然|小满捂着包月饼的纸。她说一松手，花就要长到外头了。"]
const LATER=[
	"远然|月饼纸上那条鱼，尾巴后头还拖着小满画的风筝线。",
	"远然|那天小满在窗台上画了个盆。谁都没想到，它到今天还在开花。",
	"远然|这页我放反了？怎么天上有鱼，水里倒飘着一只风筝。",
	"远然|小满在饼盒上画了一座房子。我后来拿它装花籽。"]
const PLANE=Plane(Vector3.BACK,-2.785)
var lane
var mode=""
var stage=""
var pose=[]
var held={}
var first
var second
var mark
var spin
var clock
var wobble
var height
var release
var drop_x
var bowl
var wants
var count
var missed
var helped
var caption
var seconds
var taps
var partner=[]
var extra
var points=[]

static func valid(r):
	for field in ["town_cake","town_turn"]:
		var n=r.get(field,0)
		if not n is int or n<0 or n>3:return false
	if r.has("town_turn")!=r.has("town_cake"):return false
	return r.get("town_music","") in ["","two","sleeve","clear"] and r.get("town_reply","") in ["","pin","call"]

func table(g):
	lane=g.town.lane
	if not is_instance_valid(extra):
		extra=lane.parts.NewCake.duplicate()
		extra.name="SecondCake"
		lane.root.add_child(extra)
		extra.position=Street.BOARD+Vector3.RIGHT*.232
		for j in 4:
			var q=lane.seals[j].duplicate()
			partner.append(q)
			lane.root.add_child(q)
			q.position=extra.position+Vector3.UP*.102
	first=g.read.get("town_cake",-1)
	spin=g.read.get("town_turn",0)
	cakes(2 if first>=0 else 0)
	count=3 if g.read.has("town_music") else 0
	bowl=.0
	china()

func cakes(n):
	var a=lane.parts.NewCake
	lane.parts.MoonPress.hide()
	lane.parts.Dough.visible=n<2
	lane.parts.Dough.scale=Vector3.ONE
	lane.parts.Dough.position.x=Street.BOARD.x+(.232 if n==1 else .0)
	a.visible=n>0
	a.position=Street.BOARD+Vector3.LEFT*.232
	extra.visible=n>1
	for j in 4:
		lane.seals[j].position=a.position+Vector3.UP*.102
		lane.seals[j].visible=n>0 and j==first
		lane.seals[j].rotation.y=spin*PI*.5
		partner[j].visible=n>1 and j==PAIR[first]
		partner[j].rotation.y=-spin*PI*.5

func china():
	lane.parts.BlueChina.position.x=Street.BEAM.x+bowl
	lane.parts.MilkInside.position.x=Street.BEAM.x+bowl
	var radius=.65+count*.096
	lane.parts.MilkInside.scale=Vector3(radius,1.,radius)
	lane.parts.MilkInside.position.y=.703+.017*count

func begin(g,id):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	g.girl.hide()
	held.clear()
	mode=id
	clock=.0
	seconds=.0
	helped=false
	if mode=="drip":
		g.hold_view(P+Vector3(-10.37,1.206,-1.638)-Vector3.UP*1.58,P+Vector3(-10.37,1.022,-2.785),61.)
		lane.stop_swing=true
		stage="wait"
		bowl=.0
		wants=.0
		wobble=.0
		count=0
		missed=0
		release=.82
		lane.bead.hide()
		china()
	else:
		g.hold_view(P+Vector3(-2.56,1.645,-2.198)-Vector3.UP*1.58,P+Vector3(-2.56,.906,-2.729),54.)
		choose(g,0)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func choose(g,j):
	first=j
	spin=0
	second=false
	mark=first
	cakes(0)
	stage="choose"
	clock=.0
	points=[]
	for q in lane.ready_marks:points.append(g.eye.unproject_position(q.global_position))

func cancel_press():
	held.clear()

func say(s,t=2.):
	caption=s
	seconds=t

func finish(g,save):
	var ret=[]
	if mode=="drip":
		lane.stop_swing=false
		lane.bead.show()
		if save:
			g.read["town_music"]="two" if helped else ("sleeve" if missed else "clear")
			ret=["陈小满|他在对街能听见吗？","远然|谁？","陈小满|算了，咱俩再敲一遍。"]
			if g.read.has("town_doctor"):ret=["陈小满|当，当，嗒。最后这一下，我小时候从诊所回你。","远然|我还一直当是卖豆腐的叫我别敲了。"]
			if helped:ret.push_front("远然|两只手挨得太近，她把小拇指缩回袖子里去了。")
			elif missed:ret.push_front("陈小满|我就知道。袖子比碗接得多。")
			else:ret.push_front("远然|白沫正好盖到最上头那圈花。")
	elif save:
		g.read["town_cake"]=first
		g.read["town_turn"]=spin
		ret=[TOGETHER[first],"婶子|还烤不烤了？你俩再挪挪，该把我这案板拼满了。"]
		if spin==2:ret.insert(1,"远然|我把案板转给她看。她说不许再转，就要倒着的。")
	mode=""
	table(g)
	g.girl.visible=pose[3]
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.ui.dot=true
	g.ui.game=null
	g.focusing=false
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.timeline=ret+g.timeline
	g.advance()

func input(g,ev,key,click):
	if key==KEY_X:
		finish(g,false)
		return
	var press=key in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]
	if stage=="both":
		if (press or click) and clock>.318:finish(g,true)
		elif key==KEY_Z and mode=="press":choose(g,first)
		return
	if mode=="drip":
		if key==KEY_F:helped=true
		if ev is InputEventKey and not ev.echo:
			if ev.pressed:held[ev.keycode]=true
			else:held.erase(ev.keycode)
		if ev is InputEventMouseMotion or click:
			var aim=PLANE.intersects_ray(g.eye.global_position-P,g.eye.project_ray_normal(ev.position))
			if aim!=null:wants=clampf(aim.x-Street.BEAM.x,-.779,.779)
		return
	if stage=="choose":
		if key in [KEY_D,KEY_RIGHT,KEY_A,KEY_LEFT]:
			choose(g,posmod(first+(1 if key in [KEY_D,KEY_RIGHT] else -1),4))
			g.snd.fx("tick",-24.,.748+first*.147)
		if ev is InputEventMouseMotion or click:
			for j in 4:
				var p=g.eye.unproject_position(lane.ready_marks[j].global_position)
				if p.distance_to(ev.position)<g.ui.size.y*.151:
					if first!=j:choose(g,j)
					if click:return
		if key in [KEY_F,KEY_W,KEY_UP]:spin=posmod(spin+1,4)
		if press or click:put_down(g)
	elif stage=="pass" and (press or click):
		second=true
		mark=PAIR[first]
		put_down(g)
	elif stage=="knock" and (press or click):
		taps+=1
		clock=.0
		g.snd.fx("knock",-14.,1.212+taps*.208)
		if taps>=2:stage="lift"

func put_down(g):
	clock=.0
	taps=0
	stage="down"
	lane.parts.MoonPress.show()
	g.snd.fx("slide",-21.,1.552)
	move_press(.0)

func move_press(progress):
	var tool=lane.parts.MoonPress
	var off=.232 if second else .0
	var plant=Street.BOARD+Vector3(off,.097,.0)
	var side=lane.ready_marks[mark].position+Vector3.UP*.053
	tool.position=side.lerp(plant,progress)+Vector3.UP*.217*sin(PI*progress)
	tool.rotation.y=spin*(1. if not second else -1.)*.5*PI*progress
	tool.rotation.z=.196*sin(progress*TAU)
	var squeeze=smoothstep(.86,1.,progress)
	lane.parts.Dough.scale=Vector3(1.+.163*squeeze,1.-.36*squeeze,1.+.163*squeeze)

func step(g,dt):
	seconds=maxf(.0,seconds-dt)
	clock+=dt
	if stage=="both":return
	if mode=="drip":
		drip(g,dt)
		return
	match stage:
		"down":
			move_press(smoothstep(.0,.781,clock))
			if clock>=.781:
				stage="knock"
				clock=.0
				g.snd.fx("paddle",-21.,.686)
		"knock":
			if taps:
				var t=minf(1.,clock*4.2)
				lane.parts.MoonPress.rotation.z=.173*sin(TAU*t)*(1.-t)
		"lift":
			var t=smoothstep(.0,.661,clock)
			var tool=lane.parts.MoonPress
			tool.rotation.z=-.217*sin(t*PI)
			tool.position.y=Street.BOARD.y+.097+.468*t
			if clock>=.196:
				cakes(2 if second else 1)
				if not second:
					var offset=.232*(1.-smoothstep(.227,.66,clock))
					lane.parts.NewCake.position.x+=offset
					lane.seals[first].position.x+=offset
				tool.show()
			if t>=1.:
				tool.hide()
				stage="both" if second else "pass"
				clock=.0

func drip(g,dt):
	var shift=float(held.has(KEY_D) or held.has(KEY_RIGHT))-float(held.has(KEY_A) or held.has(KEY_LEFT))
	if shift!=.0:wants=clampf(bowl+shift*1.193*dt,-.779,.779)
	wobble+=dt*(1.737 if not helped else 1.429)
	var angle=.397*sin(wobble)
	var tip=Street.BEAM+Vector3(1.182*sin(angle),-1.182*cos(angle),.0)
	lane.parts.CheeseCloth.rotation.z=angle
	if helped:wants=tip.x-Street.BEAM.x if stage=="wait" else drop_x
	bowl=move_toward(bowl,wants,dt*1.923)
	china()
	if stage=="wait":
		lane.bead.visible=clock>release-.436
		lane.bead.position=tip
		lane.bead.scale=Vector3(.043,.069,.044)*clampf((clock-release+.436)*3.,.2,1.)
		if clock>=release:
			height=tip.y
			drop_x=tip.x-Street.BEAM.x
			stage="fall"
			clock=.0
	else:
		var y=height-3.15*clock*clock
		lane.bead.position=Vector3(Street.BEAM.x+drop_x,y,Street.BEAM.z)
		var hit=absf(bowl-drop_x)<.128
		if y>(.765 if hit else .652):return
		lane.bead.hide()
		if hit:
			count+=1
			china()
			g.snd.fx("tin",-18.,[1.39,1.087,.789][count-1])
			say(["陈小满    当。","陈小满    当。还有一下。","远然    嗒。"][count-1],.795)
		else:
			missed+=1
			g.snd.fx("paddle",-23.,1.51)
			say("陈小满    要不我跟你一块儿端？" if missed>1 else "陈小满    先别追。它落下来是直的。",1.23)
		clock=.0
		release=[.971,1.39,1.581,.882][(missed+count)%4]
		stage="both" if count==3 else "wait"

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var h=u.size.y
	var gold=Color("f8d290")
	var line=""
	var keys=""
	if mode=="drip":
		line=["陈小满    看布袋尖儿。水珠挂住了，再挪碗。","远然    从前屋里蒸汽大，就听见碗响。","陈小满    听着。第三声短一点儿。","陈小满    喏，青花盖住了。"][count]
		keys="移动鼠标或 A D 挪碗     F 一起端     X 先放下"
		if helped:keys="小满帮忙端着     X 先放下"
		if seconds>.0:line=caption
	else:
		match stage:
			"choose":
				line="远然    "+MOTIF[first]+"。"+["","横着印。","倒着也行。","换一面看。"][spin]
				keys="点模子或 ← → 挑花    F 转向    点面团或 E 压下    X 放下"
				var at=u.get_viewport().get_camera_3d().unproject_position(lane.ready_marks[first].global_position)
				var r=h*.043
				var curve=PackedVector2Array([at+Vector2(-r,r*2.23),at+Vector2(-r*.057,r*2.34),at+Vector2(r*1.139,r*2.21)])
				u.draw_polyline(curve,gold,2.35,true)
			"down","lift":line="远然    木头上的小缺口，正好搁拇指。";keys="X 先放下"
			"knock":
				line="陈小满    案板上敲两下，才好往外倒。" if taps==0 else "陈小满    再来一下。"
				keys="左键或空格 敲模子     X 先放下"
			"pass":line=COMMENT[first];keys="左键或 E 轮到她     X 先放下"
			"both":line="陈小满    这回总该认得出哪两块是咱们的了。"
	if stage=="both":
		keys="左键或 E 听她敲回来" if mode=="drip" else "左键或 E 一起装好    Z 换个花样"
	var h1=h-minf(h*.054,39.)
	u.draw_texture_rect(u.grad,Rect2(0,h-148.,u.size.x,149.),false)
	d.print_ink(u,line,Vector2(x,h1-45.),27 if u.large else 24,gold if stage=="both" else d.CHALK,d.hand,1,4,x*1.79)
	d.print_ink(u,keys,Vector2(x,h1),22 if u.large else 20,Color("c2d8c9"),d.hand,1,3,x*1.81)
