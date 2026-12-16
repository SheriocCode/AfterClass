extends RefCounted
# Tiny drawings in the margin link directly to the invitation at this stop.
# A lesser checkpoint (the clock shop, for instance) lives at the preceding
# stop in chapter view. It keeps its own entry address for the actual visit.
const Trail=preload("res://scripts/chapters/paper_trail.gd")
const People=preload("res://scripts/ui/threads.gd")
const Book=People.Book
const Sketch=preload("res://scripts/ui/paper_figures.gd")
const AREA=Rect2(957,462,451,101)
const BEFORE=Rect2(958,477,52,78)
const AFTER=Rect2(1355,477,53,78)
const PALE=Color("dfddc4")
const OLD=Color("bbcfbf")
const RUBY=Color("e7a287")
const GOLD=Color("ffdaa0")
var drawings=Sketch.new()
var by_page={}
var by_stop={}
var which={}
var links=[]
var focus=""
var page=0
var first=""

func _init():
	drawings.I=Color("e4e7cfee")
	drawings.L=Color("c3dad9cd")
	drawings.R=Color("ffa786")
	drawings.T=Color("b0d1bedb")
	drawings.P=Color("cad0aeab")
	for pile in Trail.PILES:
		for p in pile.notes:
			if not by_page.has(p.entry):by_page[p.entry]=[]
			by_page[p.entry].append(p)
			var id=People.stop_for(p.entry)
			if not by_stop.has(id):by_stop[id]=[]
			by_stop[id].append(p)

func clear():
	which.clear()
	links=[]
	focus=""
	page=0
	first=""

func group_for(spot,thread):
	if thread and by_page.has(spot):return by_page[spot]
	return by_stop.get(spot,[])

func select(u,a):
	if a.county.active or a.campus or a.near.active:return ""
	var id=a.selected_id(u,true)
	if id=="":return ""
	var tag=("person_" if a.thread else "chapter_")+id
	if a.thread:tag+=str(a.who)
	if focus==tag:return first
	links=group_for(id,a.thread)
	focus=tag
	page=0
	first=""
	if links.is_empty():return ""
	if which.has(tag):page=which[tag]
	else:
		var wanted=People.THREAD[a.who][3] if a.thread and People.THREAD[a.who].size()>3 else {}
		var best=-1
		for j in links.size():
			var p=links[j]
			var rank=0 if a.now.has(p.when) else 2
			if p.entry==id:rank+=1
			if p.entry==a.anchor_id:rank+=4
			if wanted.get(id,"")==p.id:rank+=10
			if rank>best:
				page=j
				best=rank
	first=links[page].id
	return first

func choose(g,a,amount):
	page=posmod(page+amount,links.size())
	which[focus]=page
	first=links[page].id
	g.ui.journal.rustle()

func input(g,a,event,k,click):
	if select(g.ui,a)=="":return false
	var turn=0
	if k in [KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:turn=1 if k==KEY_BRACKETRIGHT else -1
	if event is InputEventMouse:
		var p=a.takeoff(g.ui).affine_inverse()*event.position
		if not AREA.has_point(p):return false
		var button=event.button_index if event is InputEventMouseButton and event.pressed else 0
		if button==MOUSE_BUTTON_WHEEL_UP:turn=-1
		elif button==MOUSE_BUTTON_WHEEL_DOWN:turn=1
		if click:
			if BEFORE.has_point(p) and links.size()>1:turn=-1
			elif AFTER.has_point(p) and links.size()>1:turn=1
			else:a.invites.open(g,a,first)
		if not turn:return true
	if turn and links.size()>1:
		choose(g,a,turn)
		return true
	return false

func draw(u,a):
	if select(u,a)=="":return
	var tr=a.takeoff(u)
	var mouse=tr.affine_inverse()*u.get_local_mouse_position()
	var data=links[page]
	var over=AREA.has_point(mouse)
	u.draw_set_transform_matrix(tr)
	drawings.chalk(u,first,tr,a.time,Vector2(999,485),.394 if over else .381)
	var multi=links.size()>1
	if multi:
		for sign in [-1,1]:
			var hot=BEFORE if sign<0 else AFTER
			var xy=hot.get_center()+Vector2(sign*4,2)
			var col=GOLD if hot.has_point(mouse) else Color(OLD,.813)
			u.draw_polyline(PackedVector2Array([xy+Vector2(-8*sign,-8),xy,xy+Vector2(-8*sign,10)]),col,1.9,true)
			u.draw_line(xy-Vector2(18*sign,1),xy,col,1.65,true)
	var x=1149.
	var trail="V    纸条"
	if multi:trail+="    %d / %d"%[page+1,links.size()]
	a.mark(u,trail,Vector2(x,499),21,GOLD if over else OLD,0,195)
	a.mark(u,data.title,Vector2(x,538),27,GOLD if over else PALE,0,195)
	if a.now.has(data.when):
		var p=Vector2(x-4,545)
		u.draw_polyline(PackedVector2Array([p,p+Vector2(53,1),p+Vector2(112,-3),p+Vector2(93,-6)]),Color(RUBY,.792),1.43,true)
	if multi and over:
		a.mark(u,"[  ]  换张纸",Vector2(1044,480),16,OLD,1,139,u.press.narrow)
