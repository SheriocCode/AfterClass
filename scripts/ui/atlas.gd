extends RefCounted
# Two faces of a folded bus map. Only the reader's decisions mark this copy.
const Ink=preload("res://scripts/ui/paper_ink.gd")
const GREEN=Color("1e504b")
const WARM=Color("e9ddbd")
const INK=Color("273838")
const RED=Color("a43b2b")
const PENCIL=Color("385a77")
const TITLE=Color("243d3c")
const PATH=[
	Vector2(99,211),Vector2(349,211),Vector2(605,211),Vector2(878,211),
	Vector2(906,409),Vector2(647,409),Vector2(385,409),Vector2(160,409),
	Vector2(385,605),Vector2(803,605),Vector2(103,605)]
var prints=preload("res://scripts/ui/street_print.gd").new()
var branch=0
const Book=preload("res://scripts/chapters/timetable.gd")
const CHAPTERS=Book.CHAPTERS
const INSERT=Book.INSERT
const STOPS=Book.STOPS
const ROOMS=[
	["雨廊","西楼的钟走得特别慢。","想回去时，穿过雨棚就到。","院门"],
	["阅览室","有人借走一段课间，","在还书单上写了个假书名。","盖印"],
	["广播站","示范带、窗外、值班室电话。","哪一路能让全校听见？","推子"],
	["暗房","镜头底下有张空走廊。","多照一会儿，看看玻璃。","显影"],
	["球台","墙那边有个手很稳的人。","一打铃，他就失误。","对打"],
	["水房","伞柄上缠满不同的毛线。","最后一个去借的人没登记。","借伞"]]
const ROOM_XY=[Vector2(545,580),Vector2(236,245),Vector2(545,245),Vector2(854,245),Vector2(827,511),Vector2(240,511)]
const MARK=["visit","card","mix","proof","rally","umbrella"]
const SHIFT=Vector2(-718,-374)
var campus=false
var site=0
var index=-1
var visited=[]
var now={}
var player=Vector3.ZERO
var face=0.
var leafs=[]
var wet=false
var done=false
var last_mouse=Vector2(-10,-10)
var mode=0
var time=0.

func sync(g):
	branch=0
	index=-1
	now=g.read.duplicate()
	visited.clear()
	leafs.clear()
	for i in 10:
		for phase in CHAPTERS[i].split(" "):
			if phase==g.phase and not g.ui.title:index=i
			if now.has(phase) and not i in visited:visited.append(i)
			if g.ui.title and g.saves.pages.any(func(d):return d.id==phase) and not i in leafs:leafs.append(i)
	if g.ui.title:
		index=-1
		if not g.saves.pages.is_empty():
			var page=g.saves.read_page(g.saves.pages[g.saves.index].id)
			if page.has("read"):now=page.read.duplicate()
	elif index<0:index=0
	if g.ui.west:
		player=g.player.position-g.west.CENTER
		face=g.player.rotation.y
		site=g.west.nearest(g)
	wet=g.ui.west
	done=g.ui.final
	mode=1 if g.ui.title else (2 if g.ui.side_trip else 0)
	last_mouse=g.ui.get_local_mouse_position()

func open(g,plan=false):
	sync(g)
	campus=plan or wet
	g.ui.album=true
	if index>=0:g.ui.leaf=index
	g.get_tree().paused=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	time=0.
	g.ui.journal.rustle()

func close(g):
	g.ui.album=false
	g.pause_game(false)
	if g.ui.final:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.ui.journal.rustle()
	g.ui.hint_time=0.

func zone(i):
	if campus:return Rect2(ROOM_XY[i]-Vector2(119,39),Vector2(238,81))
	var p=PATH[i]
	var upper=i<4 or i>=8
	return Rect2(p-Vector2(97,78 if upper else 30),Vector2(194,109))

func takeoff(u):
	var t=exp(-time*18.)
	return Transform2D(-.027-.024*t,u.size*.5+SHIFT+Vector2(1,34*t))

func stub(u):
	return Transform2D(.057+.06*exp(-time*20.),u.size*.5+SHIFT+Vector2(1075,2.+46.*exp(-time*16.)))

func row(i,total=4):
	var pitch=30 if total>=7 else (39 if total>4 else 46)
	return Rect2(22,249+i*pitch,314,pitch)
func act(g):
	var id=g.ui.leaf
	if not campus and id==10:
		campus=true
		site=0
		return
	close(g)
	if campus:
		g.go_west(site)
	else:
		var where=STOPS[id][branch][0]
		if g.ui.title:g.saves.preview(g,where)
		else:g.revisit_chapter(id,where)

func change(u,i):
	if u.leaf!=i:branch=0
	u.leaf=i

func input(g,ev,k,click):
	var u=g.ui
	if k in [KEY_ESCAPE,KEY_TAB,KEY_M] or ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:
		close(g)
		return
	if k==KEY_X:
		if wet:
			close(g)
			g.west.leave(g)
		else:
			campus=true
			site=0
			act(g)
		return
	if k in [KEY_F,KEY_Q]:
		campus=not campus
		u.journal.rustle()
		return
	var on_slip=false
	if ev is InputEventMouse:
		var p=takeoff(u).affine_inverse()*ev.position
		var ticket=stub(u).affine_inverse()*ev.position
		var foot=ev.position-u.size*.5-SHIFT
		on_slip=Rect2(-5,-6,378,693).has_point(ticket)
		if click:
			if Rect2(697,17,339,89).has_point(p):
				campus=not campus
				u.journal.rustle()
				return
			if Rect2(8,551,342,83).has_point(ticket):
				act(g)
				return
			if Rect2(1169,683,299,88).has_point(foot):
				close(g)
				return
			if Rect2(-13,685,256,79).has_point(foot):
				if wet:
					close(g)
					g.west.leave(g)
				else:
					campus=true
					site=0
					act(g)
				return
		if click or ev.position.distance_to(last_mouse)>.7:
			last_mouse=ev.position
			if on_slip and not campus and u.leaf<10:
				for i in STOPS[u.leaf].size():
					if row(i,STOPS[u.leaf].size()).has_point(ticket):
						branch=i
						if click:act(g)
						return
			if not on_slip:
				for i in (ROOM_XY.size() if campus else PATH.size()):
					if zone(i).has_point(p):
						if campus:site=i
						else:change(u,i)
						if click:act(g)
						return
	var inc=0
	var local=k in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_WHEEL_UP:inc=-1
		if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:inc=1
		local=on_slip
	if k in [KEY_LEFT,KEY_UP,KEY_W,KEY_A]:inc=-1
	if k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S]:inc=1
	if inc:
		if campus:site=posmod(site+inc,ROOM_XY.size())
		elif local and u.leaf<10 and STOPS[u.leaf].size()>1:
			branch=posmod(branch+inc,STOPS[u.leaf].size())
		else:change(u,posmod(u.leaf+inc,PATH.size()))
	if k>=KEY_0 and k<=KEY_9:
		campus=false
		change(u,k-KEY_0)
		branch=0
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:act(g)

func tag(u,s,x,y,px,c=GREEN,f=null,a=0,w=0):
	return u.press.print_ink(u,s,Vector2(x,y),px,c,f,a,0,w)

func paper(u):
	var d=u.press
	var stock=Color("e9ddbd") if not campus else Color("d3ddc7")
	# A large route sheet folded in thirds. The last fold is under the smaller
	# ticket, which is drawn in a different local coordinate system.
	Ink.paper(u,Rect2(1,6,1084,665),stock)
	for i in range(202):
		var c=Color("80542f",.071+.048*cos(i*31.))
		var x=5.+fmod(i*217.62,1065.)
		var y=13.+fmod(i*47.442,652.)
		d.rule(u,Vector2(x,y),Vector2(x+1.91+cos(i*.6),y-1.7),c,.93)
	for x in [344,709,1047]:
		for i in range(23):
			var pt=Vector2(x-i*1.8,6.)
			d.rule(u,pt,pt+Vector2(4.,664.),Color(INK,.046*(1.-i/23.)),1.86)
		d.rule(u,Vector2(x,6.),Vector2(x+4,670.),Color(INK,.22),1.51)
		d.rule(u,Vector2(x+4,6.),Vector2(x+8.,670.),Color(Color.WHITE,.62),1.422)
	for y in [109,113]:
		d.rule(u,Vector2(34,y),Vector2(1032,y),Color(GREEN,.874),2.33 if y==109 else 1.)
	# Printed monthly pass, the number is surrounded by the old wings logo.
	u.draw_circle(Vector2(76,65),38.5,GREEN,true,-1,true)
	tag(u,"07",75,80,42,stock,d.sign,1)
	for j in range(3):
		d.rule(u,Vector2(107,54+j*8),Vector2(142-j*6,54+j*8),GREEN,4.7)
	tag(u,"西楼平面图" if campus else "剧情地图",158,84,47,TITLE,d.sign)
	tag(u,"北 城 一 中    /    西 楼" if campus else "和 平 街    经   七 一 路",434,75,23,GREEN,d.hand)
	var note=Vector2(851,70)
	var brush=Color(PENCIL,.9)
	tag(u,"翻回七路车" if campus else "背面是西楼",note.x-27,note.y+4,25,brush,d.hand,1)
	u.draw_polyline(PackedVector2Array([note+Vector2(47,-2),note+Vector2(96,2),note+Vector2(117,-8),note+Vector2(127,-19),note+Vector2(125,-31),note+Vector2(114,-34),note+Vector2(101,-26)]),brush,2.,true)
	d.rule(u,note+Vector2(101,-26),note+Vector2(113,-22),brush,2.2)
	d.rule(u,note+Vector2(101,-26),note+Vector2(103,-39),brush,2.4)
	Ink.oval(u,note+Vector2(161,-6),42.,44.,PENCIL,1.7)
	tag(u,"F",note.x+161,note.y+1,22,PENCIL,d.mono,1)
	Ink.tape(u,Vector2(368,15),128.,-.083)

func route(u):
	var d=u.press
	prints.ridge(u)
	var line=PackedVector2Array([Vector2(99,211),Vector2(952,211),Vector2(992,251),Vector2(992,368),
		Vector2(951,409),Vector2(160,409),Vector2(106,463),Vector2(106,483),Vector2(174,551),
		Vector2(295,551),Vector2(349,605),Vector2(803,605)])
	u.draw_polyline(line,Color("b5a67c"),14.,true)
	u.draw_polyline(line,Color("32766e"),9.7,true)
	for j in [0,4,8,10]:
		var v=line[j].lerp(line[j+1],.55)
		var n=(line[j+1]-line[j]).normalized()
		u.draw_polyline(PackedVector2Array([v-n.rotated(.69)*10,v,v-n.rotated(-.69)*10]),WARM,2.9,true)
	u.draw_polyline(PackedVector2Array([PATH[10],Vector2(207,605),Vector2(261,551),Vector2(287,551)]),RED,4.1,true)
	# Station transfers. Only stops one can actually enter have punch holes.
	for i in PATH.size():
		var p=PATH[i]
		var selected=i==u.leaf
		var done_here=i in visited or i in leafs or (i==10 and now.has("west_visit"))
		var c=RED if selected or i==10 else GREEN
		var upper=i<4 or i>=8
		var title=u.CONTENTS[i][2] if i<10 else "西楼"
		var n=u.CONTENTS[i][1] if i<10 else "支"
		u.draw_circle(p,23.42,WARM,true,-1.,true)
		u.draw_circle(p,19.5,c,done_here or selected,-1. if done_here or selected else 2.851,true)
		tag(u,n,p.x,p.y+7.,22,WARM if done_here or selected else c,d.header,1)
		if selected:
			Ink.oval(u,p,63,56,RED,2.41,-.19)
			Ink.oval(u,p+Vector2(1.8,-1.42),58,52,Color(RED,.48),1.55,.217)
		var y=p.y+(-42 if upper else 59)
		tag(u,title,p.x,y,32 if selected else 27,c,d.sign if selected else d.header,1)
		if selected:d.rule(u,Vector2(p.x-title.length()*15.9,y+7),Vector2(p.x+title.length()*16.4,y+4),Color(RED,.8),1.69)
		if (i==index and not wet) or (wet and i==10):
			var q=p+Vector2(51,3.)
			u.draw_circle(q,13.,WARM,true)
			tag(u,"我",q.x,q.y+6,19,RED,d.hand,1)
	prints.tandem(u,Vector2(942,549),1.02,Color(GREEN,.87))
	var pencilled=Color(PENCIL,.824)
	if now.has("ferry_port"):
		prints.fish(u,Vector2(194,499),.83,pencilled)
		prints.fish(u,Vector2(223,515),.491,pencilled)
		tag(u,"周五来放电影",267,517,22,pencilled,d.hand)
	elif now.has("called"):
		tag(u,"有人替我答了一声",201,516,23,pencilled,d.hand)
	else:
		u.draw_circle(Vector2(216,516),6.1,GREEN,true,-1,true)
		tag(u,"这一路的站，都到过了。" if visited.size()>=10 else "涂实的站，去过了。",237,524,20,pencilled,d.hand)
	if now.has("fish"):
		prints.fish(u,Vector2(641,522),.842,pencilled)
		prints.fish(u,Vector2(691,537),.529,pencilled)
	else:
		prints.line(u,[Vector2(704,518),Vector2(747,496),Vector2(728,525),Vector2(721,513),Vector2(704,518)],pencilled,1.84)
		d.rule(u,Vector2(721,513),Vector2(747,496),pencilled,1.35)
		d.dashed(u,Vector2(618,531),Vector2(701,516),pencilled,1.48,6.)
	d.dashed(u,Vector2(856,593),Vector2(987,593),Color(RED,.69),1.22,6.)
	tag(u,"凭 票 乘 车",933,623,20,GREEN,d.hand,1)

func floor_plan(u):
	var d=u.press
	var tint=Color(GREEN,.63)
	d.box(u,Vector2(82,153),Vector2(926,479),Color(GREEN,.59),2.)
	d.box(u,Vector2(84,331),Vector2(922,84),Color(GREEN,.077))
	for j in range(4):
		d.rule(u,Vector2(82+j*309,154),Vector2(82+j*309,331),GREEN,5.)
	for j in range(3):
		var p=ROOM_XY[j+1]
		for side in [-1.,1.]:
			d.rule(u,Vector2(p.x+side*26,331),Vector2(p.x+side*154,331),GREEN,6.)
			d.rule(u,Vector2(p.x+side*26,331),Vector2(p.x+side*26,302),GREEN,1.4)
			d.rule(u,Vector2(p.x+side*49,156),Vector2(p.x+side*123,156),GREEN,4.)
			u.draw_arc(Vector2(p.x+side*26,331),25.7,PI*1.5,(2. if side<0. else 1.)*PI,18,tint,1.5,true)
		tag(u,"10"+str(j+1),p.x,190,19,PENCIL,d.mono,1)
	for i in 12:
		d.box(u,Vector2(106+i*79,399),Vector2(11,11),GREEN)
	tag(u,"连    廊",546,376,22,GREEN,d.narrow,1)
	for side in [-1.,1.]:
		d.dashed(u,Vector2(542+side*66,371),Vector2(544+side*393,371),Color(GREEN,.66),1.3)
	prints.grounds(u)
	for i in ROOM_XY.size():
		var p=ROOM_XY[i]
		var on=i==site
		var name=ROOMS[i][0]
		var mark=now.has("west_"+MARK[i])
		if on:
			d.box(u,p-Vector2(80,29),Vector2(160,58),Color(RED,.08))
			Ink.oval(u,p,170.,64.,RED,2.31,-.046)
		tag(u,name,p.x,p.y+9,30,RED if on else GREEN,d.header if on else d.body,1)
		if mark:Ink.checkmark(u,p+Vector2(73,-12),.62)
	tag(u,"N",57,197,20,INK,d.mono,1)
	d.rule(u,Vector2(57,216),Vector2(57,262),INK,1.7)
	u.draw_colored_polygon(PackedVector2Array([Vector2(50,230),Vector2(57,205),Vector2(64,230),Vector2(57,224)]),INK)
	if wet:
		var you=Vector2(545.+player.x*28.,373.+player.z*22.)
		var heading=Vector2(-sin(face),-cos(face))
		u.draw_circle(you,10.,WARM,true,-1,true)
		u.draw_circle(you,7.,RED,true,-1,true)
		u.draw_arc(you,15.,heading.angle()-.78,heading.angle()+.78,24,RED,3.4,true)
		d.rule(u,you+heading*16,you+heading*22,RED,3.)
		tag(u,"红点是你",115,607,19,RED,d.hand)
	else:tag(u,"院门",545,656,19,RED,d.hand,1)

func traces(i):
	match i:
		0:
			if now.has("rail_wait"):return ["在栏杆上等过她。" if now.rail_wait else "栏杆断了。她在后面。"]
			return ["和平街的站牌要搬走了。"] if now.has("bus") else []
		1:
			if now.has("sunspot"):return ["黑板背后还有个操场。","记名字的人，也睁着眼。"] if not now.has("rubbed") else ["黑板背后还有个操场。","检查表的底联还在。"]
			if now.has("empty_list"):return ["检查表上没写名字。"]
			return ["画上的自行车没有座。"] if now.has("looseleaf") else []
		2:return ["蓝瓶盖撞到了红的。" if now.has("bumped") else "蓝瓶盖留了一圈粉笔灰。"] if now.has("cap") else []
		3:
			var a=[]
			if now.has("meal_place"):a.append(["窗边留了一个座。","算了三百碗绿豆粥。","老师也要家长签字。","带走了一杯早饭。"][clampi(int(now.meal_place),0,3)])
			if now.has("extension"):a.append("一开口就问他中午吃啥。" if now.has("asked_lunch") else "报了自己的名次。")
			return a
		4:return ["车票背面，两条鱼。" if now.has("fish") else "日期下面，写了「等我」。"] if now.has("snack") else []
		5:return ["窗上多了一辆自行车。"] if now.has("orange") else []
		6:
			var a=[]
			if now.has("seat_for"):a.append("多出来的那声到。" if now.seat_for=="row" else "门口有人坐过。")
			elif now.has("called"):a.append("第三十七号，答到了。")
			if now.has("rewind"):a.append("听完了原带。")
			elif now.has("receipt"):a.append("原带已经洗掉。")
			return a
		7:
			var a=[]
			if now.has("stapler"):a.append("两笔，画上两个人。" if not now.has("byline") else "写了四个字，周赵远满。")
			if now.has("walkout"):a.append("两个人一起下的楼。" if now.has("returned_signal") else "带走了第二张通校证。")
			return a
		8:
			var a=[]
			if now.has("class_print"):a.append("相纸夹在错题本里。")
			if now.has("paper_bill"):a.append("姓名栏做了书签。" if now.get("paper_torn") else ("书包轻了不少。" if not now.paper_sold.is_empty() else "三本书都拿回了家。"))
			return a
		9:return ["又见到那张伍角车票。"] if now.has("lastdesk") else []
		10:return ["已去过雨廊。"] if now.has("west_visit") else []
	return []

func marginalia(i):
	if not now.has("west_"+MARK[i]):return []
	match i:
		0:
			if now.has("west_face"):return ["水面上少了一把椅子。","他在等我。"]
			return ["午后，雨。","雨棚下传来搬椅子的声音。"] if now.has("west_mix") or now.has("west_rally") else ["在雨檐下停过。"]
		1:return ["借出十分钟。",["","李佳想睡个午觉。","和王杰一人半张球台。","田昊还在等电话。"][clampi(int(now.west_card),0,3)]]
		2:
			var s={"quiet":"去年那卷示范带。","live":"窗外的笑，跟落地声。","blend":"两路声音叠在了一起。","empty":"什么也没录。满分。","phone":"全楼听到了电话。"}.get(now.west_mix,"录音已交。")
			return ["三班的录音",s]
		3:return ["靠窗有个人。" if now.west_proof=="double" else "走廊空无一人。","交给值周组了。" if now.get("west_pin") else "相纸夹在自己本子里。"]
		4:return ["来回接了 "+str(now.west_rally)+" 板。","墙那边听得见。"]
		5:return ["黄伞还在手里。" if now.get("west_open") else "放回了那把黄伞。"]
	return []

func inset(u):
	var d=u.press
	var i=site if campus else u.leaf
	var p=ROOMS[i] if campus else INSERT[i]
	var heading=p[0] if campus else ("西楼雨廊" if i==10 else u.CONTENTS[i][2])
	var tag_name="西楼" if campus else ("支线" if i==10 else "第"+u.CONTENTS[i][1]+"章")
	if not campus:
		if i==0:tag_name="序章"
		if i==9:tag_name="尾声"
	var warm=Color("f3e7c9")
	var foil=Color("974332")
	var one=not campus and i<10
	var stock=Color("e8dfbf") if campus else warm
	# Tear-off portion of a local day ticket. Uneven end cuts and a carbon
	# impression below the numbers keep it legible on a dim monitor.
	Ink.paper(u,Rect2(0,0,365,677),stock)
	for j in 39:
		var x=j*9.28+4.
		for a in [-1,1]:
			var y=0. if a<0 else 677.
			u.draw_colored_polygon(PackedVector2Array([Vector2(x-4.75,y-a*.31),Vector2(x+4.76,y-a*.31),Vector2(x+2.,y+a*4.42)]),stock)
	d.box(u,Vector2(15,14),Vector2(335,651),Color(foil,.87),1.48)
	d.rule(u,Vector2(22,79),Vector2(344,79),foil,1.69)
	tag(u,"北 城 客 运",36,57,23,foil,d.sign)
	tag(u,"№  "+("00"+str(i) if i<10 else "010")+" • 037",329,58,18,foil,d.mono,2)
	tag(u,tag_name,34,118,23,foil,d.header)
	var date="西楼   /   "+p[3] if campus else ("课间十分钟" if i==10 else u.CONTENTS[i][3])
	if one:date=Book.TIMES.get(STOPS[i][branch][0],date)
	tag(u,date,325,117,19,INK,d.hand,2,183)
	tag(u,heading,36,177,43,TITLE,d.sign,0,291)
	if branch>0 and one:
		tag(u,"从这儿搭一段",37,223,24,PENCIL,d.hand)
	else:
		tag(u,"随车便条",37,222,24,PENCIL,d.hand)
	d.dashed(u,Vector2(33,237),Vector2(329,237),Color(RED,.58),1.27,4.)
	var count=STOPS[i].size() if one else 0
	var foot=255.+count*46.
	if one:
		for j in count:
			var at=row(j,count).get_center()
			var text=STOPS[i][j][1]
			var on=branch==j
			var col=RED if on else PENCIL
			var text_x=78+(2 if j==1 else -1)
			var y=at.y+10.+cos(j*3.6)
			tag(u,text,text_x,y,(25 if on else 23) if count>5 else (27 if on else 25),col,d.hand,0,237)
			d.rule(u,Vector2(38,y+9),Vector2(324,y+6),Color(PENCIL,.18),1.1)
			var tick=Vector2(53,y-9.)
			if on:
				Ink.oval(u,tick,27,25,Color(RED,.9),1.831)
				u.draw_circle(tick,4.74,RED)
				d.rule(u,Vector2(text_x-2,y+7),Vector2(text_x+minf(223.,25.*text.length()),y+4),RED,1.76)
			else:
				u.draw_circle(tick,6.4,Color(INK,.611),true,-1.,true)
				u.draw_circle(tick+Vector2(1.6,1.4),4.7,Color("b9af95"))
			if now.has(STOPS[i][j][0]):Ink.checkmark(u,Vector2(308,y-7.),.61)
		if count>1:
			tag(u,"↑ ↓",305,222,19,RED,d.mono,2)
	if count<=2:
		if not one:
			if campus:
				Ink.oval(u,Vector2(177,304),172,69,RED,2.149,-.123)
				tag(u,["雨 棚","借 阅","试 音","显 影","对 打","借 伞"][i],177,314,33,RED,d.sign,1)
			else:
				prints.bus(u,Vector2(183,298),1.78,foil)
			foot=354.
		tag(u,p[1],37,foot+34,23,INK,d.body,0,284)
		tag(u,p[2],37,foot+72,23,INK,d.body,0,284)
	var evidence=marginalia(i) if campus else traces(i)
	if evidence.is_empty() and one and count>2:evidence=[p[1],p[2]]
	if one and i==7 and STOPS[i][branch][0] in ["village","apricot"]:
		evidence=["桥边有个竹筛。","在村里按 F 录三秒。"] if branch==2 else ["一条狗有四只脚。","踩起豆子来，谁赢？"]
		if now.has("north_cut"):
			evidence=[preload("res://scripts/play/three_seconds.gd").SUBJECTS[now.north_cut],"只留给我们。" if now.north_alone else "班会要放。"]
	if one and i==7 and STOPS[i][branch][0]=="stand":
		evidence=["那摞纸印反了。","她先折了一架黄的。"]
		if now.has("flight"):
			var loc=preload("res://scripts/play/airflow.gd").NAMES[now.flight]
			evidence=["第一志愿，"+loc+"。","两架一起飞过了中线。" if now.get("alongside",false) else "球门里捡到两架黄的。"]
	if one and i==7 and STOPS[i][branch][0]=="dorm" and now.has("ferry_port"):
		evidence=["船停在桥底下。" if now.ferry_port=="bridge" else "船到了他家门口。","田昊说他看见了三条鱼。" if now.get("ferry_hidden") else "还有一块糖，蓝纸包的。"]
	for j in mini(2,evidence.size()):
		tag(u,evidence[j],38,481+j*38,22,PENCIL,d.hand,0,291)
	if evidence.size()==0 and count<3:
		Ink.oval(u,Vector2(275,491),79,74,Color(foil,.75),2.,-.13)
		Ink.oval(u,Vector2(275,491),70,65,Color(foil,.69),1.15,-.13)
		tag(u,"学 生",275,498,22,Color(foil,.9),d.header,1)
	var action="到这里去" if campus else ("翻看西楼" if i==10 else "从这里读起")
	var detail="西楼按 X 返回" if campus else ("西楼雨廊  ·  课间十分钟" if i==10 else ("选读期间不写存档" if mode==1 or (mode==2 and not u.can_return) else "退格可回原处"))
	for j in 21:u.draw_circle(Vector2(11+j*17.,552+sin(j*3.21)),2.09,Color("b3a789"),true,-1.,true)
	tag(u,"E",66,608,29,foil,d.mono,1)
	Ink.oval(u,Vector2(66,597),45,45,foil,2.2,-.087)
	tag(u,action,113,608,30,foil,d.sign)
	prints.line(u,[Vector2(286,596),Vector2(322,594),Vector2(313,586)],foil,2.53)
	d.rule(u,Vector2(322,594),Vector2(311,603),foil,2.363)
	tag(u,detail,183,649,20,GREEN,d.hand,1,302)
	Ink.tape(u,Vector2(209,0),117,-.074)

func draw(u):
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("0a141ac7"))
	u.draw_set_transform_matrix(takeoff(u))
	paper(u)
	if campus:floor_plan(u)
	else:route(u)
	u.draw_set_transform_matrix(stub(u))
	inset(u)
	u.draw_set_transform(u.size*.5+SHIFT)
	var d=u.press
	var controls="← →    选地方           F    翻面           回车 / 左键    过去" if campus else "← →    选章         ↑ ↓    选小站         0 – 9    章号         F    翻面"
	d.print_ink(u,"X   回原处" if wet else "X   去西楼",Vector2(24,738),24,d.OCHRE,d.hand,0,2)
	d.print_ink(u,controls,Vector2(703,739),23,d.CHALK,d.hand,1,2)
	d.print_ink(u,"M / Esc   收好",Vector2(1411,739),24,d.CHALK,d.hand,2,2)
	u.draw_set_transform(Vector2.ZERO)
