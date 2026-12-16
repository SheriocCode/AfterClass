extends RefCounted
# This is the teacher's blank form. A margin, never another person's
# address, is copied to the save. Leave it empty, add rows or carry the
# line beyond the paper edge.
const RESPONSES={
	"blank":["远然|我把「只可填一处」选中，按了空格。","远然|格子还在，字没了。","陈小满|给我留着。明天我带支笔来。"],
	"rows":["远然|我又往下添了一行。纸比课桌还长，垂到地上了。","陈小满|够了，再打下去我都没地方写名字了。"],
	"wide":["远然|我把那根横线一直拉出去，拉到隔壁那台上。","陈小满|你过来点儿，咱俩把纸接住。"]}
const DECEMBER={
	"blank":["陈小满|那张样表我画了两扇小窗。他一眼就看出来哪边是他。","远然|怎么认出来的？","陈小满|窗子上的蝇子。他嫌我画多了。"],
	"rows":["陈小满|你给多打出来那一行，我写了车间。两边各发了一张通知。","远然|他也要来？","陈小满|车间那张，他给我回了个条。说，散了会到铺子吃馄饨。"],
	"wide":["陈小满|你画那么长一条线，我把两家的门牌都写上去了。","远然|写满了吗？","陈小满|还够写个你。……我是说，你的字笔画大，费地方。"]}
var sheet
var channel
var over=-1
var amount=0
var old=0
var pose=[]
var glow=.0

static func answer(r):
	return kind(r.get("lab_space",0)) if r.has("lab_space") else ""

static func kind(value):
	if value==0:return "blank"
	return "rows" if value>0 else "wide"

func begin(g,room):
	old=g.read.get("lab_space",0)
	amount=old
	channel=room.channels[1]
	sheet=channel.get_child(0)
	sheet.reset("work")
	over=-1
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.ui.dot=false
	g.ui.caption=""
	g.ui.date_time=0.
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.game=self
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	# More room under this copy for the operation strip.
	var here=room.HERE+Vector3(1.011,1.151,1.227)
	if g.phase=="send_17":here=room.HERE+Vector3(-1.011,1.151,3.057)
	g.hold_view(here+Vector3(.0,-1.58,.551),here-Vector3.UP*.016,35.9)
	repaint()

func repaint():
	channel.render_target_update_mode=SubViewport.UPDATE_ONCE
	sheet.extra=amount
	sheet.queue_redraw()
	glow=.292

func step(_g,dt):
	glow=maxf(.0,glow-dt)

func cancel_press():
	over=-1

func release(g,save):
	sheet.reset("form")
	channel.render_target_update_mode=SubViewport.UPDATE_ONCE
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if save:
		g.read.lab_space=amount
		g.timeline=RESPONSES[kind(amount)]+g.timeline
		g.snd.fx("slide",-16.,.892)
	else:g.snd.fx("cap_key",-16.,.773)
	g.advance()

func controls():
	var text={"blank":"留空","rows":"打两份","wide":"接着写"}[kind(amount)]
	return [[KEY_DOWN,"↓   另起一行"],[KEY_RIGHT,"→   往右拉"],[KEY_SPACE,"空格   擦掉"],[KEY_E,"E   "+text],[KEY_X,"X   算了"]]

func foot(u,i):
	var span=minf(u.size.x-52.,1067.)
	return Rect2(u.size.x*.5-span*.5+i*span/5.,u.size.y-66.,span/5.,61.)

func input(g,ev,k,click):
	if ev is InputEventMouse:
		over=-1
		for i in 5:
			if foot(g.ui,i).has_point(ev.position):over=i
		if click and over!=-1:k=controls()[over][0]
		elif click:k=KEY_DOWN
	if k==KEY_E or k==KEY_X:
		release(g,k==KEY_E)
		return
	match k:
		KEY_ENTER,KEY_KP_ENTER,KEY_S,KEY_DOWN:amount=mini(4,maxi(amount,0)+1)
		KEY_D,KEY_RIGHT:amount=maxi(-4,mini(amount,0)-1)
		KEY_A,KEY_W,KEY_UP,KEY_LEFT,KEY_Z,KEY_BACKSPACE:amount-=signi(amount)
		KEY_SPACE:amount=0
		_:return
	g.snd.fx("cap_key",-11.,1.061-.057*abs(amount))
	if absi(amount)>=3:g.snd.fx("relay",-23.,1.137)
	repaint()

func draw(u):
	var mid=u.size.x*.5
	var y=u.size.y
	u.draw_texture_rect(u.grad,Rect2(0,y-164.,u.size.x,164.),false)
	var words="她的样表上，住址那一栏，该留多大块地方？"
	if amount>0:words="上头的字在往外挤。还要再加一行吗？"
	if amount<0:words="线已经过了右边的框，还能拉长。"
	if absi(amount)==4:words="再往下，连姓名都快没有了。" if amount>0 else "这边再写一个人也够了。"
	u.say(words,Vector2(mid,y-74.),29 if u.large else 25,u.white,1,true)
	var row=controls()
	for i in row.size():
		var p=foot(u,i).get_center()
		var tint=Color("eb9672") if (i==over or ((i==0 and amount>0 or i==1 and amount<0) and glow>.0)) else (u.amber if i==3 else Color("cadfd5"))
		u.say(row[i][1],Vector2(p.x,y-28),26 if u.large else 23,tint,1,true)
