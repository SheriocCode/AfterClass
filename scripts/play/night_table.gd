extends RefCounted
# The box can be spun and inspected in any order. The three portions can
# be set aside on separate visits. No deadlines, including for the coin.
const Land=preload("res://scripts/world/new_year_table.gd")
const NAMES=["茯苓饼","玉米糖","果脯","高粱饴","芝麻球","小果冻","话梅糖","扁核桃"]
const LINE_VARIANTS={
	"give":["远然|递给你，%s。",NAMES],
	"save":["远然|我给空出来的铁盒里放了一个%s。",NAMES]}
const FOR=["me","mei","aunt"]
const LABELS=["自己尝","分给妹妹","给姑姑留着"]
const INK=Color("f2e9d1")
const LIT=Color("f1ca84")
const PALE=Color("c8d8ca")
const COLOUR=["f4ba77","f2cc53","db8c59","c44841","f6d88e","e25853","86bbb8","ab7336"]
const THROUGH=[
	"这张纸真厚。你看那俩灯笼，煮开了似的。",
	"谁把咱家的窗户涂上鸡蛋黄了？",
	"你再往左点儿，就套到奶奶那只灯笼上了。",
	"等一下。刚才整条巷子都红了。",
	"你看见没有？玻璃上头还有粒芝麻呢。",
	"空杯儿留给我。早起去院里扣个小雪糕。",
	"哥，旺火冻住了。你把这张拿开试试。",
	"拿到耳朵边上揉揉，跟踩雪一个声儿。"]
const TASTE=[
	["远然|我还以为是两片纸粘一块儿。","奶奶|那年你吃完了说，还吃。你姑从那年就给你买，一买一大箱。","远然|我是说还吃里头的糖。","奶奶|跟她说去。等她下回回来，你自己跟她说。"],
	["远然|搁嘴里含着，舌头都硌出一个个小坑。","妹妹|吐出来给我看看。","远然|我伸了个舌头。","妹妹|明儿到村口就这么站着，谁来拜年你就给谁看。"],
	["远然|黄的，红的，怎么都是一个味儿。","父亲|在一块儿搁久了。","远然|我爸拿了一块。","父亲|咸的。","奶奶|你手上捏着啥呢就拿。"],
	["远然|我趁热往外拔。糖在里头长长地打了个弯儿。","妹妹|你嘴张着，先别动。我去拿把尺来。"],
	["远然|芝麻全掉我领口里了。","爷爷|你看我。","远然|我爷爷揪着他的口袋，翻开给我看。里面干干净净，一小把白芝麻。"],
	["远然|我不吃这个。","奶奶|怪了，年年数这个剩得多，年年有人买。","远然|我把它剥开了。","奶奶|你不吃给我。"],
	["远然|酸。","父亲|给我一口。","远然|没了。","父亲|那你嘴里的是啥？","远然|他伸开手，我把糖纸给他。他把纸捻平，很认真地念了半天厂址。"],
	["远然|两边一挤，嗒的一声，出来两扇小船。","妹妹|你要哪个？","远然|你先。","妹妹|要核桃仁。"]]
const HER=[
	"妹妹|你把饼掰下来给我就行，糖还是你的。",
	"妹妹|我数给你听，咬到第几粒了。",
	"妹妹|你挑红的递。我拿手电照，它像个耳朵。",
	"妹妹|明儿用你的尺量。谁拉得长，谁吃。",
	"妹妹|别拿手给我拍，我自己接着掉的芝麻。",
	"妹妹|我就喜欢这个小杯儿。能扣四个瓜子仁。",
	"妹妹|哥，你咽唾沫那么大声。我还没拆开呢。",
	"妹妹|我不要仁儿。壳给我。春天我得养个瓢虫。"]
const LATER=[
	"奶奶|你姑坐车爱嚼这个。还是你记得给她捡薄的。",
	"爷爷|这根玉米，等她回来还不得发芽啦。",
	"奶奶|换那块小的。她小时候吃果脯，专挑小的，说能含一天。",
	"远然|糖纸上那只小鸟一层压着一层，往里折，翅膀就藏起来了。",
	"奶奶|拿张报纸。一过正月，你姑还要舀这里头的芝麻喝。",
	"妹妹|姑也不爱吃。你俩真像。",
	"奶奶|你姑一坐车就晕。搁外头，走的时候好找。",
	"爷爷|你姑原先挂着个核桃哨。躲在柴垛后头，一吹一窝小鸡。"]
var room
var pose=[]
var playing=""
var focus=0
var angle=.0
var last=.0
var now=.0
var host
var paper=false
var turner=false
var choose=false
var person=0
var spots=[]
var tried=[]
var found=false
var touched=false
var point=0
var ready=.0
var message=""
var seconds=.0
var screen=Vector2.ZERO

static func valid(r):
	var tin=r.get("feast_tin",{})
	if not tin is Dictionary or tin.size()>3:return false
	for key in tin:
		if key not in FOR or not tin[key] is int or tin[key]<0 or tin[key]>7 or tin.values().count(tin[key])!=1:return false
	var tapped=r.get("feast_taps",[])
	if not tapped is Array or tapped.size()>8:return false
	for i in tapped:
		if not i is int or i<0 or i>7 or tapped.count(i)!=1:return false
	if r.has("feast_luck") and (r.feast_luck not in ["hide","return"] or not r.has("feast_bowl")):return false
	if r.has("feast_lunch") and (r.feast_lunch not in ["join","note"] or not r.has("feast_leave")):return false
	if r.has("feast_mark"):
		var v=r.feast_mark
		if not v is int or v<0 or v>7:return false
		if r.has("feast_luck") and v not in tapped:return false
	elif not tapped.is_empty() or r.has("feast_luck"):return false
	for flag in ["feast_paper","feast_home"]:
		if r.has(flag) and not r[flag] is bool:return false
	return true

func begin(g,id):
	host=g
	playing=id
	room=g.reunion.land
	room.arrange(g.read)
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.ui.game=self
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.action=""
	g.ui.dot=false
	room.face(g,id)
	now=.0
	angle=.0
	focus=0
	choose=false
	person=0
	turner=false
	paper=false
	found=false
	touched=false
	ready=.0
	seconds=.0
	if id=="tin":
		for j in 8:
			if room.sugar[j].visible:
				focus=j
				break
		angle=-focus*PI*.25
		room.tray.rotation.y=angle
		available(g)
		if g.read.get("feast_tin",{}).size()==3:say("三份都分好了。还想看看哪一格？")
	else:
		tried=g.read.get("feast_taps",[]).duplicate()
		if not g.read.has("feast_mark"):
			g.read.feast_mark=posmod(3+int(g.read.get("eve_petals",0))+int(g.read.get("yard_hits",0))+(1 if g.read.get("yard_hat")=="knit" else 0),8)
		point=g.read.feast_mark
		for j in 8:
			if j not in tried:
				focus=j
				break
		for k in tried:room.pleats[k].rotation.y=.288
		fingers(.0)
	resize(g)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func resize(g):
	screen=g.ui.size
	spots.clear()
	for j in 8:spots.append(g.eye.unproject_position(Land.H+room.before[j]))

func say(words,duration=2.41):
	message=words
	seconds=duration

func cancel_press():
	turner=false
	if paper:review(host,false)

func finish(g,keep):
	cancel_press()
	if not keep:
		g.read.erase("feast_treat" if playing=="tin" else "feast_bowl")
		g.timeline=[]
	room.arrange(g.read)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	pose.clear()
	playing=""
	host=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func review(g,show):
	if show==paper:return
	paper=show
	turner=false
	if show:
		g.read.feast_paper=true
		room.lamp(g)
		g.snd.fx("paper",-20.,1.368)
	else:
		room.face(g,"tin")
		resize(g)

func available(g,dir=1):
	var gifts=g.read.get("feast_tin",{})
	for j in 3:
		if not gifts.has(FOR[person]):return
		person=posmod(person+dir,3)

func pick(g,to):
	to=posmod(to,8)
	if focus==to:return
	focus=to
	g.snd.fx("bobbin",-21.6,1.089+.049*focus)
	seconds=.0

func around(g,step):
	for j in range(1,9):
		var i=posmod(focus+j*step,8)
		if room.sugar[i].visible:
			pick(g,i)
			return

func hand(g):
	var tin=g.read.get("feast_tin",{}).duplicate()
	if not room.sugar[focus].visible:
		say("这一份已经拿走了。")
		return
	if tin.size()>=3:
		say("给明天来串门的人也留几块儿。")
		return
	if not choose:
		choose=true
		say("给谁？",1.22)
		return
	var key=FOR[person]
	if key in tin:
		say("有了，给别人挑一份吧。")
		return
	tin[key]=focus
	g.read.feast_tin=tin
	g.snd.fx("paper",-17.,.911)
	if key=="me":
		g.timeline=TASTE[focus].duplicate()
	elif key=="mei":
		g.timeline=[LINE_VARIANTS.give[0]%NAMES[focus],HER[focus]]
	else:
		g.timeline=[LINE_VARIANTS.save[0]%NAMES[focus],LATER[focus]]
	if tin.size()==3:g.timeline.append("远然|铁盘少了三块，盖子刚好扣得上了。")
	finish(g,true)

func palm(g,e,k,click):
	if e is InputEventKey and e.keycode==KEY_SPACE:
		review(g,e.pressed)
		return
	if paper:return
	var dir=0
	if k in [KEY_LEFT,KEY_A,KEY_UP]:dir=-1
	if k in [KEY_RIGHT,KEY_D,KEY_DOWN]:dir=1
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:dir=-1
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:dir=1
		if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:turner=false
	if k in [KEY_R,KEY_BACKSPACE] and choose:
		choose=false
		seconds=.0
		return
	if choose:
		if dir:
			person=posmod(person+dir,3)
			available(g,dir)
			g.snd.fx("paper",-23.,1.174)
		if k>=KEY_1 and k<=KEY_3:
			person=k-KEY_1
			hand(g)
			return
		if click:
			var slot=roundi((e.position.x-screen.x*.5)/(screen.x*.185))+1
			if absf(e.position.y-screen.y+134.)<33. and slot>=0 and slot<3:
				person=slot
				hand(g)
			else:choose=false
			return
		if k in [KEY_E,KEY_ENTER]:hand(g)
		return
	if k>=KEY_1 and k<=KEY_8:
		var n=k-KEY_1
		if room.sugar[n].visible:pick(g,n)
		else:say("那一格里只剩几张纸了。")
	elif dir:around(g,dir)
	elif k in [KEY_E,KEY_ENTER]:hand(g)
	if click:
		var best=screen.y*.111
		var pos=-1
		for j in 8:
			if not room.sugar[j].visible:continue
			var s=g.eye.unproject_position(room.sugar[j].global_position)
			var dist=s.distance_to(e.position)
			if dist<best:
				best=dist
				pos=j
		if pos==focus:hand(g)
		elif pos!=-1:pick(g,pos)
		else:
			turner=true
			last=e.position.x
	if e is InputEventMouseMotion and turner and absf(e.position.x-last)>screen.y*.093:
		around(g,1 if e.position.x<last else -1)
		last=e.position.x

func examine(g):
	if ready>.0:return
	if found:
		finish(g,true)
		return
	ready=.001
	touched=false
	g.snd.fx("key",-24.,.897)

func poke(g,e,k,click):
	if ready>.0:return
	if found:
		if click or k in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_F]:finish(g,true)
		return
	if k==KEY_F:
		focus=point
		examine(g)
		return
	if k in [KEY_E,KEY_SPACE,KEY_ENTER]:
		examine(g)
		return
	var dir=1 if k in [KEY_RIGHT,KEY_D,KEY_DOWN] else (-1 if k in [KEY_LEFT,KEY_A,KEY_UP] else 0)
	if dir:pick(g,focus+dir)
	if k>=KEY_1 and k<=KEY_8:pick(g,k-KEY_1)
	if e is InputEventMouseMotion or click:
		for j in 8:
			if spots[j].distance_to(e.position)<screen.y*.087:
				pick(g,j)
				if click:examine(g)
				return

func input(g,e,k,click):
	if k==KEY_X or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		if playing=="tin" and choose and not paper:
			choose=false
			seconds=.0
			return
		if found:
			finish(g,true)
			return
		finish(g,false)
		return
	if playing=="tin":palm(g,e,k,click)
	else:poke(g,e,k,click)

func fingers(s):
	var j=focus
	var t=minf(s,1.16)
	var lower=(1.-smoothstep(.0,.28,t)) if t>0. else 1.
	var squeeze=smoothstep(.134,.317,t)*(1.-smoothstep(.781,.961,t))
	var high=smoothstep(.281,.491,t)*(1.-smoothstep(.656,.898,t))
	var wobble=sin(t*42.)*(.034 if j!=point else .119)*high
	var pos=room.before[j]+Vector3(.0,.105*high,.0)
	room.pleats[j].position=pos
	room.pleats[j].rotation.z=wobble
	room.pleats[j].rotation.y=(.288 if j in tried else .0)+.17*high
	var gap=.044-.023*squeeze
	for i in 2:
		var k=room.sticks[i]
		k.show()
		var side=2*i-1
		# Only the tips open. The upper ends converge where the fingers hold them.
		var delta=Vector3(.689,.0,.725)*gap*side
		k.rotation=Vector3(.384+.06*high,-.812+side*(.102-.067*squeeze),0.)
		k.position=pos+delta+Vector3.UP*(.012+.035*lower+.034*smoothstep(.889,1.138,t))
	if j!=point:return
	var flight=smoothstep(.428,.716,t)
	if flight>.0 or found:
		room.cap.show()
		room.cap.position=(room.before[j]+Vector3.UP*.071).lerp(Land.PLATE-Vector3.UP*.031,flight if not found else 1.)
		room.cap.rotation.z=sin(PI*flight)*3.53

func lift_one(g,dt):
	if found:return
	if ready==.0:
		fingers(.0)
		return
	ready+=dt
	fingers(ready)
	if not touched and ready>=.51:
		touched=true
		if focus==point:
			g.snd.fx("bowl_edge",-12.,.855)
			say("叮。再拿筷子拨一拨，还能在盘里转。",2.69)
		else:
			g.snd.fx("bobbin",-16.,.76+focus*.038)
			say("只挑着两张皮。还真欠奶奶一个。" if focus==5 else "轻轻的，盘沿上一声闷响。")
	if ready>=1.156:
		ready=.0
		if focus not in tried:tried.append(focus)
		g.read.feast_taps=tried.duplicate()
		room.pleats[focus].rotation.y=.288
		if focus==point:
			found=true
			for piece in room.sticks:piece.hide()

func step(g,dt):
	now+=dt
	seconds=maxf(seconds-dt,.0)
	if screen!=g.ui.size:resize(g)
	if playing!="tin":
		lift_one(g,dt)
		return
	var toward=-PI*.25*focus
	angle=lerp_angle(angle,toward,1.-exp(-dt*11.3))
	room.tray.rotation.y=angle
	for j in 8:
		var sweet=room.sugar[j]
		var up=0.
		if focus==j:up=.127 if choose else .039
		var wished=room.rest[j]+Vector3.UP*up
		if choose and j==focus:wished.z*=.62
		sweet.position=sweet.position.lerp(wished,1.-exp(-dt*10.4))
		sweet.scale=sweet.scale.lerp(Vector3.ONE*(1.53 if focus==j and choose else 1.),1.-exp(-dt*11.))
		sweet.rotation.y=.129*sin(j*2.3)+(.074*sin(now*1.693) if j==focus else .0)

func cellophane(u):
	var w=u.size.x
	var h=u.size.y
	var d=u.press
	var hue=Color(COLOUR[focus])
	var at=Vector2(w*.5,h*.465)
	var paper_width=minf(w*.448,h*.71)
	var corners=PackedVector2Array()
	var r=Transform2D(-.078,at)
	for j in 46:
		var x=lerpf(-paper_width,paper_width,j/45.)
		corners.append(r*Vector2(x,h*(-.314+.004*sin(j*7.1+.027*now))+(j%2)*4.721))
	for j in 46:
		var x=lerpf(paper_width,-paper_width,j/45.)
		corners.append(r*Vector2(x,h*(.322+.006*sin(j*4.92))+(j%2)*3.521))
	u.draw_colored_polygon(corners,Color(hue,.32))
	u.draw_polyline(corners,Color(INK,.44),1.,true)
	for i in range(-7,8):
		var x=paper_width*i*.118
		var a=r*Vector2(x,-h*.31)
		var b=r*Vector2(x+39*cos(3.62*i),.0)
		var c=r*Vector2(x+17*sin(i*1.668),h*.32)
		u.draw_colored_polygon(PackedVector2Array([a,b,c]),Color(hue,.107))
		u.draw_polyline(PackedVector2Array([a,b,c]),Color(INK,.126),1.2,true)
	for s in [-1.,1.]:
		for j in 3:
			var x=s*(.877+j*.023)*paper_width
			u.draw_line(r*Vector2(x,-h*.307),r*Vector2(x,h*.322),Color(INK,.297),1.82,true)
	u.draw_texture_rect(u.grad,Rect2(.0,h-186.,w,187.),false,Color.WHITE)
	d.print_ink(u,"妹妹    "+THROUGH[focus],Vector2(.5*w,h-67),27,INK,d.hand,1,3,.952*w)
	d.print_ink(u,"松开空格    放下糖纸",Vector2(.5*w,h-28),20,PALE,d.hand,1,2,w*.902)

func draw(u):
	if paper:
		cellophane(u)
		return
	var d=u.press
	var width=u.size.x
	var h=u.size.y
	var w=width*.5
	var heading=""
	var text=""
	var help=""
	u.draw_texture_rect(u.grad,Rect2(.0,h-232.,width,233.),false,Color(1.,1.,1.,.962))
	if playing=="tin":
		heading=NAMES[focus]
		var tin=host.read.get("feast_tin",{})
		var all_set=tin.size()==3
		if choose:
			for i in 3:
				var active=i==person
				var given=tin.has(FOR[i])
				var x=w+width*.185*(i-1)
				var label=LABELS[i]+("  已留" if given else "")
				d.print_ink(u,str(i+1)+"  "+label,Vector2(x,h-129.),27 if active else 23,Color("b7aca1") if given else (LIT if active else INK),d.hand,1,2,width*.18)
				if active:u.draw_line(Vector2(x-45,h-119),Vector2(x+41,h-121),LIT,2.1,true)
			heading=""
			text="给她留这块吗？" if person else "先闻闻，认得吗？"
			help="左右挑人    E 递过去    数字直接选    X 放回盘子"
		else:
			text="我妹在里头翻过一遍。哪块好吃她知道。"
			if tin.size()==1:text="盖子别扣上。再挑一份。"
			if tin.size()==2:text="还有一份给"+["自己","妹妹","姑姑"][person]+"。"
			if all_set:text="今儿不吃了。留着明天摆。"
			help="左右转盘    按住空格 透过糖纸看    X 放下" if all_set else "左右转盘    E 拿一块    按住空格 看糖纸    X 放下"
	else:
		if not found:
			for j in 8:
				var p=spots[j]
				if j==focus and ready>.0:p=host.eye.unproject_position(room.pleats[j].global_position)
				if j in tried:
					u.draw_polyline(PackedVector2Array([p+Vector2(-7,-3),p+Vector2(-1,4),p+Vector2(9,-9)]),Color("6d472dba"),3.,true)
				if j==focus:u.draw_arc(p,h*.047,-3.1,-.371,21,LIT,2.7,true)
			heading="第三锅"
			text="挑一只试试。动过的，拿筷子做个记号。"
			help="左右挑    空格 或 点一下 夹起    F 请妹妹找    X 先不夹"
		else:
			heading="五毛钱"
			text="我妹伸出一只手，我爷爷伸出两只。"
			help="空格 或 点一下    取出钢镚儿"
	if heading!="":d.print_ink(u,heading,Vector2(w,h-129.),32 if u.large else 29,LIT,d.hand,1,3,width*.89)
	d.print_ink(u,message if seconds>.0 else text,Vector2(w,h-78.),27 if u.large else 24,INK,d.hand,1,3,width*.952)
	d.print_ink(u,help,Vector2(w,h-34.),22 if u.large else 20,PALE,d.hand,1,2,width*.948)
