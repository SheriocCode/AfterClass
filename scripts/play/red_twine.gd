extends "res://scripts/play/bakery_act.gd"
# Fold opposite sides first. Once the slip is on, run one length of twine
# around both axes. The knot may be tied underneath, like Xiaoman's.
const C=Site.Paper.C
const DIRECTIONS=[Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]
const MARKS=["右","下","左","上"]
const PATH=[0,2,1,3]
const ALT=["top","bottom"]
var sheet
var order=[]
var thread=0
var under=false
var hover=-1
var touched=-1
var start
var prompted=.0
var wrong=false
var near=.0

static func valid(r):
	var knots=r.get("batch_knot","")
	if knots not in ["","top","bottom"]:return false
	var folds=r.get("batch_paper",[])
	if not folds is Array or folds.size()>4:return false
	if knots!="" and (r.has("batch_paper") or r.has("batch_loop")):return false
	for j in folds.size():
		var v=folds[j]
		if not v is int or v<0 or v>3 or folds.count(v)>1:return false
		if j%2==1 and absi(folds[j-1]-v)!=2:return false
	var loops=r.get("batch_loop",0)
	return loops is int and loops>=0 and loops<=4 and (not r.has("batch_loop") or folds.size()==4)

func begin(g):
	open(g,Vector3(3.189,2.481,-2.093),C+Vector3.BACK*.076,45.)
	sheet=site.sheet
	order=g.read.get("batch_paper",[]).duplicate()
	thread=g.read.get("batch_loop",0)
	sheet.reset(g.read)
	touched=-1
	hover=-1
	under=false
	prompted=.0
	wrong=false
	near=.0

func cancel_press():
	super()
	touched=-1

func finish(g,ok):
	if ok:
		g.read.erase("batch_paper")
		g.read.erase("batch_loop")
		g.read["batch_knot"]=ALT[int(under)]
		g.read["batch_wrapping"]=true
	else:
		g.read.erase("batch_wrapping")
		if not order.is_empty():g.read["batch_paper"]=order.duplicate()
		else:g.read.erase("batch_paper")
		if thread>0:g.read["batch_loop"]=thread
		else:g.read.erase("batch_loop")
	sheet.reset(g.read)
	sheet=null
	close(g,"batch_tied" if ok else "")

func permitted(i):
	if i<0:return false
	if order.size()<4:
		if i in order:return false
		return order.size()%2==0 or absi(order.back()-i)==2
	return thread<4 and i==PATH[thread]

func possible():
	var out=[]
	for i in 4:
		if permitted(i):out.append(i)
	return out

func mark_one(g,i):
	if rest>.0 or thread==4:return
	if not permitted(i):
		wrong=true
		prompted=1.267
		g.snd.fx("greasepaper",-24.,.694)
		return
	wrong=false
	if order.size()<4:
		order.append(i)
		g.snd.fx("greasepaper",-15.,.907+i*.075)
		rest=.317
	else:
		thread+=1
		g.snd.fx("red_loop",-15.,1.+thread*.053)
		rest=.268
	if thread==4:assisting=false

func unroll(g):
	if thread>0:thread-=1
	elif not order.is_empty():order.pop_back()
	under=false
	g.snd.fx("greasepaper",-20.,.811)

func side_at(pos):
	var centre=eye.unproject_position(Site.P+C)
	var delta=pos-centre
	if delta.length()<16.:return -1
	if absf(delta.x)>absf(delta.y):return 0 if delta.x>.0 else 2
	return 1 if delta.y>.0 else 3

func input(g,e,k,click):
	if stop(e,k):
		finish(g,completing>.0)
		return
	if completing>.0:return
	if e is InputEventMouseMotion:
		hover=side_at(e.position)
		if touched>=0 and rest<=.0:
			var length=(e.position-start).dot(DIRECTIONS[touched])
			if (order.size()<4 and length< -25.) or (order.size()==4 and absf(length)>25.):
				mark_one(g,touched)
				touched=-1
		return
	if e is InputEventMouseButton and not e.pressed:
		if touched>=0:mark_one(g,touched)
		touched=-1
		return
	if k==KEY_R:
		assisting=false
		unroll(g)
		return
	if thread==4:
		if k==KEY_F or k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN] or click and e.position.x<g.ui.size.x*.47:
			under=not under
			g.snd.fx("greasepaper",-19.,.843)
		elif k in [KEY_E,KEY_SPACE,KEY_ENTER] or click:
			rest=.0
			sheet.tied=true
			completing=.001
			g.snd.fx("red_loop",-14.,1.24)
		return
	if k==KEY_F:
		assisting=not assisting
		return
	if click:
		assisting=false
		touched=side_at(e.position)
		start=e.position
		return
	for i in 4:
		if k in [[KEY_RIGHT,KEY_D],[KEY_DOWN,KEY_S],[KEY_LEFT,KEY_A],[KEY_UP,KEY_W]][i]:
			assisting=false
			mark_one(g,i)
			return
	if k in [KEY_E,KEY_SPACE,KEY_ENTER] and rest<=.0:mark_one(g,possible()[0])

func step(g,dt):
	age+=dt
	rest=maxf(.0,rest-dt)
	prompted=maxf(.0,prompted-dt)
	if assisting and rest<=.0 and thread<4:mark_one(g,possible()[0])
	for i in 4:
		sheet.crease[i]=move_toward(sheet.crease[i],1. if i in order else .0,dt*3.57)
	sheet.steps=move_toward(sheet.steps,float(thread),dt*4.21)
	var target=1. if under else .0
	sheet.over=move_toward(sheet.over,target,dt*1.884)
	sheet.pose(under)
	var to=1. if order.size()==4 else .0
	near=move_toward(near,to,dt*1.338)
	eye.fov=lerpf(45.,30.,smoothstep(.0,1.,near))
	if completing>.0:
		completing+=dt
		if completing>1.152:finish(g,true)

func draw(u):
	if completing>.0:return
	var hint="先合一对，再把另一对压上来。"
	var keys="从纸边往里折    ·    方向键或空格      R  拆一折      F  扶一把      X  搁下"
	if order.size()==4:
		hint="从这边把红线绕到背面。" if thread%2==0 else "从对边把线头带回来。"
		keys="顺箭头绕线    ·    方向键或空格      R  松一道      F  扶一把      X  搁下"
	if thread==4:
		hint="拴在底下，得拆的人才知道。" if under else "蝴蝶结，放在一抬眼就能看见的地方。"
		var h=u.size.y-39.
		u.draw_texture_rect(u.grad,Rect2(0.,h-120.,u.size.x,163.),false,Color(1.,1.,1.,.952))
		u.press.print_ink(u,hint,Vector2(u.size.x*.5,h-44.),24 if u.large else 22,Color("ffefce"),u.press.hand,1,3,u.size.x*.93)
		u.press.print_ink(u,"F   翻到正面" if under else "F   翻到底下",Vector2(u.size.x*.307,h),21,Color("f5deb0"),u.press.hand,1,3)
		u.press.print_ink(u,"E   系紧",Vector2(u.size.x*.585,h),21,Color("fff2d7"),u.press.hand,1,3)
		u.press.print_ink(u,"X   搁下",Vector2(u.size.x*.786,h),18,Color("efead9"),u.press.hand,1,3)
		return
	if wrong and prompted>.0:hint="先合上对面那张。" if order.size()<4 else "压着绳子，跟着这头走。"
	if assisting:hint="我压着，你把线给我。"
	for i in possible():
		var dir=DIRECTIONS[i]
		var base=eye.unproject_position(sheet.edge(i))
		var inward=order.size()<4 or thread%2==1
		var color=Color("fff2cd") if hover==i or touched==i else Color("ffe0a7")
		var a=base+dir*(31.+sin(age*3.82)*2.4)
		arrow(u,a,-dir if inward else dir,color)
		u.press.print_ink(u,MARKS[i],a+dir*36.+Vector2(.0,7.),19,color,u.press.hand,1,3)
	words(u,hint,keys)
