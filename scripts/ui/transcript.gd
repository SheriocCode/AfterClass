extends RefCounted
# The counter is the original sequence number. Filtering the tape doesn't
# renumber the lines, so the choice sticks when an earlier passage is replayed.
const Paper=preload("res://scripts/ui/paper_ink.gd")
const Left=Vector2(-735,-390)
const Leaf=Vector2(-208,-369)
const IMAGE=Rect2(-742,-254,514,428.33)
const WINDOW=8
const GROUPS=["全部","小满","家里","校内广播"]
const PEN=Color("254866")
const RUST=Color("a7432b")
const GOLD=Color("ffd18b")
const MINT=Color("b9d9c8")
const IVORY=Color("fff3d7")
const SLIT=Rect2(27,15,510,58)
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
var pulse=-1
var touch=0.
var play=false
var until=0.
var last_mouse=Vector2(-1,-1)
var deck=preload("res://scripts/play/deck.gd").new()
var spool
var cam
var play_sound
var buttons=[]
var show_time=0.

static func safe_quote(v):
	return v is Array and v.size()==2 and v[0] is String and v[1] is String and v[0].length()<=80 and v[1].length()<=200

func prepare(g):
	if spool or DisplayServer.get_name()=="headless":return
	spool=SubViewport.new()
	spool.size=Vector2i(864,720)
	spool.transparent_bg=true
	spool.gui_disable_input=true
	spool.own_world_3d=true
	spool.render_target_update_mode=SubViewport.UPDATE_DISABLED
	spool.process_mode=Node.PROCESS_MODE_ALWAYS
	spool.msaa_3d=Viewport.MSAA_2X
	g.ui.add_child(spool)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(0,0,0,0)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c9dfdb")
	env.ambient_light_energy=.57
	cam=Camera3D.new()
	cam.environment=env
	cam.near=.012
	cam.far=2.5
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=.159
	spool.add_child(cam)
	cam.position=Vector3(.037,.393,.145)
	cam.look_at(Vector3(0.,0.,0.))
	cam.rotate_object_local(Vector3.FORWARD,.048)
	cam.current=true
	var rig=Node3D.new()
	spool.add_child(rig)
	var sun=DirectionalLight3D.new()
	sun.light_color=Color("ffe6bb")
	sun.rotation=Vector3(-1.06,-.37,.041)
	sun.light_energy=.652
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=.554
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias=.028
	sun.shadow_normal_bias=.41
	rig.add_child(sun)
	g.room.lamp(.089,.011,.108,.263,"8db3b5",.229,rig)
	var mesh=deck.build(g,rig,false)
	deck.power.light_energy=.289
	mesh.rotation.y=-.074
	for button in deck.keys:
		var at=cam.unproject_position(button.global_position)
		buttons.append(IMAGE.position+at*IMAGE.size/Vector2(spool.size))
	spool.render_target_update_mode=SubViewport.UPDATE_ONCE

func label(g):
	if g.ui.west:return "西楼 · 雨天"
	for row in g.ui.journal.PLACE:
		if g.phase in row[0].split(" "):return row[1].split(" ")[0]+"   "+row[2].replace("   ","  ")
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
	if spool:spool.render_target_update_mode=SubViewport.UPDATE_DISABLED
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
	pulse=which
	touch=.221
	scrolls=1.635*strength*(-1 if which==0 else 1)
	if which!=1 or not play:noise(g,"tick" if which!=3 else "tin",-16 if which!=3 else -23,.882+.116*which)
	redraw_deck()

func redraw_deck():
	if not spool:return
	for j in 4:deck.keys[j].position.y=.01727 if (pulse==j and touch>.05) or (play and j==1) else .02148
	deck.seek(float(maxi(target,0))/maxi(1,sequence.size()-1))
	deck.label.text=["课 间 记 事","赵 小 满","家 里","校 内 广 播"][group]
	deck.side.text=["A","B","C","D"][group]
	spool.render_target_update_mode=SubViewport.UPDATE_ONCE

func step(dt):
	show_time=maxf(0.,show_time-dt)
	selected_time=maxf(0.,selected_time-dt)
	if not spool:return
	if touch>0 or play:
		deck.turn(dt*(scrolls*7.536 if touch>0. else 1.72))
		touch=maxf(0.,touch-dt)
		redraw_deck()

func motor(g,dt):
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
	noise(g,"slide",-18,.879)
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
	return Rect2(buttons[i]-Vector2(37,34),Vector2(74,69)).has_point(point) or Rect2(buttons[i].x-37,154,74,58).has_point(point)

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
	var speaker_face=GOLD if "小满" in speaker else MINT
	var out_loud="广播" in speaker or "门禁" in speaker or "报站" in speaker
	if out_loud:speaker_face=Color("efb59a")
	var front=Color("fff2d2") if mark else Color("dedfd4")
	var face=p.body if out_loud else p.hand
	if here:p.corner(u,Vector2(17,y-11),GOLD)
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
	var now=0 if target<0 else sequence[target]+1
	var total=str(u.history.size()).pad_zeros(3)
	var width=text(u,str(now).pad_zeros(3),573,52,28,IVORY,p.narrow)
	text(u,"  /  "+total,580+width,51,22,MINT,p.narrow)
	var moving=dragging or SLIT.has_point(u.get_local_mouse_position()-u.size*.5-Leaf)
	var bar=SLIT.get_center()
	var t=float(maxi(0,target))/maxi(1,sequence.size()-1)
	var k=SLIT.position.x+SLIT.size.x*t
	for j in 71:
		var x=SLIT.position.x+SLIT.size.x*j/70.
		var size=9.5 if j%10==0 else (5.83 if j%5==0 else 3.2)
		var c=Color(GOLD,.84 if moving else .49) if x<=k else Color(MINT,.41)
		p.rule(u,Vector2(x,bar.y+size),Vector2(x,bar.y-size),c,1.33)
	if target>=0:
		p.rule(u,Vector2(k,bar.y+14),Vector2(k,bar.y-14),GOLD,2.18)
		if mark_at>=0:
			var n=SLIT.position.x+SLIT.size.x*mark_at/maxi(1,sequence.size()-1)
			var a=Vector2(n,bar.y-13.)
			u.draw_colored_polygon(PackedVector2Array([a,a+Vector2(-6,-9),a+Vector2(6,-9)]),Color("f0a08b"))

func left_half(u,mid):
	var p=u.press
	u.draw_set_transform(mid+Left)
	text(u,"倒 带",23,64,52,IVORY,p.hand)
	text(u,prompt,24,111,22,MINT,p.hand,0,455)
	u.draw_set_transform(mid)
	if spool:
		var img=spool.get_texture()
		for n in range(3):
			var shadow=IMAGE.grow(n*2.9)
			shadow.position+=Vector2(-1+n,14.+n*5.1)
			u.draw_texture_rect(img,shadow,false,Color(0,0,0,.123))
		u.draw_texture_rect(img,IMAGE,false,Color("d1d5cf"))
		var keynames=["上页","停读" if play else "连读","下页","停止" if play else "收起"]
		for i in buttons.size():
			var v=buttons[i]
			var over=hit_key(i,u.get_local_mouse_position()-mid)
			var tint=GOLD if over or (play and i==1) else IVORY
			if over:Paper.oval(u,v+Vector2(0,-8),88,54,Color("fccc87"),1.78,.04)
			text(u,keynames[i],v.x,194,21,tint,p.hand,1)
	text(u,"F    换一卷带子",Left.x+25,250,21,MINT,p.narrow)
	for j in GROUPS.size():
		var r=group_at(j)
		var on=group==j
		var hover=r.has_point(u.get_local_mouse_position()-mid)
		var a=r.get_center()
		var w=text(u,GROUPS[j],a.x,a.y+10,26 if on else 24,GOLD if on or hover else IVORY,p.hand,1)
		if on:u.reply.pencil(u,a+Vector2(-w*.5,19),a+Vector2(w*.5,16),GOLD,1.32)
	text(u,"↑ ↓ 逐句     ← → 翻页     空格 连读",Left.x+24,375,21,MINT,p.narrow)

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
	u.draw_rect(entire,Color("0b151ece"))
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.5,u.size.x,u.size.y*.5),false,Color(1.,1.,1.,.54))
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
