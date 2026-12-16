extends RefCounted
const Projector=preload("res://scripts/world/slide_lamp.gd")
const Rule=Projector.Rule
const Ink=Projector.Ink
const WARM=Color("ffda92")
const PAPER=Color("f4efda")
const HAZE=Color("b3d0c4")
const LINE_VARIANTS={"lamp":["周远|我把灯停在%s。",Rule.SIGN[2]]}
const ASK=[
	"赵小满|有个缸子搁在厨房窗台上。让它亮一下。",
	"赵小满|王姨家在二楼。看见那件花衬衫了吗？",
	"赵小满|我吃过饭回来了。先去哪儿呢？"]
const TOUCH=[
	"赵小满|里面扣着一个煮鸡蛋。王姨煮的。",
	"赵小满|她家窗户正好朝我妈上班的院子开。",
	"赵小满|那我就在这儿等。"]
var rig
var page=0
var bits=0
var kept=[]
var undo=[]
var focus=0
var clock=.0
var accuse=-1.
var lift=.0
var dragging=false
var hand=.0
var pulled=false
var travel=.0
var maximum=.0
var path={}
var settled=false
var finish=-1
var countdown=.0
var assist=-1
var message=""
var left=.0
var guide=0
var dirty=false

func start(g,projector):
	rig=projector
	clock=.0
	accuse=-1.
	assist=-1
	finish=-1
	lift=.0
	pulled=false
	dragging=false
	kept=[]
	rig.start(g)
	g.ui.dot=false
	g.ui.game=self
	g.ui.hint_time=.0
	g.ui.action=""
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	new_page(g,0)
	g.snd.fx("flick",-19.,.728)

func look():
	path=Rule.ray(page,bits)
	maximum=.0
	for j in range(1,path.path.size()):
		maximum+=Rule.xy(path.path[j-1]).distance_to(Rule.xy(path.path[j]))
	settled=false
	travel=.0
	assist=-1
	left=.0
	dirty=true

func new_page(g,j):
	page=j
	bits=Rule.OPEN[j]
	focus=0
	guide=0
	undo=[]
	look()
	rig.light_up(self)
	g.snd.fx("slide",-18.,.914+.061*j)
	g.ui.remember("赵小满",ASK[j].get_slice("|",1))

func cancel_press():
	dragging=false
	if not pulled:lift=.0

func step(g,dt):
	rig.aim(g)
	var t=clock
	clock+=dt
	if left>0.:
		left-=dt
		if left<=.0:assist=-1
	if finish>=0:
		countdown-=dt
		if countdown<=.0:
			close(g,true)
			return
	elif accuse>=.0:
		var count=int(accuse*8.)
		accuse+=dt
		if int(accuse*8.)>count and count<10:g.snd.fx("tick",-17.,.969-count*.047)
		if pulled:
			lift=minf(1.,lift+dt*2.82)
			if lift>=1.:
				accuse=-1.
				lift=.0
				pulled=false
				new_page(g,Rule.LAST)
	elif not settled:
		travel=minf(maximum,travel+dt*2350.)
		if travel>=maximum:
			settled=true
			if path.end>=0:g.snd.fx("chime",-21.,1.23-.11*page)
	if dirty or int(t*18.)!=int(clock*18.):
		rig.light_up(self)
		dirty=false

func flash(words):
	message=words
	left=3.21
	dirty=true

func edit(g,i):
	undo.append([bits,focus])
	if undo.size()>90:undo.pop_front()
	focus=i if i<5 else Rule.CHIP
	bits=Rule.turn(bits,i)
	look()
	g.snd.fx("pencil",-13.,.84+.087*i)

func assist_one(g):
	if path.end==guide:guide=(guide+1)%Rule.END[page].size()
	var move=Rule.help(page,bits,guide)
	if move<0:return
	edit(g,move)
	assist=focus
	var dest=Rule.SIGN[page][guide]
	if move==5:flash("赵小满    试试"+dest+"？我把缺了个角的这片掀起来。")
	else:flash("赵小满    要去"+dest+"，这片得朝这边。")

func pull(g):
	if pulled:return
	pulled=true
	dragging=false
	g.snd.fx("slide",-11.,.721)

func accept(g):
	if not settled:return
	if path.end<0:
		flash("赵小满    拐岔了。再转一块试试。")
		focus=maxi(0,path.last)
		return
	kept.append(bits)
	if page<Rule.LAST:g.ui.remember("赵小满",TOUCH[page].get_slice("|",1))
	match page:
		0:new_page(g,1)
		1:
			accuse=.0
			left=.0
			g.ui.remember("接送情况登记表","姓名    赵小满。接送人    赵小满。")
			g.snd.fx("buzz",-16.,.578)
			g.snd.fx("paper",-7.,.81)
		2:
			finish=path.end
			countdown=1.06
			g.ui.remember("周远",(LINE_VARIANTS.lamp[0]%Rule.SIGN[2][finish]).get_slice("|",1))
			g.snd.fx("key",-14.,.572)
	dirty=true

func close(g,done):
	cancel_press()
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if done:g.read.glass_path=kept.duplicate()
	else:g.read.erase("lantern")
	rig.stop(g)
	g.snd.fx("flick",-16.,.643)
	g.timeline=g.projector.after(finish) if done else ["赵小满|行，先给你演。我把片子留在这儿。"]
	g.advance()

func at(p):
	for i in Rule.OBJECTS[page].size():
		if p.distance_to(Rule.xy(Rule.OBJECTS[page][i]))<=Ink.RADIUS:return i
	return -1

func input(g,ev,key,click):
	if finish>=0:return
	if key==KEY_X:
		close(g,false)
		return
	var moving=ev is InputEventMouseMotion
	var q=rig.point(g,ev.position) if ev is InputEventMouse else Vector2(-1,-1)
	if accuse>=.0:
		if pulled:return
		if key in [KEY_F,KEY_SPACE] and accuse>=.4:pull(g)
		elif click and accuse>=.4:
			hand=q.x
			dragging=true
			if q.x>1206.:pull(g)
		elif dragging and moving:
			lift=clampf((hand-q.x)/1012.,.0,1.)
			if lift>=.52:pull(g)
			dirty=true
		elif ev is InputEventMouseButton and not ev.pressed:cancel_press()
		return
	var n=Rule.OBJECTS[page].size()
	if key==KEY_F and page==Rule.LAST:
		edit(g,5)
		return
	if key==KEY_Z or key==KEY_BACKSPACE or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed):
		if undo:
			var last=undo.pop_back()
			bits=last[0]
			focus=last[1]
			look()
			g.snd.fx("pencil",-15.,.786)
		return
	if key==KEY_H:
		assist_one(g)
		return
	if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D,KEY_TAB]:
		focus=posmod(focus+(-1 if key in [KEY_LEFT,KEY_A] else 1),n)
		dirty=true
		return
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:
		accept(g)
		return
	if key in [KEY_UP,KEY_DOWN,KEY_SPACE]:edit(g,focus)
	elif key>=KEY_1 and key<KEY_1+n:edit(g,key-KEY_1)
	elif moving or click:
		var i=at(q)
		if i>=0:
			focus=i
			if click:edit(g,i)
			dirty=true
		elif click and page==Rule.LAST and Ink.TAB.has_point(q):edit(g,5)
		elif click and path.end>=0:
			var centre=Rule.xy(Rule.END[page][path.end])
			var spot=Rect2(centre-Vector2(75.,73.),Vector2(302.,146.))
			if spot.has_point(q) or ev.position.y>g.ui.size.y*.851:accept(g)

func draw(u):
	var x=u.size.x*.5
	var y=u.size.y
	var line=ASK[page].replace("|","    ")
	var keys="数字或点镜片转动    ← → 选片    空格 转    H 帮一手    Z 退    X 收起"
	if left>0.:line=message
	elif settled and path.end>=0:
		line=TOUCH[page].replace("|","    ") if page<2 else "赵小满    照在"+Rule.SIGN[2][path.end]+"？你还可以换。"
	if page==2:keys="数字或点镜片转动    F 掀放缺角    H 帮一手    Z 退    X 收起"
	if settled and path.end>=0:keys+="    E "+("停在这里" if page==Rule.LAST else "下一张")
	if finish>=0:
		line=(LINE_VARIANTS.lamp[0]%Rule.SIGN[2][finish]).replace("|","    ")
		keys=""
	elif accuse>=.0:
		line="赵小满    ……谁把这张夹进来的？"
		keys="F 抽掉上面一张    也可以按住左键往左拉    X 收起"
	var small=clampi(floori((u.size.x-54.)/maxf(1.,keys.length()*.83)),16,21 if u.large else 19)
	var tall=clampi(int(y*.038),21,31 if u.large else 26)
	var bottom=minf(y*.168,118.)
	u.draw_texture_rect(u.grad,Rect2(0,y-bottom-16.,u.size.x,bottom+16.),false,Color(1.,1.,1.,.914))
	u.say(line,Vector2(x,y-bottom*.559),tall,WARM if path.end>=0 and settled and accuse<.0 else PAPER,1,true)
	u.say(keys,Vector2(x,y-bottom*.177),small,HAZE)
