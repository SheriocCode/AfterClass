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
# Name, an actual stop, pin, lettering offset, pencil note.
const PLACES=[
	["县中站","stop bus",Vector2(778,526),Vector2(10,63),"听见刹车声就得跑。"],
	["后街","ride palace racks dub snack",Vector2(446,605),Vector2(-12,51),"下坡。两家理发店挨着。"],
	["东门","father camera goodbye",Vector2(692,419),Vector2(59,9),"从这儿出去才算放学。"],
	["三班","newmate blink duty proof rank monday",Vector2(440,310),Vector2(-19,-29),"靠窗第三排。"],
	["年级组","slip girl podium window return",Vector2(560,235),Vector2(-4,-31),"走廊那头就是办公室。"],
	["大操场","soda player roll stand",Vector2(170,402),Vector2(61,9),"绕五圈，就够一节早读。"],
	["宿舍","dorm",Vector2(145,207),Vector2(-7,-27),"一楼三盏灯，三楼一盏灯。"],
	["一食堂","breakfast",Vector2(337,194),Vector2(-9,-24),"门口常年停着辆三轮。"],
	["教学楼","exhibit bags swipe walkout blackrag raincheck lastdesk",Vector2(487,435),Vector2(2,47),"往上两层，往前四年。"],
	["河湾村","village apricot hill",Vector2(878,177),Vector2(-12,-35),"末班车往回开，还得再换一趟。"],
	["西楼","",Vector2(153,305),Vector2(-24,-32),"雨天，窗户上有字。"]]
# Connector polylines give each trail its own bends. The point below the
# playground is also the turn off the main street where the bikes ran free.
const TO_GATE=[
	[Vector2(736,499),Vector2(699,475)],
	[Vector2(563,563),Vector2(598,509),Vector2(626,471)],
	[],
	[Vector2(490,327),Vector2(582,332),Vector2(620,408)],
	[Vector2(620,254),Vector2(610,350),Vector2(639,408)],
	[Vector2(243,490),Vector2(345,499),Vector2(383,410),Vector2(556,388),Vector2(594,416)],
	[Vector2(239,190),Vector2(276,244),Vector2(342,316),Vector2(372,388),Vector2(557,385),Vector2(594,416)],
	[Vector2(339,265),Vector2(373,388),Vector2(557,385),Vector2(594,416)],
	[Vector2(529,444),Vector2(589,416)],
	[Vector2(868,229),Vector2(817,269),Vector2(790,314),Vector2(766,333),Vector2(717,366)],
	[Vector2(241,299),Vector2(343,316),Vector2(373,388),Vector2(557,385),Vector2(594,416)]]
const RIVER=[Vector2(623,106),Vector2(673,144),Vector2(697,196),Vector2(720,263),Vector2(771,326),Vector2(859,354),Vector2(874,386),Vector2(940,447),Vector2(955,533),Vector2(947,644)]
const WALL=[Vector2(49,144),Vector2(233,116),Vector2(568,134),Vector2(632,159),Vector2(664,280),Vector2(690,393)]
const SIDE=[Vector2(684,447),Vector2(570,506),Vector2(316,534),Vector2(110,552),Vector2(64,357),Vector2(49,144)]
const STREET=[Vector2(46,661),Vector2(142,612),Vector2(287,605),Vector2(363,623),Vector2(446,605),Vector2(562,564),Vector2(633,568),Vector2(708,498),Vector2(778,526),Vector2(894,572)]
const END=Rect2(996,590,427,91)
var active=false
var place=0
var selected=0
var home=0
var lines=[]
var age=0.
var focus=-1
# Printed dates on the flyleaf come from the same ledger as the notebook.
var dates={}
const YOU=[Vector2(19,-21),Vector2(21,-23),Vector2(-45,-6),Vector2(21,23),Vector2(19,24),Vector2(4,30),Vector2(27,9),Vector2(25,15),Vector2(-45,1),Vector2(28,11),Vector2(-6,37)]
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
		var trail=[PLACES[j][2]]+TO_GATE[j].duplicate()+[PLACES[2][2]]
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
	current=opening(a.here)
	home=WEST if a.wet else pick(current).x
	inked.clear()
	for i in PLACES.size():
		var seen=i==WEST and a.now.has("west_visit")
		for info in lines[i]:
			if info[0] in a.saved or a.now.has(info[0]):seen=true
		inked.append(seen)

func enter(a,id):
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

func row(j):
	return Rect2(1003,207+j*46,428,46)

func current_id():
	if place==WEST:return "west"
	return lines[place][selected][0]

func input(g,a,ev,k,click,p):
	if k in [KEY_E,KEY_ENTER,KEY_SPACE] or click and END.has_point(p):
		board(g,a)
		return
	var amount=0
	if ev is InputEventMouse:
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
		for i in lines[place].size():
			if row(i).has_point(p):
				if click or ev is InputEventMouseMotion:selected=i
				if click:board(g,a)
				if not ev is InputEventMouseButton:return
		if ev is InputEventMouseButton and ev.pressed:
			if ev.button_index==MOUSE_BUTTON_WHEEL_UP:amount=-1
			if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:amount=1
	var next=place
	if k in [KEY_A,KEY_LEFT]:next=posmod(place-1,PLACES.size())
	if k in [KEY_D,KEY_RIGHT]:next=posmod(place+1,PLACES.size())
	if k in [KEY_UP,KEY_W]:amount=-1
	if k in [KEY_DOWN,KEY_S]:amount=1
	if k==KEY_HOME:next=home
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
	a.mark(u,"县  中",Vector2(451,222),22,Color(HAZY,.83),1)
	for j in 2:
		var x=850+j*23
		pencil(u,[Vector2(x-19,264),Vector2(x,231+j*4),Vector2(x+26,265)],LEAD)
	a.mark(u,"北巷",Vector2(918,260),21,HAZY,1)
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
	path(u,a)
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
		a.mark(u,m[0],label,29 if hot else 25,ink,1)
		if j==home:a.mark(u,"我",at+YOU[j],19,Color("ffbd8c"),1)
	var notes=PLACES[place]
	var list=lines[place]
	a.mark(u,notes[0],Vector2(1019,146),38,WINDOW)
	a.mark(u,notes[4],Vector2(1021,187),23,HAZY,0,382)
	if place==WEST:
		a.mark(u,"阅览室   广播站   暗房",Vector2(1021,287),24)
		a.mark(u,"乒乓球台   水房",Vector2(1021,341),24)
	for j in list.size():
		var key=list[j][0]
		var pt=row(j).position+Vector2(24,30)
		if j==selected:d.corner(u,pt-Vector2(15,8),WINDOW)
		var ink=WINDOW if j==selected else CHALK
		a.mark(u,dates[key],pt+Vector2(4,-1),20,Color(ink,.88),0,84,d.narrow)
		a.mark(u,list[j][1],pt+Vector2(108,0),27 if j==selected else 24,ink,0,240)
		if a.here==key:a.mark(u,"此刻",pt+Vector2(371,0),19,WINDOW,2)
		elif a.now.has(key) or key in a.saved:u.draw_circle(pt+Vector2(356,-7),3.91,HAZY,true,-1,true)
	var pos=Vector2(1022,564)
	if tip.length()>16:
		var cut=tip.find("。")+1
		if not cut or cut>=tip.length():cut=tip.find("，")+1
		if cut>0 and cut<tip.length():
			a.mark(u,tip.left(cut),pos-Vector2(0,29),23,CHALK,0,395)
			tip=tip.substr(cut)
	a.mark(u,tip,pos,23,CHALK,0,397)
	var press=END.has_point(mouse)
	a.mark(u,"E    "+("翻开西楼" if place==WEST else "从这里读起"),Vector2(1394,623),29,WINDOW if press else CHALK,2)
	var hint="按 X 可以回来" if place==WEST else ("选读不会改动存档" if a.mode==1 or a.mode==2 and not u.can_return else "选读期间按退格可回原处")
	a.mark(u,hint,Vector2(1394,663),20,HAZY,2,407,d.narrow)
