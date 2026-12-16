extends RefCounted
# Excerpts keep their original position even when listening by speaker.
const Paper=preload("res://scripts/ui/paper_ink.gd")
const Left=Vector2(-735,-390)
const Leaf=Vector2(-208,-369)
const WINDOW=8
const GROUPS=["全部","小满","家里","校内广播"]
const PEN=Color("254866")
const RUST=Color("a7432b")
const GOLD=Color("f4d3a1")
const MINT=Color("bfcfc1")
const IVORY=Color("fff3d7")
const SLIT=Rect2(36,19,478,58)
const FOLD=Rect2(555,-371,183,89)
const KEPT=Rect2(-201,328,930,89)
var mark_at=-1
var dragging=false
var target=0
var group=0
var first=0
var focus=-1
var prompt=""
var menu=[]
var picked=[]
var sequence=[]
var hint=""
var selected_time=0.
var scrolls=0.
var touch=0.
var play=false
var until=0.
var last_mouse=Vector2(-1,-1)
var deck=preload("res://scripts/ui/oxide.gd").new()
var play_sound
var buttons=[]
var show_time=0.

static func safe_quote(v):
	return v is Array and v.size()==2 and v[0] is String and v[1] is String and v[0].length()<=80 and v[1].length()<=200

func prepare(g):
	if not deck.view:
		deck.make(g)
		buttons=deck.buttons.duplicate()
		buttons.append(FOLD.get_center())
	deck.update_face(g.ui,0)

func label(g):
	if g.ui.west:return "西楼 · 雨天"
	for row in g.ui.journal.PLACE:
		if g.phase in row[0].split(" "):return preload("res://scripts/chapters/atlas_data.gd").when(row[1],g.read).split(" ")[0]+"   "+row[2].replace("   ","  ")
	return "县第一中学"

func open(g):
	prepare(g)
	g.ui.log_open=true
	selected_time=0.
	prompt=label(g)
	touch=0.
	show_time=0.
	dragging=false
	group=0
	focus=-1
	menu.clear()
	for i in GROUPS.size():menu.append([])
	play=false
	last_mouse=g.ui.get_local_mouse_position()
	if not play_sound:
		play_sound=AudioStreamPlayer.new()
		play_sound.process_mode=Node.PROCESS_MODE_ALWAYS
		g.ui.add_child(play_sound)
	for i in g.ui.history.size():
		var speaker=g.ui.history[i][0]
		menu[0].append(i)
		if "小满" in speaker:menu[1].append(i)
		if "父亲" in speaker or "母亲" in speaker or "妈妈" in speaker or "爸爸" in speaker or "奶奶" in speaker or "爷爷" in speaker or "姑姑" in speaker:menu[2].append(i)
		if "广播" in speaker or "门禁" in speaker or "报站" in speaker or "录音" in speaker:menu[3].append(i)
	sequence=menu[0]
	target=sequence.size()-1
	first=maxi(0,sequence.size()-WINDOW)
	picked=g.read.underline.duplicate() if safe_quote(g.read.get("underline")) else []
	hint=""
	place_mark(g)
	spin(g,0,.58)
	g.pause_game(true)

func shut(g):
	g.ui.log_open=false
	if deck.view:deck.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if play_sound:play_sound.stop()
	play=false
	g.pause_game(false)

func noise(g,id,db,pitch):
	if g.snd.silent or AudioServer.get_driver_name()=="Dummy":return
	play_sound.stream=g.snd.bank[id]
	play_sound.volume_db=db
	play_sound.pitch_scale=pitch
	play_sound.play()

func spin(g,which,strength=1.):
	touch=.32
	scrolls=strength*(-1 if which==0 else 1)
	if which!=1 or not play:noise(g,"paper" if which==3 else "tick",-18 if which!=3 else -23,.787+.059*which)
	redraw_deck()

func redraw_deck(turn=.0):
	deck.move_to(float(maxi(target,0))/maxi(1,sequence.size()-1),turn)

func step(dt):
	show_time=maxf(0.,show_time-dt)
	selected_time=maxf(0.,selected_time-dt)
	if touch>0. or play:
		var amount=scrolls*11.28*clampf(touch/.272,0.,1.) if touch>0. else .638
		touch=maxf(0.,touch-dt)
		redraw_deck(amount*dt)

func motor(g,dt):
	deck.update_face(g.ui,group)
	if not play:return
	until-=dt
	if until>0.:return
	if target>=sequence.size()-1:
		play=false
		spin(g,3)
		return
	move(g,1,false)
	until=clampf(1.24+g.ui.history[sequence[target]][1].length()*.091,1.9,5.33)

func move(g,amount,manual=true):
	if manual:play=false
	if sequence.is_empty():return
	var previous=first
	target=clampi(target+int(amount),0,sequence.size()-1)
	if target>=first+WINDOW:first=target-WINDOW+1
	if target<first:first=target
	if abs(amount)>=WINDOW:
		first=clampi(previous+int(amount),0,maxi(0,sequence.size()-WINDOW))
	if manual:spin(g,0 if amount<0 else 2,1.45 if absf(amount)>1 else .623)
	focus=-1

func select_tape(g,step_count,to=-1):
	group=to if to>=0 else posmod(group+step_count,menu.size())
	sequence=menu[group]
	target=sequence.size()-1
	first=maxi(0,sequence.size()-WINDOW)
	focus=-1
	play=false
	place_mark(g)
	spin(g,3)
	deck.update_face(g.ui,group)
	noise(g,"slide",-22,.723)
	hint=""
	show_time=0.

func keep(g):
	if target<0 or sequence.is_empty():return
	var pair=g.ui.history[sequence[target]]
	play=false
	if pair==picked:
		picked=[]
		g.read.erase("underline")
		hint="把那道线擦掉了。"
	else:
		picked=pair.duplicate()
		g.read.underline=picked.duplicate()
		hint="抄好了。车票夹在错题本里，毕业后带走。"
		selected_time=.611
	noise(g,"pencil",-9,1.37)
	place_mark(g)
	show_time=2.82
	redraw_deck()
	# Only carry a note over to the active bookmark, never advance a scene.
	g.saves.remember_walk(g)

func activate(g,n):
	match n:
		0:move(g,-WINDOW)
		1:
			if sequence.is_empty():return
			if not play and target==sequence.size()-1:target=first
			play=not play
			until=2.52
			spin(g,1 if play else 3)
		2:move(g,WINDOW)
		3:
			if play:
				play=false
				spin(g,3)
			else:shut(g)

func line_at(i):
	return Rect2(0,94+i*76,930,75)

func group_at(i):
	return Rect2(Left+Vector2(10+119*i,654),Vector2(115,57))

func hit_key(i,point):
	if i==3:return FOLD.has_point(point)
	if i==1:return Rect2(buttons[1]-Vector2(36,76),Vector2(72,149)).has_point(point)
	return point.distance_to(buttons[i])<47.

func place_mark(g):
	mark_at=sequence.find(g.ui.history.rfind(picked)) if not picked.is_empty() else -1

func input(g,ev,k,click):
	if k==KEY_Z:jump_back(g)
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:dragging=false
	var wheel=ev.button_index if ev is InputEventMouseButton and ev.pressed else 0
	if k in [KEY_TAB,KEY_ESCAPE] or wheel==MOUSE_BUTTON_RIGHT:
		shut(g)
		return
	if k==KEY_UP or wheel==MOUSE_BUTTON_WHEEL_UP:move(g,-1)
	if k==KEY_DOWN or wheel==MOUSE_BUTTON_WHEEL_DOWN:move(g,1)
	if k in [KEY_LEFT,KEY_PAGEUP]:activate(g,0)
	if k in [KEY_RIGHT,KEY_PAGEDOWN]:activate(g,2)
	if k==KEY_HOME:move(g,-sequence.size())
	if k==KEY_END:move(g,sequence.size())
	if k==KEY_F:select_tape(g,1)
	if k in [KEY_A,KEY_D]:select_tape(g,-1 if k==KEY_A else 1)
	if k==KEY_SPACE:activate(g,1)
	if k in [KEY_E,KEY_ENTER]:keep(g)
	if not ev is InputEventMouse:return
	if not click and ev.position.distance_to(last_mouse)<.3:return
	last_mouse=ev.position
	var p=last_mouse-g.ui.size*.5
	if click:dragging=SLIT.has_point(p-Leaf)
	if dragging:
		scrub(g,p-Leaf)
		return
	if click:
		if not picked.is_empty() and KEPT.has_point(p):
			jump_back(g)
			return
		for i in GROUPS.size():
			if group_at(i).has_point(p):
				select_tape(g,0,i)
				return
		if FOLD.has_point(p):
			shut(g)
			return
		for i in buttons.size():
			if hit_key(i,p):
				activate(g,i)
				return
	focus=-1
	for i in mini(WINDOW,sequence.size()-first):
		if line_at(i).has_point(p-Leaf):
			focus=first+i
			if click:
				target=focus
				keep(g)
			return

func jump_back(g):
	if picked.is_empty():return
	var j=g.ui.history.rfind(picked)
	if j<0:
		hint="这句是从别处抄来的。"
		show_time=2.4
		return
	if group!=0:select_tape(g,0,0)
	land(g,j)
	show_time=.0

func scrub(g,where):
	if sequence.is_empty():return
	var t=clampf((where.x-SLIT.position.x)/SLIT.size.x,0.,1.)
	var idx=roundi(t*(sequence.size()-1))
	if target!=idx:land(g,idx)

func land(g,idx):
	var forward=idx>=target
	target=idx
	first=clampi(idx-3,0,maxi(0,sequence.size()-WINDOW))
	play=false
	focus=-1
	if touch<.125:spin(g,2 if forward else 0,.964)
	else:redraw_deck()

func text(u,s,x,y,pt,hue,f=null,a=0,width=0):
	return u.press.print_ink(u,s,Vector2(x,y),pt,hue,f,a,1,width)

func row(u,i,loc):
	var p=u.press
	var pair=u.history[sequence[i]]
	var speaker=pair[0].split("   /")[0]
	var y=loc.y+48.
	var here=i==target
	var mark=i==focus or here
	var words=pair[1]
	var speaker_face=Color("e5c59a") if "小满" in speaker else MINT
	var out_loud="广播" in speaker or "门禁" in speaker or "报站" in speaker
	if out_loud:speaker_face=Color("efb59a")
	var front=Color("f8ead2") if mark else Color("d7d9d0")
	var face=p.body if out_loud else p.hand
	if here:p.corner(u,Vector2(14,y-11),GOLD)
	if picked==pair:
		Paper.oval(u,Vector2(83,y-10),113,41,Color("e99272"),1.58,-.052)
	text(u,speaker,84,y,24 if mark or u.large else 22,Color(speaker_face,1. if mark else .86),p.hand,1,105)
	var space=750.
	var x=169.
	var px=(34 if u.large else 29) if mark else (31 if u.large else 27)
	var lines=p.wrap_line(words,face,px,space)
	var word_y=y-17 if lines.size()>1 else y
	for l in lines:
		var width=text(u,l,x,word_y,px,front,face,0,space)
		if picked==pair:
			var fade=1.-smoothstep(0.,.611,selected_time)
			if width*fade>2.:
				u.reply.pencil(u,Vector2(x,word_y+6.),Vector2(x+width*fade,word_y+5.),Color("e99f81"),1.36)
		word_y+=35

func counter(u):
	var p=u.press
	# The only line across the page is a thread of unspooled tape.
	var pulling=dragging or SLIT.has_point(u.get_local_mouse_position()-u.size*.5-Leaf)
	var t=float(maxi(0,target))/maxi(1,sequence.size()-1)
	var at=-9999. if mark_at<0 else SLIT.position.x+SLIT.size.x*mark_at/(maxi(1,sequence.size()-1)*1.)
	var pts=PackedVector2Array()
	var h=SLIT.get_center().y
	for j in 91:
		var x=SLIT.position.x+j/90.*SLIT.size.x
		var y=h+.64*sin(j*.59)+2.06*sin(j*.078)+1.32*cos(j*.173)
		pts.append(Vector2(x,y))
	u.draw_polyline(pts,Color(MINT,.73 if pulling else .346),1.04,true)
	if target>=0:
		var center=pts[roundi(t*90.)]
		if mark_at>=0:
			p.rule(u,Vector2(at-5,h-6),Vector2(at+1,h+7),Color("dc977b"),1.78)
			p.rule(u,Vector2(at,h-6),Vector2(at+4,h+5),Color("dc977b"),1.1)
		u.draw_circle(center,4. if pulling else 2.64,GOLD,true,-1.,true)
	var n=sequence[target]+1 if target>=0 else 0
	var rest=("第 "+str(n)+" 句" if not pulling else str(n)+"   /   "+str(u.history.size()))
	text(u,rest,549,54,22,Color("c0c9bc"),p.hand,0,156)

func left_half(u,mid):
	var p=u.press
	var mouse=u.get_local_mouse_position()-mid
	u.draw_set_transform(mid+Left)
	text(u,"倒 带",25,68,43,IVORY,p.hand)
	text(u,prompt,26,111,22,MINT,p.hand,0,432)
	u.draw_set_transform(mid)
	if deck.view:
		var action="空格    停下" if play else ""
		for i in 3:
			if hit_key(i,mouse):action=["往前倒一页","停一停" if play else "接着读","往后转一页"][i]
		if action!="":text(u,action,-481,188,23,IVORY,p.hand,1)
	for j in GROUPS.size():
		var r=group_at(j)
		var on=group==j
		var hover=r.has_point(mouse)
		var a=r.get_center()
		var w=text(u,GROUPS[j],a.x,a.y+8,25 if on else 24,GOLD if on or hover else IVORY,p.hand,1)
		if on:u.reply.pencil(u,a+Vector2(-w*.5,18),a+Vector2(w*.5,15),GOLD,1.29)
	text(u,"F  换面     ↑ ↓  逐句     ← →  翻页     空格  连读",Left.x+24,374,21,Color("d3d7c9"),p.narrow,0,508)

func page(u,mid):
	var p=u.press
	var mouse=u.get_local_mouse_position()-mid
	u.draw_set_transform(mid+Leaf)
	counter(u)
	text(u,"Tab    合上",912,53,23,GOLD if FOLD.has_point(mouse) else MINT,p.hand,2)
	if sequence.is_empty():
		text(u,"这一面还是空的。" if group==0 else "还没听见。",169,309,36,IVORY,p.hand)
		text(u,"F   换一卷带子",169,388,22,MINT,p.narrow)
	for i in mini(WINDOW,sequence.size()-first):row(u,first+i,line_at(i).position)
	if show_time>0.:text(u,hint,171,747,25,GOLD,p.hand)
	elif picked.is_empty():
		if not sequence.is_empty():text(u,"E   或点一句话，抄在车票背面。只能留一句。",171,747,23,IVORY,p.hand)
	else:
		var over=KEPT.has_point(mouse)
		text(u,"Z   找回这句",26,746,21,GOLD if over else MINT,p.narrow)
		var words="「"+picked[1]+"」"
		var lines=p.wrap_line(words,p.hand,24,729.)
		for j in lines.size():
			text(u,lines[j],168,747-14*(lines.size()-1)+j*31,24,Color("f4c5a5"),p.hand,0,729)
	u.draw_set_transform(Vector2.ZERO)

func draw(u):
	var mid=u.size*.5
	var entire=Rect2(Vector2.ZERO,u.size)
	u.draw_texture_rect(u.press.shadow,entire,false,Color.WHITE)
	u.draw_rect(entire,Color("0e181ebb"))
	u.draw_set_transform(mid)
	deck.draw(u)
	u.draw_set_transform(Vector2.ZERO)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.598,u.size.x,u.size.y*.402),false,Color(1.,1.,1.,.879))
	left_half(u,mid)
	page(u,mid)

# Two sizes of the same bus ticket. The selected sentence is kept verbatim.
static func ticket(u,pair,w=502.):
	if not safe_quote(pair):return
	var p=u.press
	var h=218.
	var x=-w*.5
	var base=Rect2(x,-h/2.,w,h)
	u.draw_rect(base.grow(-2.),Color(.04,.07,.035,.34))
	var pts=PackedVector2Array()
	for edge in range(2):
		for j in 43:
			var slip=Vector2((x+(j%2)*4.)*(1. if edge==0 else -1.),-h*.5+(j if edge else 42-j)*h/42.)
			pts.append(slip)
	u.draw_colored_polygon(pts,Color("efe3c1"))
	u.draw_texture_rect(u.grain,base.grow(-4.),false,Color(.71,.56,.411,.173))
	u.draw_rect(base.grow(-11.),Color("a65633"),false,1.63)
	u.draw_rect(Rect2(x+12,-98,w-23,42),Color("a3472e"))
	u.draw_line(Vector2(x+19,57),Vector2(-x-19,57),Color("b39371"),1.4)
	p.print_ink(u,"七   路     /     学 生 票",Vector2(x+26,-68),21,IVORY,p.header)
	p.print_ink(u,"票号  003037",Vector2(-x-31,-69),19,IVORY,p.narrow,2)
	var words=pair[1]
	var limit=maxi(13,floori((w-54.)/21.7))
	var cut=words.length()
	if cut>limit:
		cut=ceili(words.length()*.5)
		for dist in range(0,ceili(words.length()*.257)):
			var found=false
			for at in [cut-dist,cut+dist]:
				if "，？！。、；".contains(words[at-1]):
					cut=at
					found=true
					break
			if found:break
	if cut<words.length() and "，？！。…、；」".contains(words[cut]):cut+=1
	p.print_ink(u,words.left(cut),Vector2(0,10 if cut==words.length() else -10),25,PEN,p.hand,1,0,w-46.)
	if cut<words.length():p.print_ink(u,words.substr(cut),Vector2(0,31),24,PEN,p.hand,1,0,w-46.)
	p.print_ink(u,"县中  ·  老书店",Vector2(x+23,84),18,RUST,p.body)
	p.print_ink(u,pair[0].split("   /")[0],Vector2(-x-47,86),21,PEN,p.hand,2,0,w*.4)
	Paper.tape(u,Vector2(x+37,-102),102,-.369)
