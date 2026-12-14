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
	Vector2(100,230),Vector2(348,230),Vector2(612,230),Vector2(891,230),
	Vector2(915,418),Vector2(657,418),Vector2(399,418),Vector2(160,418),
	Vector2(387,612),Vector2(814,612),Vector2(129,612)]
const CHAPTERS=[
	"stop alight bus notice",
	"newmate looseleaf",
	"duty erase soda caps",
	"proof breakfast rank findname slip extension",
	"ride downhill palace paper study racks uphill snack",
	"girl book drawer orange podium door window four five home",
	"player satchel answer roll receipt rewind return tin peel exit father saddle gate",
	"monday exhibit stapler dorm bags swipe walkout",
	"camera goodbye",
	"lastdesk lastglass"
]
const INSERT=[
	["末班","一张明天才会贴的告示，","怎么被今晚的雨打湿了？","按铃 · 校门"],
	["开学","她擦掉了我爸旁边的人，","橡皮屑留在袖口。","车座 · 值日表"],
	["值日","粉笔线画在哪儿，","归我们俩说了算。","黑板报 · 汽水"],
	["早读","第一题还没写完，","卷子已经发到第四十页了。","答卷 · 电话"],
	["周六","拐进背巷是下坡。","回家的时候再说。","骑车 · 写生"],
	["午后","我爸开我的家长会。","这个座位他从没坐过。","速写本 · 家长席"],
	["零点","我说过的话，","明早会由全校替我说一遍。","翻面 · 原带"],
	["换座","他们拿一张床单，","放了场电影。","画展 · 寝室 · 晚自习"],
	["毕业","王杰托我再拍一张。","他说校刊缺张空台子的。","取景 · 留地址"],
	["四年","谁把一张伍角车票，","塞进一张卖不出去的桌子？","老座位 · 窗"],
	["自由","课间十分钟，可以借给谁？","雨停前有三间屋亮着灯。","西楼雨廊"]]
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
	g.ui.journal.sound.play()

func close(g):
	g.ui.album=false
	g.pause_game(false)
	if g.ui.final:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.ui.journal.sound.play()
	g.ui.hint_time=0.

func zone(i):
	if campus:return Rect2(ROOM_XY[i]-Vector2(119,39),Vector2(238,81))
	var p=PATH[i]
	var upper=i<4 or i>=8
	return Rect2(p-Vector2(97,78 if upper else 30),Vector2(194,109))

func act(g):
	var id=g.ui.leaf
	if not campus and id==10:
		campus=true
		site=0
		return
	close(g)
	if campus:
		g.go_west(site)
	elif g.ui.title:
		g.saves.preview(g,g.ui.CONTENTS[id][0])
	elif id==index and not done:
		if wet:g.west.leave(g)
	else:g.revisit_chapter(id)

func input(g,ev,k,click):
	var u=g.ui
	var origin=u.size*.5+SHIFT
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
		return
	if ev is InputEventMouse:
		var p=ev.position-origin
		if click:
			if Rect2(557,31,238,67).has_point(p):
				campus=false
				return
			if Rect2(795,31,244,67).has_point(p):
				campus=true
				return
			if Rect2(1091,562,308,77).has_point(p):
				act(g)
				return
			if Rect2(1081,679,338,64).has_point(p):
				close(g)
				return
			if wet and Rect2(45,678,248,72).has_point(p):
				close(g)
				g.west.leave(g)
				return
		if click or ev.position.distance_to(last_mouse)>.7:
			last_mouse=ev.position
			for i in (ROOM_XY.size() if campus else PATH.size()):
				if zone(i).has_point(p):
					if campus:site=i
					else:u.leaf=i
					if click:act(g)
					return
	var inc=0
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_WHEEL_UP:inc=-1
		if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:inc=1
	if k in [KEY_LEFT,KEY_UP,KEY_W,KEY_A]:inc=-1
	if k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S]:inc=1
	if inc:
		if campus:site=posmod(site+inc,ROOM_XY.size())
		else:u.leaf=posmod(u.leaf+inc,PATH.size())
	if k>=KEY_0 and k<=KEY_9:
		campus=false
		u.leaf=k-KEY_0
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:act(g)

func tag(u,s,x,y,px,c=GREEN,f=null,a=0,w=0):
	return u.press.print_ink(u,s,Vector2(x,y),px,c,f,a,0,w)

func paper(u):
	var d=u.press
	Ink.paper(u,Rect2(0,0,1436,748),Color("f1e4c6"))
	for j in 67:
		d.rule(u,Vector2(24+j*21,130),Vector2(24+j*21,662),Color(GREEN,.044))
	for j in 26:d.rule(u,Vector2(24,130+j*21),Vector2(1044,130+j*21),Color(GREEN,.047))
	for x in [361,726,1062]:
		for i in 16:
			d.rule(u,Vector2(x-i*2,2),Vector2(x-i*2,746),Color(INK,.035*(1.-i/16.)),2.)
		d.rule(u,Vector2(x+1,0),Vector2(x+1,748),Color(INK,.16),1.3)
		d.rule(u,Vector2(x+3,0),Vector2(x+3,748),Color(Color.WHITE,.57),1.45)
	for y in [116,119,667]:
		d.rule(u,Vector2(33,y),Vector2(1402,y),Color(GREEN,.87),1. if y==119 else 2.)
	for i in range(18):
		var p=Vector2(1417,143+i*29)
		u.draw_circle(p,3.6,Color("a79774"))
		u.draw_circle(p+Vector2(1,.8),2.4,Color("4d5953"))
	tag(u,"剧情地图",47,82,48,TITLE,d.sign)
	tag(u,"和 平 街    /    七 路",276,76,23,GREEN,d.narrow)
	for i in 2:
		var x=570+227*i
		var on=campus==(i==1)
		if on:d.box(u,Vector2(x,36),Vector2(227,57),GREEN)
		tag(u,["01   学期线路","02   西楼平面"][i],x+113,71,23,WARM if on else GREEN,d.header if on else d.body,1)
	tag(u,"课 间 记 事",1105,69,23,GREEN,d.narrow)
	tag(u,"NO.  ·  07",1391,70,17,RED,d.mono,2)
	tag(u,("X   回原处" if wet else "X   去西楼"),48,717,22,RED,d.header)
	tag(u,"F  翻面       ← →  选站       0 – 9  选章       回车 / 左键  进入",312,716,21,GREEN,d.narrow,0,719)
	tag(u,"M / Esc  合上",1371,717,22,GREEN,d.body,2)

func route(u):
	var d=u.press
	var line=PackedVector2Array([Vector2(100,230),Vector2(951,230),Vector2(990,269),Vector2(990,379),
		Vector2(951,418),Vector2(160,418),Vector2(106,472),Vector2(106,490),Vector2(174,558),
		Vector2(295,558),Vector2(349,612),Vector2(814,612)])
	var accent=Color("38817b")
	u.draw_polyline(line,Color("b7a986"),13.,true)
	u.draw_polyline(line,accent,9.,true)
	for j in [0,4,8]:
		var v=line[j].lerp(line[j+1],.45)
		var n=(line[j+1]-line[j]).normalized()
		u.draw_polyline(PackedVector2Array([v-n.rotated(.67)*10,v,v-n.rotated(-.67)*10]),WARM,2.7,true)
	# Marginal bus transfers are pencil marks, not mandatory checkpoints.
	for t in [[0,1,"站牌","bus"],[1,2,"石桌","cap"],[2,3,"分机","extension"],[4,5,"画室","charcoal"],[5,6,"原带","rewind"],[8,9,"相纸","class_print"]]:
		var p=PATH[t[0]].lerp(PATH[t[1]],.5)
		var s=1 if t[0]<4 else -1
		var c=PENCIL if now.has(t[3]) else Color(PENCIL,.78)
		var end=p+Vector2(0,62*s)
		d.dashed(u,p,end,c,1.45,6.)
		u.draw_circle(end,4.7,c,now.has(t[3]),-1. if now.has(t[3]) else 1.2,true)
		tag(u,t[2],end.x+15,end.y+7,21,c,d.hand)
		if now.has(t[3]):Ink.checkmark(u,end+Vector2(68,1),.51)
	# A hand-drawn route back to the western annex.
	u.draw_polyline(PackedVector2Array([PATH[10],Vector2(207,612),Vector2(261,558),Vector2(287,558)]),RED,4.1,true)
	for i in PATH.size():
		var p=PATH[i]
		var selected=i==u.leaf
		var done_here=i in visited or i in leafs or (i==10 and now.has("west_visit"))
		var c=RED if selected or i==10 else GREEN
		var upper=i<4 or i>=8
		var title=u.CONTENTS[i][2] if i<10 else "西楼"
		var n=u.CONTENTS[i][1] if i<10 else "支"
		u.draw_circle(p,22.,WARM,true,-1,true)
		u.draw_circle(p,19.5,c,done_here or selected,-1. if done_here or selected else 3.,true)
		tag(u,n,p.x,p.y+7.,21,WARM if done_here or selected else c,d.header,1)
		if selected:Ink.oval(u,p,58,55,RED,2.4,-.247)
		var y=p.y+(-42 if upper else 57)
		tag(u,title,p.x,y,30 if selected else 26,c,d.sign if selected else d.hand,1)
		if i==index and not wet or (wet and i==10):
			var q=p+Vector2(0,44 if upper else -44)
			tag(u,"在此",q.x,q.y+6,18,RED,d.hand,1)
	# Transfer arrows along the edge of the school plan.
	tag(u,"●  到过",943,582,20,GREEN,d.hand,1)
	tag(u,"○  未到",943,612,20,GREEN,d.hand,1)
	d.dashed(u,Vector2(866,625),Vector2(1011,625),Color(RED,.89),1.2,5.)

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
		for j in 3:
			var p=Vector2((342+j*67) if side<0 else (749-j*67),467)
			u.draw_circle(p,20.,Color(GREEN,.17))
			u.draw_circle(p,17.,tint,false,1.4,true)
			u.draw_arc(p,9.,.61,5.87,22,tint,1.,true)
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
		0:return ["和平街的站牌要搬走了。"] if now.has("bus") else []
		1:return ["画上的自行车没有座。"] if now.has("looseleaf") else []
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
			if now.has("called"):a.append("第三十七号，答到了。")
			if now.has("rewind"):a.append("听完了原带。")
			elif now.has("receipt"):a.append("原带已经洗掉。")
			return a
		7:
			var a=[]
			if now.has("stapler"):a.append("两笔，画上两个人。" if not now.has("byline") else "写了四个字，周赵远满。")
			if now.has("walkout"):a.append("两个人一起下的楼。" if now.has("returned_signal") else "带走了第二张通校证。")
			return a
		8:return ["相纸夹在错题本里。"] if now.has("class_print") else []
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
	var time_place="西楼   /   "+p[3] if campus else ("自由探索" if i==10 else u.CONTENTS[i][3])
	var loc=1100
	var tag_name="西楼" if campus else ("支线" if i==10 else "第"+u.CONTENTS[i][1]+"章")
	if not campus:
		if i==0:tag_name="序章"
		if i==9:tag_name="尾声"
	tag(u,tag_name,loc,177,21,RED,d.header)
	tag(u,"0"+str(i) if i<10 else "W",1384,181,32,Color(RED,.79),d.mono,2)
	tag(u,heading,loc,238,42,TITLE,d.sign,0,289)
	tag(u,time_place,loc,280,21,GREEN,d.narrow)
	d.dashed(u,Vector2(loc,307),Vector2(1384,307),Color(GREEN,.6),1.1)
	tag(u,p[1],loc,352,23,INK,d.body,0,284)
	tag(u,p[2],loc,390,23,INK,d.body,0,284)
	var evidence=marginalia(i) if campus else traces(i)
	for j in 2:
		d.rule(u,Vector2(loc,469+j*47),Vector2(1384,469+j*47),Color(PENCIL,.274))
		if j<evidence.size():tag(u,evidence[j],loc+5,457+j*47,21,PENCIL,d.hand,0,282)
	if evidence.is_empty():tag(u,"—   "+("可以直接过去" if campus else p[3]),loc,458,21,Color(PENCIL,.92),d.hand,0,279)
	var action="去这里"
	var detail="保留故事里的原位置"
	if not campus:
		if i==10:
			action="展开西楼平面"
			detail="三间屋子，随你先看哪间"
		elif i==index and not done:
			action="回到故事" if wet else "接着走"
			detail="回到离开时的位置"
		else:
			action="从这章读起"
			detail="选读不改动存档" if mode else "选读中按退格键原路返回"
	elif mode==1:detail="自由走走，不改动存档"
	d.box(u,Vector2(1092,563),Vector2(301,65),GREEN)
	tag(u,"E",1128,604,23,WARM,d.mono,1)
	d.rule(u,Vector2(1156,578),Vector2(1156,613),Color(WARM,.57))
	tag(u,action,1274,605,24,WARM,d.header,1)
	tag(u,detail,1242,651,18,GREEN,d.narrow,1,286)

func draw(u):
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("0c1a20b9"))
	var p=u.size*.5+SHIFT
	u.draw_set_transform(p)
	paper(u)
	if campus:floor_plan(u)
	else:route(u)
	inset(u)
	u.draw_set_transform(Vector2.ZERO)
