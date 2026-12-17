extends RefCounted
# The reverse of a classmate's address page. The ink lines between places are
# actual navigable connections, with the school gate as the common origin.
const ThreadBook=preload("res://scripts/ui/threads.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
const CHALK=Color("e4e3d2")
const HAZY=Color("afc4c4")
const WINDOW=Color("ffdaa0")
const LEAD=Color("8eaba890")
const STREAM=Color("89b2c0a3")
const INK=Color("102029")
const WEST=10
const Way=preload("res://scripts/play/waybill.gd")
const PLACES=Way.PLACES
# Connector polylines give each trail its own bends. The point below the
# playground is also the turn off the main street where the bikes ran free.
const RIVER=[Vector2(623,106),Vector2(673,144),Vector2(697,196),Vector2(720,263),Vector2(771,326),Vector2(859,354),Vector2(874,386),Vector2(940,447),Vector2(955,533),Vector2(947,644)]
const WALL=[Vector2(49,144),Vector2(233,116),Vector2(568,134),Vector2(632,159),Vector2(664,280),Vector2(690,393)]
const SIDE=[Vector2(684,447),Vector2(570,506),Vector2(316,534),Vector2(110,552),Vector2(64,357),Vector2(49,144)]
const STREET=[Vector2(46,661),Vector2(142,612),Vector2(287,605),Vector2(363,623),Vector2(446,605),Vector2(562,564),Vector2(633,568),Vector2(708,498),Vector2(778,526),Vector2(894,572)]
var active=false
var belonging=""
var stuck_to=""
var place=0
var selected=0
var home=0
var lines=[]
var folds=[]
var age=0.
var focus=-1
# Printed dates on the flyleaf come from the same ledger as the notebook.
var dates={}
var inked=[]
var last_time=-1.
var current=""
var pins=[]
var prior=[]

func _init():
	for record in preload("res://scripts/ui/corrections.gd").PLACE:
		for key in record[0].split(" "):dates[key]=record[1].left(7)
	for j in PLACES.size():
		var people=[]
		for key in PLACES[j][1].split(" ",false):people.append([key,ThreadBook.title(key)])
		lines.append(people)
		folds.append(ThreadBook.Atlas.sheets(PLACES[j][0],people,"lane"))
		var trail=[PLACES[j][2]]+PLACES[j][5].lane.duplicate()+[PLACES[2][2]]
		pins.append(trail)

func pick(page):
	for j in lines.size():
		for i in lines[j].size():
			if lines[j][i][0]==page:return Vector2i(j,i)
	return Vector2i(-1,-1)

func opening(page):
	if page=="":return "stop"
	var ch=ThreadBook.root_of(page)
	if ch<0:return "stop"
	var start=Book.CHAPTERS[ch].split(" ",false)
	for j in range(start.find(page),-1,-1):
		if pick(start[j]).x>=0:return start[j]
	return Book.CONTENTS[ch][0]

func sync(a):
	active=false
	focus=-1
	current=opening(a.anchor_id)
	home=WEST if a.wet else pick(current).x
	inked.clear()
	for i in PLACES.size():
		var seen=i==WEST and a.now.has("west_visit")
		for info in lines[i]:
			if info[0] in a.saved or a.now.has(info[0]):seen=true
		inked.append(seen)

func enter(a,id):
	belonging=""
	active=true
	focus=-1
	var index=pick(opening(id))
	select_place(WEST if id=="west" else index.x)
	selected=0 if place==WEST else index.y

func select_place(i):
	place=i
	age=0.
	last_time=-1.
	selected=0
	prior=[]
	# Follow back to the last common fork, never retrace a road over itself.
	var one=pins[home].duplicate()
	var two=pins[i].duplicate()
	if i==home:return
	while one.size()>1 and two.size()>1 and one[-2]==two[-2]:
		one.pop_back()
		two.pop_back()
	for p in one:
		if prior.is_empty() or prior[-1]!=p:prior.append(p)
	two.reverse()
	for p in two:
		if prior[-1]!=p:prior.append(p)

func board(g,a):
	if place==WEST:
		a.page(g,2)
		return
	var id=lines[place][selected][0]
	a.close(g)
	if g.ui.title:g.saves.preview(g,id)
	else:g.revisit_chapter(ThreadBook.root_of(id),id)

func zone(j):
	var b=PLACES[j]
	var p=b[2]
	var text=p+b[3]-Vector2(0,8)
	return Rect2(p-Vector2(26,26),Vector2(52,52)).merge(Rect2(text-Vector2(59,23),Vector2(118,46)))

func leaf():
	for i in folds[place].size():
		if selected<folds[place][i][1]:return i
	return 0

func ear(i):
	var span=416./folds[place].size()
	return Rect2(1006.+i*span,154.,span,49.)

func turn(g,i):
	if leaf()==i:return
	selected=folds[place][i][0]
	g.ui.journal.rustle()

# Off-page memories have no hit area. The last line must end above
# the question, even when the answer wraps or a saved page is offered.
func row(j):
	var page=folds[place][leaf()]
	if j<page[0] or j>=page[1]:return Rect2()
	return Rect2(1003,207+(j-page[0])*43,428,43)

func current_id():
	if place==WEST:return "west"
	return lines[place][selected][0]

func input(g,a,ev,k,click,p):
	var pages=folds[place]
	if pages.size()>1:
		if k in [KEY_PAGEUP,KEY_PAGEDOWN]:
			turn(g,posmod(leaf()+(1 if k==KEY_PAGEDOWN else -1),pages.size()))
			return
		if click:
			for i in pages.size():
				if ear(i).has_point(p):
					turn(g,i)
					return
	if click and a.can_look and Rect2(534,608,420,79).has_point(p) and keepsake(current_id())==belonging and belonging!="":
		a.close(g)
		g.ui.pocket.open(g,belonging)
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE] or click and (a.SINGLE if current_id() in a.saved else a.ENTER).has_point(p):
		board(g,a)
		return
	var amount=0
	if ev is InputEventMouse:
		if ev is InputEventMouseMotion and ev.position.distance_to(a.last_mouse)<1.33:return
		a.last_mouse=ev.position
		focus=-1
		for i in PLACES.size():
			if ev is InputEventMouseButton and not click:break
			if zone(i).has_point(p):
				focus=i
				if click:
					if place!=i:select_place(i)
					elif lines[place].size()>1:selected=posmod(selected+1,lines[place].size())
					else:board(g,a)
				return
		var page=pages[leaf()]
		for i in range(page[0],page[1]):
			if row(i).has_point(p):
				if click:
					var chosen=selected==i
					selected=i
					if chosen or ev.double_click:board(g,a)
				if click or not ev is InputEventMouseButton:return
		if ev is InputEventMouseButton and ev.pressed:
			if ev.button_index==MOUSE_BUTTON_WHEEL_UP:amount=-1
			if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:amount=1
	var next=place
	if k in [KEY_A,KEY_LEFT]:next=posmod(place-1,PLACES.size())
	if k in [KEY_D,KEY_RIGHT]:next=posmod(place+1,PLACES.size())
	if k in [KEY_UP,KEY_W]:amount=-1
	if k in [KEY_DOWN,KEY_S]:amount=1
	if k==KEY_HOME:
		select_place(home)
		if home!=WEST:selected=maxi(0,pick(current).y)
		focus=-1
		return
	if next!=place:
		select_place(next)
		focus=-1
	if amount and not lines[place].is_empty():selected=posmod(selected+amount,lines[place].size())

func pencil(u,xy,color,width=1.22,offset=Vector2.ZERO):
	var previous=null
	for p in xy:
		if previous!=null and previous!=p:u.reply.pencil(u,previous+offset,p+offset,color,width)
		previous=p

func bend(u,xy,color,width=1.2,offset=Vector2.ZERO):
	var scratch=PackedVector2Array()
	for i in xy.size()-1:
		var p=xy[maxi(0,i-1)]
		var q=xy[mini(xy.size()-1,i+2)]
		for j in 15:
			var point=xy[i].cubic_interpolate(xy[i+1],p,q,j/15.)
			scratch.append(point+offset+Vector2(.69*sin(point.y*.237),.51*cos(point.x*.189)))
	scratch.append(xy[-1]+offset)
	u.draw_polyline(scratch,color,width,true)

func path(u,a):
	if prior.size()<2:return
	var draw=PackedVector2Array([prior[0]])
	var length=0.
	for j in range(1,prior.size()):length+=prior[j-1].distance_to(prior[j])
	var travel=length if not u.bob else length*clampf(age*1.83,0.,1.)
	for j in range(1,prior.size()):
		var p=prior[j-1]
		var q=prior[j]
		if travel<=p.distance_to(q):
			draw.append(p.move_toward(q,travel))
			break
		draw.append(q)
		travel-=p.distance_to(q)
	if draw.size()>=2 and draw[0]!=draw[-1]:
		bend(u,draw,Color(WINDOW,.12),5.71)
		bend(u,draw,Color(WINDOW,.89),1.81)
		if age<.542 and u.bob:u.draw_circle(draw[-1],4.4,WINDOW,true,-1,true)

func runnel(u,t):
	bend(u,RIVER,Color(STREAM,.19),18.)
	bend(u,RIVER,STREAM,1.34,Vector2(-9,7))
	bend(u,RIVER,STREAM,1.25,Vector2(11,-6))
	var flow=sin(t*1.279)*1.317 if u.bob else 0.
	for i in range(1,9):
		if i==4:continue
		var p=RIVER[i]
		var v=RIVER[i+1]-p
		for j in 2:
			var a=p+v*(.16+.38*j)+Vector2(flow*(j*2.-1.),0.)
			u.reply.pencil(u,a,a+v*.21,Color(STREAM,.61),1.17)
	for j in range(-2,3):
		var p=Vector2(774,326)+Vector2(-7.6,7.74)*j
		u.draw_line(p-Vector2(10,9),p+Vector2(10,9),Color(CHALK,.61),1.7,true)

# Short notes in the margins change when we return with someone else's things.
const Hatch=preload("res://scripts/ui/doodles.gd")
const Items=preload("res://scripts/play/things.gd")
const KEEPS={
	"studio":"Pen","moonoven":"Pen","halfstorey":"Pen",
	"stop":"Ride","bus":"Pen","newmate":"Rubber","blink":"Rubber","duty":"Chalk","soda":"Cap",
	"proof":"Rubber","rank":"Cap","breakfast":"Meal","slip":"Change","ride":"Ride","palace":"Pen","racks":"Ride",
	"dub":"Note","snack":"Ride","girl":"Sugar","podium":"Pen","window":"Daily","gatehouse":"Pen","player":"Tape","roll":"Tape",
	"return":"Tape","father":"Sugar","monday":"Rubber","northyard":"Sugar","snowcut":"Note","yardmeal":"Sugar","midnight":"Sugar","nightline":"Pen","firelight":"Sugar","exhibit":"Stub","terminal":"Pen","send_17":"Daily","noontable":"Rubber","watchdesk":"Pen","reopen":"Note","village":"Ride","apricot":"Key","hill":"Key","oldfair":"Sugar","longstreet":"Pen","beanmorning":"Sugar","waterlane":"Rubber","backhill":"Rubber","homebus":"Ride",
	"dorm":"Sugar","stand":"Plane","bags":"Daily","swipe":"Daily","walkout":"Note","camera":"Film","goodbye":"Film",
	"sendoff":"Film","mailbox":"Pen","eaves":"Umbrella","blackrag":"Chalk","raincheck":"Umbrella","lastdesk":"Ride","west":"Umbrella"}
func keepsake(id):
	if belonging!="" and id==stuck_to:return belonging
	return KEEPS.get(id,"")

func details(u,a):
	var hi=Color("f3d7a9")
	var shade=Color("aecac6a2")
	var dim=Color("b6c5c180")
	var wire=Color("9dbbb696")
	# Low roofs at the bend, with a little courtyard and a television aerial.
	var ink=hi if place==9 else shade
	bend(u,[Vector2(698,196),Vector2(734,135),Vector2(783,159),Vector2(842,103),Vector2(888,132),Vector2(930,119),Vector2(970,156)],Color(ink,.301))
	pencil(u,[Vector2(834,215),Vector2(853,196),Vector2(899,196),Vector2(919,211),Vector2(869,211),Vector2(853,196)],ink)
	pencil(u,[Vector2(841,209),Vector2(841,228),Vector2(913,225),Vector2(913,212)],ink)
	for j in 3:
		var x=872+j*15
		pencil(u,[Vector2(x,219),Vector2(x,215),Vector2(x+9,215),Vector2(x+9,220)],ink)
		if j==0 and a.now.has("eve_paper"):u.draw_circle(Vector2(x+4,218),2.43,Color("d98671"))
	pencil(u,[Vector2(856,226),Vector2(856,214),Vector2(863,214),Vector2(863,226)],ink)
	pencil(u,[Vector2(898,196),Vector2(898,178),Vector2(890,181),Vector2(908,177)],ink)
	pencil(u,[Vector2(720,464),Vector2(731,460),Vector2(735,463),Vector2(741,457)],wire)
	# The east gate is hinged, the three storeys are pencilled in behind it.
	ink=hi if place==2 else wire
	for j in 2:
		var x=665+j*24
		pencil(u,[Vector2(x,396),Vector2(x-4,384),Vector2(x+1,382),Vector2(x+5,394),Vector2(x+1,395)],ink)
	pencil(u,[Vector2(655,397),Vector2(681,388),Vector2(699,384)],wire)
	ink=hi if place in [3,8] else shade
	pencil(u,[Vector2(397,424),Vector2(401,400),Vector2(480,394),Vector2(496,402),Vector2(496,425),Vector2(474,422)],ink)
	pencil(u,[Vector2(398,423),Vector2(455,422),Vector2(454,394)],ink)
	for j in 2:
		for k in 8:
			var x=405+k*9.85
			var y=408.4+j*8.-k*.6
			u.draw_line(Vector2(x,y),Vector2(x+4.71,y-.227),ink,1.826,true)
	pencil(u,[Vector2(431,397),Vector2(431,375),Vector2(449,378),Vector2(448,385),Vector2(432,383)],Color("ce846cba"),1.542)
	# Behind the classroom, one CRT is still on at the back of row three.
	var computer=Vector2(293,303)
	ink=hi if place==12 else shade
	for col in [-1.,1.]:
		var pt=computer+Vector2(27.*col,3.-col*4.)
		pencil(u,[pt+Vector2(-10,-11),pt+Vector2(9,-12),pt+Vector2(10,3),pt+Vector2(-9,4),pt+Vector2(-10,-11)],ink)
		pencil(u,[pt+Vector2(0,4),pt+Vector2(0,9),pt+Vector2(7,9),pt+Vector2(-7,10)],ink)
		if col>0 and a.now.has("lab_keys"):u.draw_rect(Rect2(pt+Vector2(-6,-9),Vector2(12,9)),Color(hi,.45))
	# Last bend in the road, the clock under the lintel and the post-box.
	# Three floors above the dark gate. The water tower is taller than the roofs.
	ink=hi if place==13 else shade
	pencil(u,[Vector2(844,355),Vector2(844,297),Vector2(913,297),Vector2(913,355),Vector2(844,355)],ink)
	for j in 3:
		for i in 4:
			var xy=Vector2(853.+15.*i,303.+j*14.)
			pencil(u,[xy,xy+Vector2(7,0),xy+Vector2(7,9),xy+Vector2(0,8),xy],ink)
	pencil(u,[Vector2(933,357),Vector2(933,308),Vector2(922,301),Vector2(922,281),Vector2(966,281),Vector2(966,301),Vector2(955,308),Vector2(955,357)],ink)
	pencil(u,[Vector2(919,281),Vector2(935,275),Vector2(953,275),Vector2(971,281)],ink)
	ink=hi if place==14 else shade
	var terminal=Vector2(894,586)
	pencil(u,[terminal+Vector2(-26,10),terminal+Vector2(-27,-17),terminal+Vector2(23,-18),terminal+Vector2(23,9)],ink)
	pencil(u,[terminal+Vector2(-32,-16),terminal+Vector2(2,-26),terminal+Vector2(30,-17)],ink)
	for j in 3:
		var pier=terminal+Vector2(-14+j*13.,-6)
		pencil(u,[pier+Vector2(.0,13.),pier,pier+Vector2(8.,.0),pier+Vector2(8.,12.)],ink)
	u.draw_arc(terminal+Vector2(-2,-13),3.,.12,TAU,18,ink,1.17,true)
	var box=terminal+Vector2(34,-6)
	pencil(u,[box+Vector2(0,17),box,box+Vector2(9,-2),box+Vector2(10,17),box+Vector2(0,17)],ink)
	u.draw_line(box+Vector2(2,3),box+Vector2(8,2),hi if a.now.has("coach_letter") else ink,1.56,true)
	# Bunk beds, the first canteen window and the drooping line over the yard.
	for i in [6,7]:
		ink=hi if place==i else shade
		var b=Vector2(183,219) if i==6 else Vector2(267,216)
		pencil(u,[b,b+Vector2(0,-25),b+Vector2(40,-25),b+Vector2(40,0),b],ink)
		if i==6:
			for j in 3:
				for k in 4:
					var top=b+Vector2(4.+k*9.38,j*6.68-19.)
					u.draw_line(top,top+Vector2.RIGHT*4.91,hi if j+k==3 else ink,1.987,true)
		else:
			for j in 4:
				var pt=b+Vector2(4.+j*9.5,0.)
				u.draw_line(pt,pt+Vector2.UP*12.,ink,1.327,true)
			for j in 2:
				var f=b+Vector2(22+8*j,-29)
				bend(u,[f,f+Vector2(3,-4),f+Vector2(-2,-8),f+Vector2(4,-13)],ink,1.158)
	bend(u,[Vector2(531,513),Vector2(610,537),Vector2(717,508)],dim)
	for pt in [Vector2(531,504),Vector2(717,499)]:pencil(u,[pt+Vector2(-2,41),pt,pt+Vector2(2,13),pt-Vector2(10,-11),pt+Vector2(12,11)],wire)
	# A sagging awning and the striped pole at the barber's.
	ink=hi if place==1 else shade
	pencil(u,[Vector2(345,604),Vector2(343,579),Vector2(404,569),Vector2(405,597)],ink)
	pencil(u,[Vector2(335,591),Vector2(342,577),Vector2(404,569),Vector2(414,578),Vector2(335,591)],ink)
	for j in 7:
		var x=348+8*j
		u.draw_line(Vector2(x,577-j),Vector2(x-2,588-j),ink,1.1,true)
	u.draw_line(Vector2(334,571),Vector2(335,597),Color("ba7563af"),4.21,true)
	for j in 5:pencil(u,[Vector2(329,574+5*j),Vector2(338,571+5*j)],ink)
	# A seven at the terminus, with a small, soft pencil line of exhaust.
	var offset=Vector2(1.71*sin(a.time*1.537),.5*cos(a.time*2.313)) if u.bob else Vector2.ZERO
	var base=Vector2(817,497)+offset
	ink=hi if place==0 else shade
	pencil(u,[Vector2(1,20),Vector2(4,-6),Vector2(65,-4),Vector2(72,10),Vector2(72,22),Vector2(1,20)],ink,1.48,base)
	for j in 5:
		var x=9+10*j
		pencil(u,[Vector2(x,0),Vector2(x+7,.6),Vector2(x+7,9),Vector2(x,8),Vector2(x,0)],ink,1.09,base)
	for j in [14,57]:
		u.draw_circle(base+Vector2(j,21),5.,INK,true,-1,true)
		u.draw_arc(base+Vector2(j,21),4.91,.126,TAU,16,ink,1.52,true)
	pencil(u,[Vector2(58,-1),Vector2(66,.4),Vector2(61,11)],ink,1.41,base)
	pencil(u,[Vector2(-16,16),Vector2(-3,14)],dim,.94,base)

func keeps(u,a):
	var id=keepsake(current_id())
	var b=Vector2(547,673)
	var line=PLACES[place][5].margin
	var after=a.now.has(Items.key(line[0]))
	var source=id!="" and belonging==id
	var c=WINDOW if after or source else HAZY
	if id!="":Hatch.mark(u,id,b+Vector2(3,3),c,.991,-.145)
	var memory=Items.OBJECT[id][0]+"    ·    I   再翻一翻" if source else line[1 if after else 2]
	a.mark(u,memory,b+Vector2(39,8),23,c,0,356)


func outline(u,a):
	# An imperfect survey drawn from the gate, not a geographic background.
	pencil(u,WALL,LEAD)
	pencil(u,SIDE,LEAD)
	for j in [WALL,SIDE]:
		for i in range(1,j.size()):
			var a1=j[i-1]
			var b=j[i]
			for k in floori(a1.distance_to(b)/32):
				var tail=a1.move_toward(b,12.+k*32.)
				u.draw_line(tail,tail+(a1-b).normalized().orthogonal()*6.,Color(LEAD,.55),1.,true)
	for i in pins.size():
		if i==2:continue
		bend(u,pins[i],Color(LEAD,.48 if inked[i] else .255))
	bend(u,STREET,LEAD,1.46)
	bend(u,STREET,Color(LEAD,.68),1.18,Vector2(1.,9.4))
	for j in 3:
		var x=169.321+j*7.5
		u.draw_arc(Vector2(x,401),44.-j*7.,PI*.5,PI*1.5,44,LEAD,1.13,true)
		u.draw_arc(Vector2(283.,401),44.-j*7.,-PI*.5,PI*.5,44,LEAD,1.13,true)
		for s in [-1,1]:
			var y=401.+s*(44.-j*7.)
			u.reply.pencil(u,Vector2(x,y),Vector2(283.,y),LEAD,1.07)
	# Two wheels leaning uphill. A short line ends before a hand-drawn crest.
	var p=Vector2(282,607)
	var ink=Color(HAZY,.77)
	var q=p+Vector2(43,3)
	u.draw_arc(p,13.,.1,TAU,31,ink,1.37,true)
	u.draw_arc(q,13.,.0,TAU,31,ink,1.38,true)
	pencil(u,[p,p+Vector2(8,-16),p+Vector2(31,-12),p+Vector2(19,2),p],ink)
	pencil(u,[q,q-Vector2(13,24),q-Vector2(16,28),q-Vector2(7,28)],ink)
	pencil(u,[p+Vector2(18,1),p+Vector2(3,-23),p-Vector2(4,23)],ink)
	a.mark(u,"回家是上坡",Vector2(258,665),21,HAZY,1)
	a.mark(u,"县  中",Vector2(445,216),22,Color(HAZY,.83),1)
	for j in 2:
		var x=850+j*23
		pencil(u,[Vector2(x-19,264),Vector2(x,231+j*4),Vector2(x+26,265)],LEAD)
	a.mark(u,"北巷",Vector2(923,267),21,HAZY,1)
	for v in [Vector2(84,196),Vector2(112,458),Vector2(598,178),Vector2(676,550),Vector2(103,476),Vector2(632,363),Vector2(365,471),Vector2(799,182)]:
		for j in 2:
			var t=v+Vector2(9*j,4*sin(v.x)*j)
			pencil(u,[t-Vector2(0,8),t+Vector2(0,12)],LEAD,.94)
			pencil(u,[t-Vector2(3,2),t-Vector2(.8,13),t+Vector2(3.5,-1),t-Vector2(2,2)],Color(LEAD,.81),.99)

func draw(u,a,mouse):
	var d=u.press
	var tip="西楼这边还有几间屋子。" if place==WEST else ThreadBook.QUESTION.get(current_id(),"")
	if last_time>=0.:age+=maxf(a.time-last_time,0.)
	last_time=a.time
	runnel(u,a.time)
	outline(u,a)
	details(u,a)
	path(u,a)
	if not a.ink.active and a.now.has("pouch_way"):
		Way.trace(u,a.now.pouch_way)
		if place==3:tip="蓝线是我，旁边的红线是她。"
	a.ink.draw(u,mouse,self)
	if not a.ink.active:keeps(u,a)
	for j in PLACES.size():
		var hot=place==j
		var ink=WINDOW if hot or focus==j else CHALK
		var m=PLACES[j]
		var at=m[2]
		var label=at+m[3]
		var width=m[0].length()*26.
		if hot:d.rule(u,label+Vector2(-width*.553,9),label+Vector2(width*.559,5),Color(ink,.77),1.39)
		if hot or j==home:
			var trace=Color(WINDOW,.69) if hot else Color(CHALK,.633)
			u.draw_arc(at,17.6+sin(a.time*2.1)*.66,.147,5.78,57,trace,1.4,true)
		var on=inked[j]
		u.draw_circle(at,7.6,INK,true,-1,true)
		u.draw_circle(at,5.24,ink,on,-1. if on else 1.68,true)
		u.press.print_ink(u,m[0],label,29 if hot else 25,ink,u.press.hand,1,3 if not a.ink.marks.is_empty() else 1)
		if j==home and a.mode!=1:a.mark(u,"我",at+m[5].me,19,Color("ffbd8c"),1)
		elif j==home and a.anchor_id!="":a.bookmark(u,at+m[5].me,a.anchor_id)
	if a.ink.active:return
	var notes=PLACES[place]
	var list=lines[place]
	a.mark(u,notes[0],Vector2(1019,146),38,WINDOW)
	var pages=folds[place]
	var page=pages[leaf()]
	if pages.size()==1:
		a.mark(u,notes[4],Vector2(1021,187),23,HAZY,0,382)
	else:
		for i in pages.size():
			var tab=ear(i)
			var pt=tab.get_center()+Vector2(0,8)
			var ink=WINDOW if i==leaf() else (CHALK if tab.has_point(mouse) else HAZY)
			a.mark(u,pages[i][2],pt,26 if i==leaf() else 23,ink,1,tab.size.x-8.)
			if i==leaf():d.rule(u,pt+Vector2(-31,9),pt+Vector2(28,5),Color(ink,.76),1.16)
			for j in range(pages[i][0],pages[i][1]):
				if a.here==list[j][0]:a.bookmark_flag(u,pt+Vector2(-32,-12))
	if place==WEST:
		a.mark(u,"阅览室   广播站   暗房",Vector2(1021,287),24)
		a.mark(u,"乒乓球台   水房",Vector2(1021,341),24)
	for j in range(page[0],page[1]):
		var key=list[j][0]
		var pt=row(j).position+Vector2(24,30)
		if j==selected:d.corner(u,pt-Vector2(15,8),WINDOW)
		var ink=WINDOW if j==selected or row(j).has_point(mouse) else CHALK
		a.mark(u,dates[key],pt+Vector2(4,-1),20,Color(ink,.88),0,84,d.narrow)
		a.mark(u,list[j][1],pt+Vector2(108,0),27 if j==selected else 24,ink,0,240)
		if a.here==key:a.mark(u,"此刻",pt+Vector2(363,0),19,WINDOW,2)
		if key in a.saved:a.bookmark(u,pt+Vector2(378,-8),key)
		elif a.now.has(key):u.draw_circle(pt+Vector2(378,-7),3.91,HAZY,true,-1,true)
	var pos=Vector2(1022,568)
	if tip.length()>16:
		var cut=tip.find("。")+1
		if not cut or cut>=tip.length():cut=tip.find("，")+1
		if cut>0 and cut<tip.length():
			a.mark(u,tip.left(cut),pos-Vector2(0,29),23,CHALK,0,395)
			tip=tip.substr(cut)
	a.mark(u,tip,pos,23,CHALK,0,397)
	if a.replay_ink(u,mouse):return
	var press=a.ENTER.has_point(mouse)
	a.mark(u,"E    "+("翻开西楼" if place==WEST else "从这里读起"),Vector2(1394,623),29,WINDOW if press else CHALK,2)
	var hint="按 X 可以回来" if place==WEST else ("选读不会改动存档" if a.mode==1 or a.mode==2 and not u.can_return else "选读期间按退格可回原处")
	a.mark(u,hint,Vector2(1394,663),20,HAZY,2,407,d.narrow)
