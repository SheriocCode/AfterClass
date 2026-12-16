extends RefCounted
# A telephone made from two peach tins. The loose line can be tapped
# without sending anything. A pluck travels along the taut cotton.
const Bed=preload("res://scripts/world/bean_walk.gd")
const START=Vector3(-10.217,1.436,.602)
const EYE=Vector3(-5.025,1.462,.463)
const LINK=34
const RESPONSES=[
	["远然|我把罐子贴在耳朵上，想听她先说。","陈小满|你倒是出声呀。","远然|你又知道我在听？","陈小满|刚才两个人一起说话，咱俩谁都没听清。"],
	["远然|知道啦。","陈小满|知道什么？","远然|你喊我出去玩。","陈小满|那你还在这儿站着。"],
	["陈小满|你也叫我？","远然|嗯。","陈小满|那谁去找谁？","远然|咱俩往中间走。","陈小满|线就松了。走到中间你可得自己说。"],
	["陈小满|三下呢？","远然|我妹没教我。","陈小满|那我教你。陈。小。满。","远然|远，然。","陈小满|你少一个字。","远然|远。然。到。","陈小满|知道了。哪天你没来，我给你敲三下。"]]
const PULL="先把线抻直。"
const SAT="一下说知道，两下叫她出来。"
const MESSAGES=["还没敲","知道啦","出来玩","这一下她猜得着吗"]
var land
var group
var near
var far_end
var links=[]
var old_girl=[]
var tension=.0
var age=.0
var phase=""
var idle=.0
var count=0
var direction=0
var drag=false
var hit_at=.0
var pulse=.0
var wave=.0
var tick=0
var answer_count=0
var miss=false
var position_now=Vector3.ZERO
var touched=.0

func setup(g):
	land=g.north.land.beds
	near=land.parts.PeachTin1
	far_end=land.parts.PeachTin0
	if group:return
	var w=g.room
	group=w.pivot(Vector3.ZERO,land.root)
	for k in LINK:
		var line=w.tube(Vector3.ZERO,Vector3.RIGHT,.005,"eee0aa",group)
		line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		links.append(line)

func begin(g):
	setup(g)
	group.show()
	land.parts.TelephoneLine.hide()
	old_girl=[g.girl.transform,g.girl.stride]
	if g.girl.rig:g.girl.rig.receiver=far_end
	g.girl.position=Bed.P+Vector3(-10.551,.0,.605)
	g.girl.rotation.y=1.515
	g.girl.stride=.0
	g.girl.show()
	g.girl.update_contact()
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	g.hold_view(Bed.P+EYE-Vector3.UP*1.58,Bed.P+Vector3(-8.232,1.254,.482),47.)
	phase="draw"
	tension=.118
	age=.0
	idle=.0
	hit_at=-1.
	count=0
	miss=false
	answer_count=0
	touched=.0
	wave=.0
	pulse=.0
	cancel_press()
	pose()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	direction=0
	drag=false

func reply(g,taps):
	g.read["patch_taps"]=taps
	g.timeline=RESPONSES[taps].duplicate()+g.timeline
	g.girl.hide()
	if g.girl.rig:
		g.girl.rig.receiver=null
		g.girl.rig.set_stance(g.girl)
	g.girl.transform=old_girl[0]
	g.girl.stride=old_girl[1]
	g.girl.update_contact()
	old_girl.clear()
	land.put_back(g.read)
	group.hide()
	cancel_press()
	g.ui.game=null
	g.ui.dot=true
	phase=""
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func move_line(dx):
	if phase not in ["draw","say"]:return
	tension=clampf(tension+dx,.0,1.)
	idle=.0
	if tension>.787:miss=false

func hit(g,from_girl,clear):
	g.snd.fx("taut" if clear else "slack",-11. if from_girl else -13.,1.108 if from_girl else .959)
	hit_at=age
	pulse=1. if from_girl else -1.
	wave=1. if clear else .314

func send(g):
	if phase=="listen" or phase=="received":return
	if tension<.787:
		hit(g,false,false)
		miss=true
		idle=.0
		return
	if phase=="draw":return
	hit(g,false,true)
	count=mini(3,count+1)
	idle=.0
	if count==3:receive(g)

func receive(g):
	phase="received"
	g.hold_view(Bed.P+Vector3(-9.033,-.081,.937),Bed.P+START,37.)
	answer_count=count if count>0 else 2
	idle=.0
	tick=0
	tension=1.
	miss=false
	cancel_press()

func input(g,e,key,click):
	if key in [KEY_F,KEY_X]:
		reply(g,count)
		return
	if phase=="received":return
	if e is InputEventKey and not e.pressed and e.keycode in [KEY_D,KEY_A,KEY_RIGHT,KEY_LEFT,KEY_UP,KEY_DOWN]:direction=0
	if key in [KEY_D,KEY_A,KEY_RIGHT,KEY_LEFT,KEY_UP,KEY_DOWN]:
		direction=1 if key in [KEY_D,KEY_RIGHT,KEY_UP] else -1
		move_line(direction*.142)
	if key==KEY_ENTER and phase=="say":
		receive(g)
		return
	if key in [KEY_E,KEY_SPACE]:send(g)
	if click:
		drag=true
		touched=.0
	elif drag and e is InputEventMouseMotion:
		var shift=(e.relative.x+e.relative.y*.565)/g.ui.size.y
		touched+=absf(shift)
		move_line(shift*3.55)
	elif drag and e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
		if touched<.014:send(g)
		drag=false

func step(g,dt):
	age+=dt
	idle+=dt
	if direction and phase in ["draw","say"]:move_line(dt*direction*.887)
	match phase:
		"draw":
			if tension>=.787:
				phase="listen"
				idle=.0
				tick=0
				tension=1.
				cancel_press()
		"listen":
			if tick<2 and idle>.217+tick*.446:
				hit(g,true,true)
				tick+=1
			if idle>1.36:
				phase="say"
				idle=.0
		"say":
			if count>0 and idle>2.21:receive(g)
		"received":
			if tick<answer_count and idle>.519+tick*.361:
				hit(g,true,true)
				tick+=1
			if idle>1.694+answer_count*.361:
				reply(g,count)
				return
	pose()

func pose():
	var shake=age-hit_at
	var swing=sin(shake*44.782)*exp(-7.04*shake)*wave
	var sway=.008*sin(age*3.42)+.006*sin(age*1.36)
	position_now=Vector3(-6.061+tension*.31,1.158+tension*.169+sway-.022*swing,.067+tension*.072)
	near.position=position_now
	near.rotation=Vector3(.128,.313,-1.452-.12*tension+.028*swing)
	far_end.position=START+Vector3(.0,.019*swing,.0)
	far_end.rotation=Vector3(.0,.021,1.404-.024*swing)
	var last=far_end.position
	for k in LINK:
		var f=(k+1)/float(LINK)
		var point=far_end.position.lerp(position_now,f)
		var distance=f if pulse>0. else 1.-f
		var front=distance-shake*2.985
		var height=sin(40.*front)*exp(-66.*front*front)*wave
		var arc=4.*f*(1.-f)
		point.y-=arc*((1.-tension)*1.296+.019-.114*height)
		point.z+=arc*(.037*sin(age*2.117)+.106*height)
		point.y=maxf(.023,point.y)
		var d=point-last
		var basis=Basis(Quaternion(Vector3.UP,d.normalized())).scaled_local(Vector3(.006,d.length()+.0009,.006))
		links[k].transform=Transform3D(basis,(last+point)*.5)
		last=point

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var head=PULL
	var keys="往右拖或按住 → 抻直    F 听她说"
	match phase:
		"listen":head="陈小满    咚，咚。" if tick==2 else ("陈小满    咚。" if tick==1 else "");keys=""
		"say":
			head=SAT if not count else MESSAGES[count]
			keys="轻点或 E 敲罐子    回车 听回话    F 放下"
		"received":head="";keys=""
	if miss:
		head="咔。线垂在地上，声音过不去。"
		keys="往右拖或按住 → 抻直    F 放下"
	u.draw_texture_rect(u.grad,Rect2(0,y-154.,2*x,155.),false,Color(1.,1.,1.,.901))
	if head!="":d.print_ink(u,head,Vector2(x,y-80),29 if u.large else 26,Color("f7ead5"),d.hand,1,4,x*1.85)
	if keys!="":d.print_ink(u,keys,Vector2(x,y-37),23 if u.large else 21,Color("c0d4bb"),d.hand,1,2,x*1.899)
