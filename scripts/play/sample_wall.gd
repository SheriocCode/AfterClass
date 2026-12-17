extends RefCounted
const Roll=preload("res://scripts/play/proof_roll.gd")
const Site=preload("res://scripts/world/xiangyang.gd")
const POS=[Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]
const NOTES=["一九九三年    开冰柜的","一九九六年    开车的","一九九八年    放电影的","二〇〇一年    我想下班"]
const TALK=["那会儿我以为随便吃。","我妹说坐我的车不买票。","咱班的幕布，我从家拿的。","刚写的。跟你说，别念出来。"]
var position=0
var peeled=0
var slant=0
var stage=.0
var move=Vector2.ZERO
var amount=.0
var recent=-1
var all_done=.0
var speak=""
var hand=false
var at=.0
var marks=[]

static func valid(r):
	for name in ["photo_tabs","photo_turn"]:
		if not r.has(name):continue
		if not r[name] is int:return false
		if r.get("photo_for")!="glass" and not (r.get("photo_for")=="door" and r.has("peach_out")):return false
	if r.get("photo_tabs",0) not in range(16) or absi(r.get("photo_turn",0))>8:return false
	if r.has("photo_pasted") and (r.get("photo_tabs")!=15 or r.photo_pasted not in ["straight","lean"]):return false
	if r.has("photo_pasted") and ((r.photo_pasted=="straight")!=(r.get("photo_turn")==0)):return false
	return true

func begin(g):
	g.ui.game=self
	peeled=g.read.get("photo_tabs",0)
	slant=g.read.get("photo_turn",-5)
	amount=.0
	move=Vector2.ZERO
	recent=-1
	stage=.0
	all_done=.0
	hand=false
	at=.0
	position=0
	flip()
	speak="我妹隔两年就问我一回。"
	var scale=maxf(1.,1.411/g.ui.size.aspect())
	Roll.show(g,Vector3(1.378-1.471*scale,1.751,-.561),Vector3(1.378,1.669,-.554),46.)
	step(g,.0)

func flip():
	for j in range(4):
		if (peeled & (1<<position))==0:return
		position=(position+1)%4

func cancel_press():
	hand=false
	move=Vector2.ZERO

func press(g):
	if peeled==15:return
	if (peeled & (1<<position))!=0:
		flip()
		return
	recent=position
	speak=TALK[recent]
	stage=.0
	peeled |= (1<<recent)
	flip()
	g.snd.fx("paper",-16.,.897+.121*recent)

func input(g,e,k,click):
	if k==KEY_X:
		finish(g,false)
		return
	if k==KEY_F:
		if peeled==15:
			slant=0
			speak="对，跟着门框走。"
		else:
			hand=not hand
			at=.0
		return
	if peeled==15:
		if k in [KEY_A,KEY_LEFT,KEY_DOWN]:slant=maxi(slant-1,-8)
		elif k in [KEY_D,KEY_RIGHT,KEY_UP]:slant=mini(slant+1,8)
		elif e is InputEventMouseMotion:
			amount+=e.relative.x
			if absf(amount)>=12.:
				slant=clampi(slant+int(amount/12.),-8,8)
				amount=fmod(amount,12.)
		elif k in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_E] or click:
			if all_done>.43:finish(g,true)
			else:speak="再抬高点儿，我还没比好。"
		return
	if k in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] or click:
		press(g)
	elif k==KEY_TAB:
		position=(position+1)%4
		flip()
	elif k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		position=(1 if position<2 else 2) if k in [KEY_D,KEY_RIGHT] else (0 if position<2 else 3)
	elif k in [KEY_S,KEY_W,KEY_DOWN,KEY_UP]:
		position=(2 if position in [1,2] else 3) if k in [KEY_S,KEY_DOWN] else (1 if position in [1,2] else 0)
	elif e is InputEventMouseMotion:
		move=(move+e.relative*.009).clamp(Vector2(-1.,-1.),Vector2.ONE)
		if move.length()>.41:
			position=(0 if move.y<.0 else 3) if move.x<.0 else (1 if move.y<.0 else 2)

func step(g,dt):
	stage+=dt
	if hand:
		at-=dt
		if at<=.0:
			press(g)
			at=.933
			if peeled==15:hand=false
	if peeled==15:all_done+=dt
	var wall=g.studio.land
	wall.panel(g,peeled,slant,smoothstep(.726,1.39,all_done),recent,stage)
	marks.clear()
	for j in 4:marks.append(g.eye.unproject_position(wall.parts["Gummed"+str(j)].global_position))
	if all_done>1.69:speak="我下班。" if slant==0 else "横平竖直的，照上去倒不像咱。"

func finish(g,stay):
	var r=g.read
	r["photo_tabs"]=peeled
	r["photo_turn"]=slant
	if stay:
		r["photo_pasted"]="straight" if slant==0 else "lean"
		g.snd.fx("tin",-20.,.893)
		g.timeline=g.story.photo_straight.duplicate() if slant==0 else g.story.photo_lean.duplicate()
		if r.photo_for=="door":
			g.pending="studio"
			g.timeline.pop_back()
			g.timeline.append_array(["远然|这算哪门子理想？","王杰|我爸每天关店回家，进门就喊这仨字儿。","王杰|全家就等他这句话呢。","!sample_back"])
	else:
		g.pending="studio"
		g.timeline=["王杰|我下来歇会儿。喊我还在这只相框底下。"] if r.photo_for=="door" else ["王杰|我下来歇会儿。再喊我，就在机包跟前。"]
	g.ui.game=null
	if not stay:g.studio.back(g)
	g.studio.land.hang(g)
	g.advance()

func draw(u):
	var w=u.size.x
	var h=u.size.y
	var s=minf(w/1280.,h/720.)
	var ink=Color("f6ebcc")
	var ochre=Color("f4c382")
	var n=25 if u.large else 22
	var sub=22 if u.large else 19
	var font=u.press.hand
	if peeled!=15:
		var p=marks[position]
		u.draw_arc(p,26.*s,.19*PI,1.985*PI,31,Color(.18,.107,.045,.716),4.*s,true)
		u.draw_arc(p,26.*s,.21*PI,1.97*PI,31,ochre,2.614*s,true)
	u.draw_texture_rect(u.grad,Rect2(.0,h-149.*s,w,150.*s),false,Color(1.,1.,1.,.941))
	var tip="王杰    "+speak
	var keys="方向或 Tab  选角      空格  揭下来       F  一块儿揭"
	if peeled==15:keys="← →   转一转        F   对正        E   粘好"
	u.press.print_ink(u,tip,Vector2(.5*w,h-78.*s),n,ink,font,1,3,w*.832)
	u.press.print_ink(u,keys,Vector2(.5*w,h-34.*s),sub,ochre,font,1,2,w*.756)
	u.press.print_ink(u,"X   先下来",Vector2(w-38.*s,h-34.*s),sub,ink,font,2,2,w*.18)
