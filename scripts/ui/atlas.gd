extends RefCounted
# All geometry is shared by drawing and interaction. Coordinates are relative
# to a 1440×760 safe area within Godot's expanded canvas.
var land=preload("res://scripts/ui/chalk_country.gd").new()
const ThreadBook=preload("res://scripts/ui/threads.gd")
const MILK=Color("ecebdc")
const LIT=Color("ffdfa7")
const FAR=Color("bdcac7")
const FAINT=Color("97aca8")
const PATH=[
	Vector2(139,144),Vector2(139,196),Vector2(139,248),Vector2(139,300),Vector2(139,352),
	Vector2(139,404),Vector2(139,456),Vector2(139,508),Vector2(139,560),Vector2(139,612),
	Vector2(139,671)]
const SHIFT=Vector2(-720,-380)
const ERRATA=Rect2(8,689,144,72)
const BAG=Rect2(166,689,143,72)
const AROUND=Rect2(904,23,164,69)
var near=preload("res://scripts/ui/nearby.gd").new()
var can_look=false
const TOWN=Rect2(722,23,170,69)
var county=preload("res://scripts/ui/county.gd").new()
var ink=preload("res://scripts/ui/map_ink.gd").new()
const PERSON=Rect2(545,23,166,69)
const CHAPTER=Rect2(357,23,178,69)
var slips=preload("res://scripts/ui/route_paper.gd").new()
var invites=preload("res://scripts/ui/invitations.gd").new()
const CLOSE=Rect2(1211,680,245,80)
const ENTER=Rect2(1120,568,287,106)
const SINGLE=Rect2(1214,574,192,65)
const BYWAY=Rect2(1172,17,246,76)
const REPLAY=Rect2(984,573,229,68)
var torn=""
var until=.0
var thread=false
var who=0
var here=""
var anchor_id=""
var saved=[]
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
const ROOM_XY=[Vector2(964,563),Vector2(656,204),Vector2(964,204),Vector2(1270,204),Vector2(1255,483),Vector2(668,483)]
const MARK=["visit","card","mix","proof","rally","umbrella"]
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
	slips.clear()
	ink.reset()
	invites.reset()
	near.active=false
	can_look=not g.ui.title and not g.ui.final and not g.focusing
	branch=0
	thread=false
	here=g.phase if not g.ui.title else ""
	anchor_id=here
	saved.clear()
	torn=""
	until=.0
	var book=g.ui.home.book_for(g)
	for item in book.pages:saved.append(item.id)
	for key in book.written:
		if not key in saved:saved.append(key)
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
			anchor_id=g.saves.pages[g.saves.index].id
			var page=g.saves.read_page(anchor_id)
			if page.has("read"):now=page.read.duplicate()
		visited.clear()
		for j in CHAPTERS.size():
			for bit in CHAPTERS[j].split(" "):
				if now.has(bit) and not j in visited:visited.append(j)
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
	county.sync(self)
	campus=plan or wet
	g.ui.album=true
	if index>=0:g.ui.leaf=index
	elif g.saves.pages.is_empty():g.ui.leaf=clampi(g.ui.leaf,0,9)
	elif not g.saves.pages.is_empty():g.ui.leaf=maxi(0,ThreadBook.root_of(g.saves.pages[g.saves.index].id))
	if not campus:
		branch=nearest_stop(g.ui,county.current)
	g.get_tree().paused=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	time=0.
	g.ui.journal.rustle()

# A checkpoint may sit between two named stops. Keep the exact page for
# the town drawing and fold it back onto the preceding chapter stop.
func nearest_stop(u,id):
	var target=ThreadBook.stop_for(id)
	var list=stops(u)
	for i in list.size():
		if list[i][0]==target:return i
	return 0

func close(g):
	ink.reset()
	invites.reset()
	g.ui.album=false
	g.pause_game(false)
	if g.ui.final:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.ui.journal.rustle()
	g.ui.hint_time=0.

func zone(i):
	if campus:return Rect2(ROOM_XY[i]-Vector2(109,37),Vector2(218,74))
	return Rect2(PATH[i]-Vector2(134,24),Vector2(296,49))

func takeoff(u):
	return Transform2D(.0,u.size*.5+SHIFT)

func stub(u):
	return takeoff(u)*Transform2D(.0,Vector2(334,0))

func stops(u):
	if thread:return ThreadBook.entries(who)
	if u.leaf>=STOPS.size():return []
	return STOPS[u.leaf]

func divisions(u,choices):
	if choices.is_empty():return []
	var owner=ThreadBook.THREAD[who][0] if thread else Book.CONTENTS[u.leaf][2]
	var n=ThreadBook.root_of(choices[0][0])
	return ThreadBook.Atlas.sheets(owner,choices,ThreadBook.Atlas.MOODS[n])

static func sheet_for(pages,which):
	for i in pages.size():
		if which>=pages[i][0] and which<pages[i][1]:return i
	return 0

static func ribbon(i,count):
	var spread=minf(987.,count*274.)
	var step=spread/count
	return Rect2(549.-spread*.5+step*i,163.,step-4.,64.)

func shift_leaf(g,first):
	if first!=branch:
		branch=first
		g.ui.journal.rustle()

static func knot(i,page):
	var n=page[1]-page[0]
	var span=minf(846.,(n-1)*364.)
	var dx=.0 if n<2 else span*((i-page[0])/float(n-1)-.5)
	var wobble=[-.7,1.4,-.3,-1.1,1.,.2,-.6]
	return Vector2(549.+dx,355.+wobble[i%wobble.size()]*4.5)

# Never let an entry on the other side of a fold capture a click.
static func row(i,page):
	if i<page[0] or i>=page[1]:return Rect2()
	var w=clampf(846./maxi(1,page[1]-page[0]-1)-7.,116.,244.)
	return Rect2(knot(i,page)-Vector2(w*.5,21.),Vector2(w,106.))

func sheet_at(u):
	var pages=divisions(u,stops(u))
	return pages[sheet_for(pages,branch)] if pages else []

func fold_mark(u,pages,current,choices):
	if pages.size()<2:return
	var mouse=stub(u).affine_inverse()*u.get_local_mouse_position()
	for i in pages.size():
		var box=ribbon(i,pages.size())
		var origin=box.get_center()
		var page=pages[i]
		var tone=LIT if i==current else (MILK if box.has_point(mouse) else FAR)
		mark(u,page[2],origin+Vector2(.0,.0),27 if i==current else 24,tone,1,box.size.x-23.)
		if i==current:
			strand(u,origin+Vector2(-51,10),origin+Vector2(53,9),Color(tone,.8),1.)

# The county index also uses this mark for the place we are still standing.
func bookmark_flag(u,p):
	u.draw_colored_polygon(PackedVector2Array([p+Vector2(-3,6),p,p+Vector2(4,6)]),Color("ffca82"))

func year_label(id):
	for info in ThreadBook.Atlas.PLACE:
		if id in info[0].split(" "):
			var stamp=info[1].get_slice("    ",0)
			if stamp.begins_with("20"):
				var year=""
				for j in 4:year+="〇一二三四五六七八九"[int(stamp[j])]
				return year+"年"
			if stamp.begins_with("七月"):return "二〇〇一年"
			return stamp
	return ""

func act(g):
	var u=g.ui
	if near.active:near.pick(g,self);return
	if not campus and not thread and u.leaf==10:
		campus=true
		site=0
		return
	close(g)
	if campus:
		g.go_west(site)
	else:
		var where=stops(u)[branch][0]
		if u.title:g.saves.preview(g,where)
		else:g.revisit_chapter(ThreadBook.root_of(where),where)

func change(u,i):
	if thread:
		if who!=i:branch=0
		who=i
	else:
		if u.leaf!=i:branch=0
		u.leaf=i

func page(g,n):
	if n==4 and not can_look:return
	var point="west"
	var list=stops(g.ui)
	if near.active:
		point="west" if wet else county.opening(here)
	elif county.active:
		point=county.current_id()
	elif not campus and not list.is_empty():
		point=list[clampi(branch,0,list.size()-1)][0]
		if not thread and ThreadBook.root_of(county.current)==g.ui.leaf and branch==nearest_stop(g.ui,county.current):
			point=county.current
	var from_town=county.active
	var from_here=near.active
	var from_people=thread
	campus=n==2
	thread=n==1
	county.active=n==3
	near.active=n==4
	branch=0
	if near.active:near.enter(g)
	elif county.active:
		ink.prepare(g,now)
		county.enter(self,point)
	elif thread and point!="west" and point!="" and (not g.ui.title or point!="stop"):
		# Keep the moment under the pencil when turning the page.
		var people=ThreadBook.THREAD
		for j in people.size():
			var i=posmod(who+j,people.size())
			var place=people[i][2].split(" ").find(point)
			if place>=0:
				who=i
				branch=place
				break
	elif n==0 and point!="west" and (from_town or from_here or from_people):
		g.ui.leaf=maxi(0,ThreadBook.root_of(point))
		branch=nearest_stop(g.ui,point)
	g.ui.journal.rustle()

func selected_id(u,underneath=false):
	if invites.active and not underneath:return invites.note().entry
	if near.active or campus:return ""
	if county.active:return county.current_id()
	var pages=stops(u)
	if pages.is_empty():return ""
	return pages[clampi(branch,0,pages.size()-1)][0]

func again(g):
	var id=selected_id(g.ui)
	if id not in saved:return
	var book=g.ui.home.book_for(g)
	var data=book.read_page(id)
	if data.is_empty():
		torn=id
		until=time+3.23
		return
	var request=invites.note().id if invites.active else ""
	close(g)
	g.revisit_chapter(ThreadBook.root_of(id),id,data,book.recovered,request)

func bookmark(u,p,key):
	if key not in saved:return
	var paper=Color("db977d")
	u.draw_colored_polygon(PackedVector2Array([p+Vector2(-4,-9),p+Vector2(5,-8),p+Vector2(4,9),p+Vector2(.66,4),p+Vector2(-5,8)]),paper)
	u.draw_line(p+Vector2(-3,-6),p+Vector2(5,-5),Color("6f423a"),1.,true)

func replay_ink(u,mouse):
	var id=selected_id(u)
	if id not in saved:return false
	var point=Vector2(1013,620)
	bookmark(u,point+Vector2(-16,-9),id)
	var faded=Color("e8b590")
	mark(u,"R    读我的书签",point,26,LIT if REPLAY.has_point(mouse) else faded)
	mark(u,"E    单独选读",Vector2(1394,620),26,LIT if SINGLE.has_point(mouse) else MILK,2)
	var hint="两种选读都不会改动存档" if mode==1 or mode==2 and not u.can_return else "选读不改存档    ·    退格回原处"
	if torn==id and time<until:hint="这页受潮了。还可以单独选读。"
	mark(u,hint,Vector2(1394,660),22,FAR,2,467,u.press.hand)
	return true

func paper_index(u):
	return campus or county.active or near.active or slips.select(u,self)==""

func input(g,ev,k,click):
	var u=g.ui
	if invites.active:
		invites.input(g,self,ev,k,click)
		return
	if county.active and ink.active:
		ink.input(g,self,ev,k,click)
		return
	if k==KEY_J or click and BYWAY.has_point(takeoff(u).affine_inverse()*ev.position):
		if (u.title or can_look) and not wet and not u.side_trip:
			close(g)
			u.home.open(g)
		return
	if k==KEY_V or click and invites.OPEN.has_point(takeoff(u).affine_inverse()*ev.position) and paper_index(u):
		invites.open(g,self,slips.select(u,self))
		return
	if county.active and not u.title and (k==KEY_Z or click and ink.OPEN.has_point(takeoff(u).affine_inverse()*ev.position)):
		ink.enter(g,self)
		return
	if k in [KEY_ESCAPE,KEY_M] or ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:
		close(g)
		return
	if k==KEY_R or click and REPLAY.has_point(takeoff(u).affine_inverse()*ev.position) and selected_id(u) in saved:
		again(g)
		return
	if k==KEY_N and can_look:
		if near.active:close(g)
		else:page(g,4)
		return
	var point=takeoff(u).affine_inverse()*ev.position if click else Vector2(-1,-1)
	if can_look and (k==KEY_B or click and ERRATA.has_point(point)):
		close(g)
		u.journal.open(g)
		return
	if can_look and (k==KEY_I or click and BAG.has_point(point)):
		if near.active and not click:near.inspect(g,self)
		else:
			var name=county.belonging if county.active else ""
			close(g)
			g.ui.pocket.open(g,name)
		return
	if k==KEY_X:
		near.active=false
		if wet:
			close(g)
			g.west.leave(g)
		else:
			campus=true
			site=0
			act(g)
		return
	if k==KEY_G:
		page(g,0 if county.active else 3)
		return
	if k in [KEY_F,KEY_Q,KEY_TAB]:
		page(g,(0 if thread else 1) if k==KEY_TAB else (0 if campus else 2))
		return
	if slips.input(g,self,ev,k,click):return
	var local=k in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]
	var choices=stops(u)
	var total=ThreadBook.THREAD.size() if thread else PATH.size()
	var pages=[] if campus or county.active or near.active else divisions(u,choices)
	var which=sheet_for(pages,branch)
	if k in [KEY_PAGEUP,KEY_PAGEDOWN] and pages.size()>1:
		shift_leaf(g,pages[posmod(which+(1 if k==KEY_PAGEDOWN else -1),pages.size())][0])
		return
	if ev is InputEventMouse:
		var p=takeoff(u).affine_inverse()*ev.position
		var pt=stub(u).affine_inverse()*ev.position
		if click:
			if CLOSE.has_point(p):close(g);return
			if TOWN.has_point(p):page(g,0 if county.active else 3);return
			if can_look and AROUND.has_point(p):page(g,4);return
			if not county.active and not near.active and (SINGLE if selected_id(u) in saved else ENTER).has_point(p):act(g);return
			if PERSON.has_point(p):page(g,0 if thread else 1);return
			if CHAPTER.has_point(p):page(g,0);return
		if near.active:
			near.input(g,self,ev,k,click,p)
			return
		if county.active:
			county.input(g,self,ev,k,click,p)
			return
		# Crossing a date on the way to a note must not turn the page.
		if click:
			if pages.size()>1:
				for i in pages.size():
					if ribbon(i,pages.size()).has_point(pt):
						shift_leaf(g,pages[i][0])
						return
			if not pages.is_empty():
				var strip=pages[which]
				for j in range(strip[0],strip[1]):
					if row(j,strip).has_point(pt):
						var again_here=branch==j
						branch=j
						if again_here or ev.double_click:act(g)
						return
			for i in (ROOM_XY.size() if campus else total):
				if zone(i).has_point(p):
					if campus:
						var again_here=site==i
						site=i
						if again_here or ev.double_click:act(g)
					else:
						change(u,i)
						if not thread and i==10:act(g)
					return
		if ev is InputEventMouseButton:local=pt.x>0.
	if near.active and not (k>=KEY_0 and k<=KEY_9):
		near.input(g,self,ev,k,click,Vector2(-40,-40))
		return
	if county.active and not (k>=KEY_0 and k<=KEY_9):
		county.input(g,self,ev,k,click,Vector2(-40,-40))
		return
	var inc=0
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_WHEEL_UP:inc=-1
		if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:inc=1
	if k in [KEY_LEFT,KEY_UP,KEY_W,KEY_A]:inc=-1
	if k in [KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S]:inc=1
	if inc:
		if campus:site=posmod(site+inc,ROOM_XY.size())
		elif local and choices.size()>1:
			var next=posmod(branch+inc,choices.size())
			if pages.size()>1 and sheet_for(pages,next)!=which:shift_leaf(g,next)
			else:branch=next
		else:change(u,posmod((who if thread else u.leaf)+inc,total))
	if k>=KEY_0 and k<=KEY_9:
		county.active=false
		near.active=false
		campus=false
		thread=false
		change(u,k-KEY_0)
		branch=0
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:act(g)

func traces(i):
	match i:
		0:
			if now.has("rail_wait"):return ["在栏杆上等过她。" if now.rail_wait else "栏杆断了。她在后面。"]
			return ["县中的站牌要搬走了。"] if now.has("bus") else []
		1:
			if now.has("sunspot"):return ["黑板背后还有个操场。","记名字的人，也睁着眼。"] if not now.has("rubbed") else ["黑板背后还有个操场。","检查表的底联还在。"]
			if now.has("empty_list"):return ["检查表上没写名字。"]
			return ["画上的自行车没有座。"] if now.has("looseleaf") else []
		2:
			if now.has("pouch_way"):return ["我俩的路，描了两道。"]
			return ["蓝瓶盖撞到了红的。" if now.has("bumped") else "蓝瓶盖留了一圈粉笔灰。"] if now.has("cap") else []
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
			if now.has("stapler"):a.append("两笔，画上两个人。" if not now.has("byline") else "写了四个字，远陈然满。")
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

func mark(u,txt,p,sz,color=MILK,align=0,width=0,body=null):
	u.press.print_ink(u,txt,p,sz,color,body if body else u.press.hand,align,1,width)

# A pencilled line. The fly-by takes the shape of each run of scenes, with
# one old thread hanging loose on the far side of each decided fork.
func strand(u,a,b,c,fall=15.):
	var path=PackedVector2Array()
	var bend=Vector2(0,fall)
	var l=a.lerp(b,.37)+bend
	var r=a.lerp(b,.68)+bend
	for j in 60:
		var t=j/59.
		var pt=a.bezier_interpolate(l,r,b,t)
		pt+=Vector2(sin(pt.y*.133),sin(pt.x*.17))*sin(PI*t)*.593
		path.append(pt)
	u.draw_polyline(path,Color(c,c.a*.18),3.2,true)
	u.draw_polyline(path,c,1.16,true)

func station(u,at,on,seen):
	var col=LIT if on else (MILK if seen else FAR)
	if on:
		for j in 7:u.draw_circle(at,7+j*2.81,Color(col,.037),true,-1,true)
		u.draw_arc(at,13.3+sin(time*2.668)*.871,-.468,5.67,47,Color(LIT,.89),1.43,true)
	u.draw_circle(at,6.7,Color("1c2627"),true,-1,true)
	u.draw_circle(at,5.7,col,seen,-1. if seen else 1.57,true)

func path_index(u):
	var mouse=takeoff(u).affine_inverse()*u.get_local_mouse_position()
	var titles=ThreadBook.THREAD if thread else Book.CONTENTS
	var count=titles.size() if thread else PATH.size()
	for j in count:
		var active=(who if thread else u.leaf)==j
		var p=PATH[j]+Vector2(-114,10)
		var name=titles[j][0] if thread else ("西楼雨廊" if j==10 else ("换座以后" if j==7 else titles[j][2]))
		if active:u.press.corner(u,p-Vector2(8,12),LIT)
		if not thread:
			var number="外" if j==10 else titles[j][1]
			mark(u,number,p+Vector2(16,-3),21,LIT if active else FAR,1)
			p.x+=56
		mark(u,name,p,31 if active else 26,LIT if active or zone(j).has_point(mouse) else MILK)
		if not thread:
			if j==index:mark(u,"此处",PATH[j]+Vector2(153,6),18,Color("ebbd92"),2)
			elif j in visited or j in leafs:u.draw_circle(PATH[j]+Vector2(156,0),2.7,MILK,true,-1,true)

func detail(u,id,n):
	var parts=traces(n)
	if id in ["apricot","hill","village"]:
		parts=[]
		if now.has("north_shift"):parts=["那天，我替爸爸送了趟货。"]
		if now.has("north_cut"):parts=[preload("res://scripts/play/three_seconds.gd").SUBJECTS[now.north_cut]]
		if now.has("patch_knot"):parts.append("桥上，咱俩拴了个结。")
		elif now.get("patch_note","")=="post":parts.append("铅笔写的十二号。")
		elif now.get("patch_note","")=="keep":parts.append("两股线还在手上。")
		elif now.has("patch_crate"):parts.append("黄黄怀里有颗鸡蛋。")
	if id=="northyard":
		parts=[]
		if now.has("yard_word"):parts=["出入平安，里外各念了一遍。" if now.yard_word=="peace" else "头一个字我小时候认成开。"]
		if now.has("yard_hat"):parts.append("妹妹的红帽子。" if now.yard_hat=="knit" else "一个漏水的桶。")
	if id=="midnight":
		parts=[]
		if now.has("feast_luck"):parts.append("枕头底下有个圆的。" if now.feast_luck=="hide" else "爷爷找了一枚回来。")
		if now.has("feast_tin"):parts.append("盘子里少了%d份。"%now.feast_tin.size())
	if id=="yardmeal":
		parts=[]
		if now.has("yard_shadow"):parts=["爷爷挡住半盏灯。"]
		if now.get("yard_bowls",[]).size()==3:parts.append("勺子下到底。")
	if id=="homebus":
		parts=[]
		if now.has("husk_step"):parts.append("得蹲下来才看得见。")
		if now.has("husk_trace"):parts.append("她把铅笔横着蹭了几下。")
	if id=="oldfair":
		parts=[]
		if now.has("fair_spots"):parts=["铁盒盖儿里，有"+["","一","两","三"][now.fair_spots]+"粒太阳。"]
	if id=="backhill":
		parts=["去年埋的玻璃球，长成了两个。"] if now.get("field_loam",0)&4 else []
	if id=="beanmorning":
		parts=[]
		if now.has("bean_song"):parts.append("街对过传回来%d声。"%now.bean_song.size())
		if now.has("bean_call"):parts.append("秋兰同学。" if now.bean_call=="name" else "三个人答应。")
	if id=="waterlane":
		parts=[]
		if now.has("creek_way"):parts.append("三只小的都过去了。")
		if now.has("creek_leaf"):parts.append("它往下游去了。" if now.creek_leaf=="send" else "小人书里还夹着片叶子。")
	if id=="longstreet":
		parts=[]
		if now.has("town_cake"):parts=["月饼上是"+preload("res://scripts/play/shops.gd").MOTIF[now.town_cake]+"。"]
	if id=="stand":
		parts=[]
		if now.has("flight"):parts=["第一志愿，"+preload("res://scripts/play/airflow.gd").NAMES[now.flight]+"。"]
	if id=="peachyard":
		parts=[]
		if now.has("peach_name"):parts.append("借你的铅笔，写秋兰同学。" if now.peach_name=="school" else "妈字是我写的。")
		if now.has("peach_jar"):parts.append("罐头瓶子带上。")
		if now.has("peach_portions") and not now.has("peach_served"):parts.append("勺子还没拿开。")
	if id=="studio":
		parts=[]
		if now.get("photo_for")=="door":parts.append("一把长勺，一把短的。")
		elif now.get("photo_for")=="glass":parts.append("我下班。那三个字在背面。")
		elif now.has("photo_keep"):parts.append("靠墙的绳子上多了一张。")
		elif now.has("photo_roll"):parts.append("底片上有个小白点。")
	if id=="dorm":
		parts=[]
		if now.has("ferry_port"):parts=["船停在桥底下。" if now.ferry_port=="bridge" else "船到了他家门口。"]
		if now.has("jar_seen"):parts.append({"yard":"短袖晾到了房顶上。","bus":"司机说，都不用下。","whale":"它还留了半截尾巴。"}[now.jar_seen])
		elif now.get("jar_mask",0):parts.append("瓶子里还有半瓶水。")
	if id=="moonoven":
		parts=[]
		if now.has("batch_piece"):parts.append("两个人手上都是油。")
		if now.has("pouch_laces"):parts.append("小孩画的鞋带叫我们系上了。")
	if id=="halfstorey":
		parts=[]
		if now.has("loft_page"):parts.append("有一本书，得坐在台阶上画完。")
		if now.has("loft_ate"):parts.append("梨托在手心里，冰壳上裂开一道缝。")
	var forks=ThreadBook.forks(id,now)
	if not forks.is_empty():
		var foot=Vector2(72,619)
		mark(u,"那天",foot,21,FAR)
		var pitch=Vector2(121,0)
		for j in 2:
			var point=foot+pitch+Vector2(0,j*38-29)
			strand(u,foot+Vector2(62,-6),point,Color(LIT,.74) if j==0 else Color(FAR,.53))
			mark(u,("我记得    " if j==0 else "要是        ")+forks[j],point+Vector2(14,9),23,LIT if j==0 else FAR,0,379)
	elif parts.size()>0:mark(u,parts[0],Vector2(73,617),24,Color("bfcebe"),0,613)

func route(u):
	path_index(u)
	var choices=stops(u)
	if choices.is_empty():
		mark(u,"雨还没停。",Vector2(514,361),45)
		mark(u,"去借一本书，或者借一把伞。",Vector2(516,428),27,FAR)
		return
	branch=clampi(branch,0,choices.size()-1)
	var id=choices[branch][0]
	var n=ThreadBook.root_of(id)
	var year=Book.TIMES.get(id,Book.CONTENTS[n][3])
	var chapter=Book.CONTENTS[n][2]
	var title=ThreadBook.THREAD[who][1] if thread else year_label(id)
	u.draw_set_transform_matrix(stub(u))
	var pages=divisions(u,choices)
	var current=sheet_for(pages,branch)
	var page=pages[current]
	var dy=0. if pages.size()>1 else 28.
	mark(u,title,Vector2(73,136+dy),42,MILK,0,312)
	var name_now=choices[branch][1]
	var suffix=name_now.get_slice(" · ",name_now.get_slice_count(" · ")-1)
	if name_now.contains(" · ") and name_now.get_slice(" · ",0) in year.split(" · "):
		name_now=suffix
	if suffix in year.split(" · ") or name_now==year or id=="monday":name_now=""
	var context=(chapter+"   /   " if thread else "")+year
	if name_now!="" and choices.size()==1:context+="     "+name_now
	mark(u,context,Vector2(1042,137+dy),23,FAR,2,651)
	fold_mark(u,pages,current,choices)
	land.draw(u,page[3],time,knot(branch,page))
	var pointer=stub(u).affine_inverse()*u.get_local_mouse_position()
	var lo=page[0]
	var hi=page[1]
	var last=knot(lo,page)-Vector2(65,1.)
	for j in range(lo,hi+1):
		var pos=knot(j,page) if j<hi else last+Vector2(63,-5.)
		var tint=Color(LIT,.686) if j>lo and j<=branch else Color(FAR,.513)
		if j in [lo,hi]:tint=Color(FAR,.289)
		strand(u,last,pos,tint,6. if j%2==0 else -5.)
		last=pos
	for j in range(lo,hi):
		var pos=knot(j,page)
		var at=choices[j][0]
		var active=j==branch
		var seen=now.has(at) or at in saved
		var name=choices[j][1]
		if hi-lo>4 or pages.size()>1:name=ThreadBook.Atlas.SHORT.get(at,name)
		var width=row(j,page).size.x
		var fork=not ThreadBook.forks(at,now).is_empty()
		if fork:
			var off=Vector2(44,14)
			strand(u,pos,pos+off,Color("d3bf92b8"),4.)
			u.draw_circle(pos+off,2.55,LIT,true,-1,true)
		station(u,pos,active,seen)
		bookmark(u,pos+Vector2(19,-10),at)
		mark(u,name,pos+Vector2(0,47),29 if active else 25,LIT if active or row(j,page).has_point(pointer) else MILK,1,width-5.)
		if at==here:mark(u,"此刻",pos+Vector2(2,78),19,LIT,1)
		var obj=county.KEEPS.get(at,"")
		if obj!="" and (active or seen or hi-lo<=4):
			var offset=Vector2(-43 if at==here else .0,72)
			county.Hatch.mark(u,obj,pos+offset,LIT if active else (Color(FAR,.778) if seen else Color(FAR,.395)),.678 if active else .553,-.181+.091*(j%3))
	var words=ThreadBook.QUESTION.get(id,Book.INSERT[n][1])
	if thread:
		var character=ThreadBook.THREAD[who][0]
		words=ThreadBook.Atlas.ANGLE.get(character,{}).get(id,words)
	mark(u,words,Vector2(72,535),28,MILK,0,539 if slips.select(u,self)!="" else 920)
	detail(u,id,n)
	u.draw_set_transform_matrix(takeoff(u))
	slips.draw(u,self)

func floor_plan(u):
	var cursor=takeoff(u).affine_inverse()*u.get_local_mouse_position()
	var d=u.press
	var anchor=Vector2(964,346)
	var ink=Color("b7cfc488")
	# Coordinate scale matches the actual rooms (the court faces south).
	for i in ROOM_XY.size():
		var p=ROOM_XY[i]
		var drop=Vector2(p.x,anchor.y)
		if i in [1,2,3]:
			for s in [-1,1]:
				var end=p+Vector2(s*136,96)
				d.rule(u,end,p+Vector2(s*136,-77),ink)
				d.rule(u,end,p+Vector2(s*27,96),ink)
				d.rule(u,p+Vector2(0,-77),p+Vector2(s*136,-77),ink)
				u.draw_arc(p+Vector2(27*s,96),30.,-.5*PI if s>0 else PI,0. if s>0 else 1.5*PI,24,ink,1.2,true)
			mark(u,"10"+str(i),p-Vector2(0,35),18,FAR,1,86,d.mono)
		strand(u,drop,Vector2(anchor.x,drop.y),Color("a4bcac63"),12.)
		if i>3:
			var prop=Rect2(p-Vector2(81,31),Vector2(162,62))
			u.draw_rect(prop,Color(ink,.56),false,1.2,true)
			if i==4:d.rule(u,p+Vector2(0,-39),p+Vector2(0,-22),ink,2.)
			if i==5:
				for j in 5:u.draw_arc(p+Vector2(-63+j*32,-31),7.,PI,TAU,12,ink,1.6,true)
		mark(u,ROOMS[i][0],p+Vector2(0,10),29 if i==site else 26,LIT if i==site or zone(i).has_point(cursor) else MILK,1)
		if now.has("west_"+MARK[i]):u.draw_circle(p+Vector2(57,0),2.7,FAR)
		if site==i:d.corner(u,p-Vector2(53,0),LIT)
	for j in 13:d.rule(u,Vector2(514+j*73,335),Vector2(514+j*73,345),ink,4.)
	if wet:
		var p=anchor+Vector2(player.x*27.8,player.z*21.6)
		var dir=Vector2(-sin(face),-cos(face))
		u.draw_circle(p,6.6,Color("ffb58e"),true,-1,true)
		u.draw_arc(p,14.,dir.angle()-.75,dir.angle()+.75,27,Color("ffd5ad"),3.1,true)
	else:mark(u,"连  廊",anchor+Vector2(0,62),22,FAR,1)
	var info=ROOMS[site]
	mark(u,"西楼",Vector2(38,211),42)
	mark(u,info[0],Vector2(38,276),29,LIT)
	mark(u,info[1],Vector2(38,348),25,MILK,0,372)
	mark(u,info[2],Vector2(38,390),25,MILK,0,372)
	var notes=marginalia(site)
	for i in notes.size():mark(u,notes[i],Vector2(38,498+i*39),23,FAR,0,379)
	if wet:mark(u,"橘红色的点是你。",Vector2(38,624),22,FAR)

func draw(u):
	if invites.active or ink.active:u.press.lamplight(u,.65)
	else:u.paper.base(u)
	u.draw_set_transform_matrix(takeoff(u))
	var d=u.press
	var cursor=takeoff(u).affine_inverse()*u.get_local_mouse_position()
	if invites.active:
		invites.draw(u,self,cursor)
		u.draw_set_transform(Vector2.ZERO)
		return
	# The page is headed by a place or a time. Shortcuts stay usable without
	# printing a keyboard above and below every map.
	mark(u,"旧 事",Vector2(22,77),50)
	if ink.active:
		mark(u,"县城      /      图边的空白处",Vector2(338,71),27,LIT)
		county.draw(u,self,cursor)
		ink.menu(u,self,cursor)
		u.draw_set_transform(Vector2.ZERO)
		return
	if paper_index(u):invites.label(u,self,cursor)
	var tab=4 if near.active else (3 if county.active else (2 if campus else (1 if thread else 0)))
	for j in ([0,1,3,4] if can_look else [0,1,3]):
		var area=[CHAPTER,PERSON,Rect2(),TOWN,AROUND][j]
		var on=j==tab
		var label=["日子","同路人","西楼","县城","附近"][j]
		var c=LIT if on or area.has_point(cursor) else FAR
		var p=area.get_center()+Vector2(0,10)
		mark(u,label,p,32 if on else 28,c,1)
		if on:
			var span=label.length()*15
			strand(u,p+Vector2(-span-5,11),p+Vector2(span+8,8),LIT,-1.63)
	if (u.title or can_look) and not wet and not u.side_trip:
		var hot=BYWAY.has_point(cursor)
		mark(u,"J    回北巷",Vector2(1391,75),32,LIT if hot else MILK,2)
		if hot:mark(u,"另一本回忆",Vector2(1191,71),22,FAR,2)
	var help=""
	if near.active:
		near.draw(u,self,cursor)
		help="↑ ↓   选地方        左右翻页" if near.slots.size()>near.LIMIT else ("↑ ↓    选地方" if not near.quiet else "合上图以后，按 H")
	elif county.active:
		county.draw(u,self,cursor)
		help="← →    换地方        ↑ ↓    选往事"
		if county.folds[county.place].size()>1:help="← →   换地方       ↑ ↓   选往事       PgDn   翻页"
		if not u.title:
			county.Hatch.mark(u,"Stub",Vector2(964,731),LIT,.72)
			mark(u,"Z   画两笔",Vector2(995,738),25,LIT if ink.OPEN.has_point(cursor) else MILK)
	else:
		if campus:floor_plan(u)
		else:route(u)
		var head="去"+ROOMS[site][0] if campus else ("翻看西楼" if not thread and u.leaf==10 else "从这里读起")
		var foot="按 X 回原处" if campus else ("单独选读，原来的进度还在" if mode==1 or mode==2 and not u.can_return else "选读期间按退格可回原处")
		if not replay_ink(u,cursor):
			mark(u,"E    "+head,Vector2(1394,606),29,MILK if not ENTER.has_point(cursor) else LIT,2)
			mark(u,foot,Vector2(1394,649),22,FAR,2,408,d.hand)
		help="方向键     选地方" if campus else (("← →   换人" if thread else "← →   换章")+("        ↑ ↓   选日子"))
	if can_look:
		mark(u,"B    错题本",Vector2(27,737),23,LIT if ERRATA.has_point(cursor) else FAR)
		mark(u,"I    口袋",Vector2(181,737),23,LIT if BAG.has_point(cursor) else FAR)
	mark(u,help,Vector2(610 if county.active and not u.title else 752,737),22,MILK,1,563 if county.active else 786,d.hand)
	mark(u,"Esc    合上",Vector2(1394,737),23,LIT if CLOSE.has_point(cursor) else FAR,2,217,d.hand)
	u.draw_set_transform(Vector2.ZERO)
