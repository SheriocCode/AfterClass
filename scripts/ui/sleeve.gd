extends RefCounted
# The bus window stays live. Pick a save by its last words or by a mark.
const Book=preload("res://scripts/chapters/timetable.gd")
const Threads=preload("res://scripts/ui/threads.gd")
var details=""
var book
var last_id=""
var chapter=0
var label=""
var when=""
var quotes=[]
var duplicate_print=false
var is_back=false
var turn=0.
var slip=0.
var missed=false
var grace=0.

func attach(saves):
	book=saves
	last_id=""
	is_back=false
	turn=0.
	grace=0.

func showable():
	return book and not book.pages.is_empty()

func center(u):
	return Vector2(u.size.x*.748,u.size.y*.428)

func pressed(u,at):
	var p=at-center(u)
	if at_mark(p)>=0:return "seek"
	if absf(p.x)<309. and p.y>=212. and p.y<=292.:
		if p.x>146.:return "turn"
		if p.x< -117.:return "previous" if p.x< -216 else "next"
		return "resume"
	if absf(p.x)<274. and p.y>=-201. and p.y<212.:return "resume"
	return ""

static func chapter_for(id):
	for j in Book.CHAPTERS.size():
		if id in Book.CHAPTERS[j].split(" "):return j
	return 0

func jump_chapter(direction):
	var start=chapter_for(book.pages[book.index].id)
	for i in range(1,Book.CHAPTERS.size()):
		var dest=posmod(start+direction*i,Book.CHAPTERS.size())
		var at=0
		for page in book.pages:
			if chapter_for(page.id)==dest:return at-book.index
			at+=1
	return 0

func respond(g,ev,key,click):
	if not showable():return false
	var u=g.ui
	var choosing=u.press.cursor==1
	var action=""
	if ev is InputEventMouseButton and ev.pressed:
		match ev.button_index:
			MOUSE_BUTTON_WHEEL_UP:action="previous"
			MOUSE_BUTTON_WHEEL_DOWN:action="next"
			MOUSE_BUTTON_RIGHT:
				if choosing:action="turn"
			MOUSE_BUTTON_LEFT:
				if choosing:action=pressed(u,ev.position)
	if click and action=="":action=u.resume_action(ev.position)
	var step=0
	if action=="seek":
		step=at_mark(ev.position-center(u))-book.index
		action="jump"
	match key:
		KEY_F:
			if choosing:action="turn"
		KEY_LEFT:action="previous"
		KEY_RIGHT:action="next"
		KEY_PAGEUP,KEY_PAGEDOWN:
			step=jump_chapter(-1 if key==KEY_PAGEUP else 1)
			action="jump"
		KEY_HOME:
			action="jump"
			step=-book.index
	if action=="":return false
	u.press.cursor=1
	u.press.nav_key=true
	u.press.seen_mouse=u.get_local_mouse_position()
	match action:
		"turn":
			is_back=not is_back
			if not u.bob:turn=1. if is_back else 0.
		"load","resume":
			book.resume(g)
			return true
		_:
			if action!="jump":step=-1 if action=="previous" else 1
			book.select(g,step)
			slip=signf(step)
	g.snd.fx("paper",-17,.911 if is_back else 1.049)
	return true

func advance(u,dt):
	if not showable():return
	slip=move_toward(slip,0.,dt*5.)
	turn=move_toward(turn,1. if is_back else 0.,dt*3.61)
	if u.press.cursor!=1:
		is_back=false
		turn=0.
		grace=0.
	elif u.press.row(u,1).has_point(u.get_local_mouse_position()):grace=.23
	else:grace=maxf(0.,grace-dt)

static func stamp(t):
	if not (t is float or t is int) or not is_finite(t) or t<0 or t>253402214399.:return "----.--.--"
	var d=Time.get_datetime_dict_from_unix_time(int(t)+int(Time.get_time_zone_from_system().bias)*60)
	return "%04d.%02d.%02d  %02d:%02d"%[d.year,d.month,d.day,d.hour,d.minute]

func develop(u):
	var active=book.pages[book.index]
	if last_id==active.id:return
	last_id=active.id
	chapter=chapter_for(last_id)
	label=Book.PAGES[last_id].get_slice("  ",1)
	if label.is_empty():label=Book.PAGES[last_id]
	var data=active if active.has("history") else book.read_page(last_id)
	missed=data.is_empty()
	duplicate_print=not active.has("history") and book.recovered and not missed
	when=stamp(data.get("time",active.time))
	details=Threads.QUESTION.get(last_id,Book.INSERT[chapter][1])
	quotes.clear()
	# Don't store the saved drawing/photo buffers in the title scene.
	var log=data.get("history",[])
	for j in range(log.size()-1,-1,-1):
		if not u.replay.safe_quote(log[j]):continue
		if log[j][1].strip_edges()=="":continue
		quotes.push_front(log[j])
		if quotes.size()>=4:break

func row_x(index):
	return lerpf(-265.,265.,float(index)/(book.pages.size()-1)) if book.pages.size()>1 else 0.

func at_mark(p):
	if absf(p.y-142.)>19. or absf(p.x)>278.:return -1
	for i in book.pages.size():
		if absf(row_x(i)-p.x)<=minf(30.,264.9/maxf(1.,book.pages.size()-1)):return i
	return -1

func render(u):
	if not showable():return
	develop(u)
	var d=u.press
	var pt=center(u)
	var mouse=u.get_local_mouse_position()
	var hover=pressed(u,mouse)
	var aimed=at_mark(mouse-pt)
	var mid=Vector2(u.size.x,0.)
	u.draw_set_transform(mid,0,Vector2(-1.,1.))
	u.draw_texture_rect(d.shadow,Rect2(0,0,u.size.x*1.046,u.size.y),false)
	u.draw_texture_rect(d.shadow,Rect2(0,0,u.size.x*1.338,u.size.y),false,Color(1.,1.,1.,.73))
	u.draw_set_transform(pt)
	var wax=d.WHEAT
	var ink=d.MILK
	var dim=d.PENCIL
	var wave=sin(turn*PI)
	var time=Book.TIMES.get(last_id,Book.CONTENTS[chapter][3])
	var heading=preload("res://scripts/chapters/seasons.gd").title(last_id,Book.CONTENTS[chapter][2])
	d.print_ink(u,heading,Vector2(-263,-172),24,dim,d.hand,0,1,310)
	d.print_ink(u,time,Vector2(268,-172),21,dim,d.narrow,2,1,213)
	u.draw_set_transform(pt+Vector2(23*slip if u.bob else 0.,wave*13.))
	var opacity=1.-wave*.84
	if turn<.5:
		d.print_ink(u,label,Vector2(-267,-86),47,Color(wax if hover=="resume" else ink,opacity),d.hand,0,2,533)
		var info=details
		if missed:info="这一页破了。翻翻旁边那页吧。"
		d.print_ink(u,info,Vector2(-260,-21),26,Color(ink,opacity),d.hand,0,1,534)
		if not quotes.is_empty():
			var words=quotes.back()[1].strip_edges().replace("\n"," ")
			if words.length()>20:words=words.left(19)+"…"
			d.print_ink(u,"「"+words+"」",Vector2(-269,62),24,Color(dim,opacity),d.hand,0,1,537)
	else:
		for i in quotes.size():
			var role=quotes[i][0].replace("\n"," ").get_slice("   ",0).left(6)
			var words=quotes[i][1].strip_edges().replace("\n"," ")
			if words.length()>22:words=words.left(21)+"…"
			d.print_ink(u,role,Vector2(-263,-99+i*52),21,Color(wax,opacity),d.hand,0,1,92)
			d.print_ink(u,words,Vector2(-154,-99+i*52),24,Color(ink,opacity),d.hand,0,1,427)
		if quotes.is_empty():d.print_ink(u,"还没来得及说话。" if not missed else "这一页破了。",Vector2(0,0),27,Color(dim,opacity),d.hand,1,1)
	u.draw_set_transform(pt)
	var dot_y=142.
	if book.pages.size()>1:
		u.reply.pencil(u,Vector2(-265,dot_y),Vector2(265,dot_y+.7),Color(dim,.41),1.04)
	for j in book.pages.size():
		var p=Vector2(row_x(j),dot_y+sin(j*2.21)*1.32)
		if j==book.index:
			d.corner(u,p-Vector2(0.,14.),wax)
			u.draw_circle(p,4.78,wax,true,-1,true)
		elif j==aimed:u.draw_circle(p,4.,wax,true,-1,true)
		else:u.draw_circle(p,2.56,Color(ink,.78),true,-1,true)
	var name="备份" if duplicate_print else ("上次" if book.index==0 else "存于")
	if aimed>=0 and aimed!=book.index:
		d.print_ink(u,Book.PAGES[book.pages[aimed].id],Vector2(-262,191),22,wax,d.hand,0,1,338)
	else:d.print_ink(u,name+"    "+when,Vector2(-262,191),20,dim,d.narrow,0,1)
	d.print_ink(u,"回车   从这里读",Vector2(267,191),21,wax if hover=="resume" else ink,d.hand,2,1)
	var base=Vector2(0,257)
	for dx in [-1,1]:
		var p=base+Vector2(-216+dx*60,-8)
		var col=wax if hover==("next" if dx==1 else "previous") else ink
		d.rule(u,p,p-Vector2(21*dx,0),col,1.56)
		d.rule(u,p,p-Vector2(10*dx,6),col,1.56)
		d.rule(u,p,p-Vector2(9*dx,-6),col,1.56)
	d.print_ink(u,"%02d / %02d"%[book.index+1,book.pages.size()],base+Vector2(-216,0),20,dim,d.narrow,1,1)
	if book.pages.size()>1 and hover in ["previous","next","seek"]:
		d.print_ink(u,"滚轮翻找",base-Vector2(7,0),21,dim,d.hand,1,1,265)
	d.print_ink(u,"F  看书签" if is_back else "F  上几句",base+Vector2(264,0),23,wax if hover=="turn" else ink,d.hand,2,1)
	u.draw_set_transform(Vector2.ZERO)
