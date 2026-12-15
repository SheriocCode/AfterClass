extends RefCounted
# Row-major order in the darkroom contact print. Current save slots are
# presented in order of last visit, independently of the frame numbers.
const Book=preload("res://scripts/chapters/timetable.gd")
const Ink=preload("res://scripts/ui/paper_ink.gd")
const CUTS=[
	"bus","newmate","blink","duty","soda",
	"proof","breakfast","rank","slip","ride",
	"palace","racks","snack","girl","podium",
	"window","player","roll","return","father",
	"monday","exhibit","dorm","bags","swipe",
	"walkout","camera","goodbye","lastdesk","stand",
	"village","apricot","hill"]
const FRAME=Vector2i(448,252)
const COLS=5
const SHEET="res://assets/props/Proofs06.webp"

static func box(idx):
	return Rect2i(Vector2i(idx%COLS,floori(float(idx)/COLS))*FRAME,FRAME)

const DARK=Color("1e3538")
const CARD=Rect2(-262,-178,524,355)
const PRINT=Rect2(-248,-164,496,279)
const BLUE=Color("25466b")
const RUST=Color("9f3b2b")
const MILK=Color("f7ebd2")
static var atlas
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
	return Vector2(u.size.x*.728,u.size.y*.428)

func anchor(u):
	var sway=slip if u.bob else 0.
	return center(u)+Vector2(27.,-13.)*sway

func tilt(u):
	return -.044+.013*(book.index%4)+(.04*slip if u.bob else 0.)

func pressed(u,at):
	var p=(at-anchor(u)).rotated(-tilt(u))
	if CARD.has_point(p):
		if p.x>202 and p.y>119:return "turn"
		return "resume"
	var q=at-center(u)
	if absf(q.x)<308. and q.y>=196 and q.y<=294:
		if q.x>147:return "turn"
		if q.x< -117:return "previous" if q.x< -216 else "next"
		return "resume"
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
	quotes.clear()
	# Don't store the saved drawing/photo buffers in the title scene.
	var log=data.get("history",[])
	for j in range(log.size()-1,-1,-1):
		if not u.replay.safe_quote(log[j]):continue
		if log[j][1].strip_edges()=="":continue
		quotes.push_front(log[j])
		if quotes.size()>=4:break

static func picture():
	if atlas==null:
		var pic=Image.new()
		if pic.load_webp_from_buffer(FileAccess.get_file_as_bytes(SHEET))!=OK:return null
		atlas=ImageTexture.create_from_image(pic)
	return atlas

func render(u):
	if not showable():return
	develop(u)
	var d=u.press
	var pt=center(u)
	u.draw_set_transform(Vector2.ZERO,0)
	# An opened envelope, with the pickup number hand-circled.
	var teal=Color("1d484a")
	u.draw_set_transform(pt+Vector2(17,-21),.091)
	Ink.paper(u,Rect2(-276,-200,552,382),Color("c8a16a"))
	Ink.line(u,-267,-191,534,Color("885a3c"),2.)
	u.draw_set_transform(pt+Vector2(-13,-7),.024)
	Ink.paper(u,Rect2(-274,-222,548,412),teal)
	d.print_ink(u,"向 阳 照 相 馆",Vector2(-253,-190),24,MILK,d.sign)
	d.print_ink(u,"彩扩   过塑   证件快照",Vector2(-77,-191),17,Color("bdd6c5"),d.hand)
	d.print_ink(u,"取片号 %02d"% (book.index+1),Vector2(232,-194),19,Color("ecc484"),d.hand,2)
	Ink.line(u,-255,-182,508,Color("ceb67f"))
	u.draw_set_transform(pt+Vector2(2,18),.079)
	Ink.paper(u,CARD,Color("c9c1a8"))
	u.draw_rect(PRINT,Color("60696a"))
	u.draw_set_transform(pt+Vector2(-5,20),-.101)
	Ink.paper(u,CARD,Color("eee3c4"))
	u.draw_rect(PRINT,Color("755e42"))
	u.draw_set_transform(pt,0)
	var spin=smoothstep(0.,1.,turn)*PI
	var wave=sin(spin)
	u.draw_set_transform(anchor(u)+Vector2(8.,-18.)*wave,tilt(u)+wave*.059,Vector2(maxf(absf(cos(spin)),.014),1.+wave*.041))
	Ink.paper(u,CARD,MILK)
	if turn<.5:front(u)
	else:reverse(u)
	dogear(u)
	u.draw_set_transform(Vector2.ZERO,0)
	var base=pt+Vector2(0,263)
	var glow=Color("fef3d9")
	var mouse=u.get_local_mouse_position()
	var hover=pressed(u,mouse)
	for dx in [-1,1]:
		var p=base+Vector2(-216+dx*57,-8)
		var col=d.OCHRE if hover==("next" if dx==1 else "previous") else glow
		d.rule(u,p,p-Vector2(22*dx,0),col,2.)
		d.rule(u,p,p-Vector2(10*dx,8),col,2.)
		d.rule(u,p,p-Vector2(9*dx,-8),col,2.)
	d.print_ink(u,"%02d/%02d"%[book.index+1,book.pages.size()],base+Vector2(-216,0),21,glow,d.mono,1,3)
	d.print_ink(u,"点照片接着读" if hover=="resume" else "滚轮翻找   PgUp/Dn 换章",base+Vector2(9,0),23,d.OCHRE if hover=="resume" else glow,d.hand,1,4,264)
	d.print_ink(u,"F  看正面" if is_back else "F  翻背面",base+Vector2(218,2),24,d.OCHRE if hover=="turn" else glow,d.hand,1,3)

func dogear(u):
	var a=Vector2(262,124)
	var b=Vector2(207,177)
	var c=Vector2(210,127)
	u.draw_colored_polygon(PackedVector2Array([a,b,Vector2(262,177)]),Color("908165"))
	u.draw_colored_polygon(PackedVector2Array([a,b,c-Vector2(3,4)]),Color(.21,.18,.08,.24))
	u.draw_colored_polygon(PackedVector2Array([a,b,c]),Color("ead3a5" if pressed(u,u.get_local_mouse_position())=="turn" else "f8e6bf"))
	u.draw_polyline(PackedVector2Array([b,c,a]),Color("fffbeb"),1.6,true)
	u.draw_line(a,b,Color("bba27e"),1.,true)

func front(u):
	var d=u.press
	var idx=CUTS.find(last_id)
	u.draw_rect(PRINT.grow(1.1),Color("85795d"))
	if idx>=0 and picture():
		u.draw_texture_rect_region(atlas,PRINT,Rect2(box(idx)).grow(-.5))
	u.draw_texture_rect(u.grain,PRINT,false,Color(.429,.331,.2,.056))
	d.print_ink(u,label,Vector2(-233,157),32,DARK,d.hand,0,0,221)
	d.print_ink(u,"原件缺失" if missed else ("找回副本" if duplicate_print else ("上次" if book.index==0 else "留于")),Vector2(7,154),19,RUST,d.hand,1,0,67)
	d.print_ink(u,when,Vector2(195,153),17,BLUE,d.mono,2,0,150)
	# A wax pencil number in the border rather than UI floating over the picture.
	if book.index==0:Ink.oval(u,Vector2(6,148),58,34,Color(RUST,.76),1.37,.021)

func reverse(u):
	var d=u.press
	var part=Book.CONTENTS[chapter]
	d.print_ink(u,part[1]+"   "+part[2],Vector2(-229,-118),31,RUST,d.sign)
	d.print_ink(u,when,Vector2(221,-119),19,BLUE,d.mono,2)
	Ink.line(u,-232,-100,461,Color("b15239"),1.6)
	Ink.line(u,-232,-96,461,Color(RUST,.627))
	# Four lines, always the last words this save actually contains.
	for i in 4:
		var y=-52+i*47
		Ink.line(u,-230,y+9,454,Color("b0b6a1"))
		if i>=quotes.size():continue
		var actor=quotes[i][0].replace("\n"," ").left(6)
		var words=quotes[i][1].replace("\n"," ").strip_edges()
		var pen=d.hand
		if pen.get_string_size(words,0,-1,18).x>352:
			while words.length()>1 and pen.get_string_size(words,0,-1,18).x>329:
				words=words.left(-1)
			words+="…"
		d.print_ink(u,actor,Vector2(-229,y),19,RUST,d.hand,0,0,86)
		d.print_ink(u,words,Vector2(-130,y),23,BLUE,d.hand,0,0,354)
	if quotes.is_empty():
		d.print_ink(u,"这一张没洗出来，换一张吧。" if missed else "这时候，我们还没说过话。",Vector2(-4,-5),24,BLUE,d.hand,1)
	d.print_ink(u,"加 洗",Vector2(-183,149),22,Color(RUST,.78),d.sign,1)
	Ink.oval(u,Vector2(-183,141),94,43,Color(RUST,.74),1.67,-.121)
	Ink.oval(u,Vector2(-183,141),86,35,Color(RUST,.53),.93,-.121)
	d.print_ink(u,label,Vector2(3,149),24,DARK,d.hand,1,0,220)
	d.print_ink(u,"%02d A"%(CUTS.find(last_id)+1),Vector2(189,149),19,Color("826e47"),d.mono,2)
