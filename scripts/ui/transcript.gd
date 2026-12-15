extends RefCounted
# The counter is the original sequence number. Filtering the tape doesn't
# renumber the lines, so the choice sticks when an earlier passage is replayed.
const Paper=preload("res://scripts/ui/paper_ink.gd")
const Left=Vector2(-735,-390)
const Leaf=Vector2(-208,-369)
const IMAGE=Rect2(-756,-279,564,470)
const WINDOW=8
const GROUPS=["全部","小满","家里","校内广播"]
const GRAPHITE=Color("202f35")
const PEN=Color("254866")
const RUST=Color("a7432b")
const GREEN=Color("1e554d")
const GOLD=Color("ffd18b")
const MINT=Color("b9d9c8")
const IVORY=Color("fff3d7")
const PAPER=Color("f6eacd")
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
	env.ambient_light_energy=.823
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
	sun.light_energy=.938
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=.554
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias=.028
	sun.shadow_normal_bias=.41
	rig.add_child(sun)
	g.room.lamp(.089,.011,.108,.263,"8db3b5",.229,rig)
	var mesh=deck.build(g,rig,false)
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
		if "父亲" in speaker or "母亲" in speaker or "妈妈" in speaker or "爸爸" in speaker:menu[2].append(i)
		if "广播" in speaker or "门禁" in speaker or "报站" in speaker or "录音" in speaker:menu[3].append(i)
	sequence=menu[0]
	target=sequence.size()-1
	first=maxi(0,sequence.size()-WINDOW)
	picked=g.read.underline.duplicate() if safe_quote(g.read.get("underline")) else []
	hint=""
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
		hint="这句话夹在错题本里，毕业后带走。"
		selected_time=.611
	noise(g,"pencil",-9,1.37)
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
	return Rect2(42,116+i*66,860,65)

func group_at(i):
	return Rect2(Left+Vector2(10+119*i,654),Vector2(115,57))

func input(g,ev,k,click):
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
	if click:
		for i in GROUPS.size():
			if group_at(i).has_point(p):
				select_tape(g,0,i)
				return
		if Rect2(503,274,218,93).has_point(p):
			shut(g)
			return
		for i in buttons.size():
			if Rect2(buttons[i]-Vector2(43,34),Vector2(86,72)).has_point(p):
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

func text(u,s,x,y,pt,hue,f=null,a=0,width=0):
	u.press.print_ink(u,s,Vector2(x,y),pt,hue,f,a,0,width)

func row(u,i,loc):
	var p=u.press
	var pair=u.history[sequence[i]]
	var speaker=pair[0].split("   /")[0]
	var y=loc.y+42
	var mark=target==i or focus==i
	var words=pair[1]
	var color=RUST if "广播" in speaker or "门禁" in speaker else (GREEN if "周远" in speaker else PEN)
	var len_name=p.hand.get_string_size(speaker,0,-1,23).x
	var start_x=91+clampf(len_name,57.,123.)
	if mark:
		var start=Vector2(loc.x+4,y-13)
		u.draw_colored_polygon(PackedVector2Array([start+Vector2(0,-7),start+Vector2(12,.4),start+Vector2(-1,8)]),RUST)
	if i==target:
		u.draw_line(Vector2(84,y-11),Vector2(84+clampf(len_name,60.,120.),y-10),Color(.88,.562,.182,.357),27.,true)
	if picked==pair:
		Paper.oval(u,Vector2(87+clampf(len_name,56.,122.)*.5,y-10),clampf(len_name,57.,123.)+17,37,RUST,1.97)
	text(u,speaker,84,y,23,color,p.hand,0,121)
	start_x+=21
	# Keep long sentences in the same row but let them occupy both rules.
	var space=888-start_x
	var font=p.hand if color!=RUST else p.header
	var n=25
	var width=font.get_string_size(words,0,-1,n).x
	var double=width>space*1.12
	var word_y=y-15 if double else y
	if double:
		var cut=clampi(floori(space/24.),1,words.length()-1)
		if "，？！。…、；」".contains(words[cut]):cut+=1
		text(u,words.left(cut),start_x,word_y,23,GRAPHITE,font,0,space)
		text(u,words.substr(cut),start_x,word_y+30,23,GRAPHITE,font,0,space)
	else:text(u,words,start_x,word_y,n,GRAPHITE,font,0,space)
	if picked==pair:
		var fade=1.-smoothstep(0.,.611,selected_time)
		var end_x=start_x+minf(width,space)*fade
		if end_x>start_x+2.:
			var pts=PackedVector2Array()
			for a in range(23):
				pts.append(Vector2(lerpf(start_x,end_x,a/22.),word_y+6.4+sin(a*.75)*.56+.8*sin(a*.23)))
			u.draw_polyline(pts,Color(RUST,.842),1.96,true)

func counter(u,x,y):
	var p=u.press
	var value=0 if target<0 else sequence[target]+1
	var name=str(value).pad_zeros(3)
	for j in name.length():
		var a=Vector2(x+27*j,y)
		p.box(u,a-Vector2(11,24),Vector2(25,33),Color("202824"))
		text(u,name[j],a.x,a.y+1,27,GOLD,p.mono,1)
		u.draw_line(a+Vector2(-11,-9),a+Vector2(14,-9),Color(.05,.06,.04,.58),1.14)
	text(u," /  "+str(u.history.size()).pad_zeros(3),x+78,y+1,19,MINT,p.mono)

func left_half(u,mid):
	var p=u.press
	u.draw_set_transform(mid+Left)
	text(u,"对话回看",17,59,53,IVORY,p.sign)
	u.draw_line(Vector2(223,43),Vector2(284,43),Color(MINT,.784),1.4)
	counter(u,316,51)
	text(u,"周 远   收 录     ·     "+prompt,18,110,21,MINT,p.hand,0,477)
	u.draw_set_transform(mid)
	if spool:
		var img=spool.get_texture()
		for n in range(6):
			var shadow=IMAGE.grow(n*3.6)
			shadow.position+=Vector2(-1+n,8.+n*4.7)
			u.draw_texture_rect(img,shadow,false,Color(0,0,0,.105))
		u.draw_texture_rect(img,IMAGE,false)
		for i in buttons.size():
			var over=Rect2(buttons[i]-Vector2(43,34),Vector2(86,72)).has_point(u.get_local_mouse_position()-mid)
			if over:
				Paper.oval(u,buttons[i]+Vector2(0,-8),88,54,Color("fccc87"),2.31,.04)
		var keynames=["上页","停读" if play else "连读","下页","停止" if play else "收起"]
		for i in buttons.size():
			var v=buttons[i]
			text(u,keynames[i],v.x,194,21,IVORY if not play or i!=1 else GOLD,p.hand,1)
	else:text(u,"倒带      连读      快进",Left.x+15,-62,31,IVORY,p.hand)
	text(u,"F    换一卷带子",Left.x+13,247,20,MINT,p.narrow)
	for j in GROUPS.size():
		var r=group_at(j)
		var on=group==j
		var hover=r.has_point(u.get_local_mouse_position()-mid)
		u.draw_set_transform(mid+r.get_center(),[-.053,.024,-.043,.042][j])
		var base=Rect2(-55,-22,110,42)
		if on or hover:
			Paper.paper(u,base,Color("e8cc8d") if on else Color("dddbbe"),false)
			u.draw_rect(Rect2(-53,-21,4,40),RUST)
		else:u.draw_rect(base,Color(.0,.08,.08,.44))
		text(u,GROUPS[j],0,7,21,GRAPHITE if on or hover else IVORY,p.hand,1)
	u.draw_set_transform(mid)
	text(u,"↑ ↓ 逐句      ← → 翻页      空格 连读",Left.x+16,371,22,IVORY,p.narrow)

func page(u,mid):
	var p=u.press
	u.draw_set_transform(mid+Leaf+Vector2(7,-9),.011)
	Paper.paper(u,Rect2(0,0,942,747),Color("41635e"))
	u.draw_set_transform(mid+Leaf+Vector2(-7,4),-.0125)
	Paper.paper(u,Rect2(0,0,944,746),Color("ddcfae"))
	u.draw_set_transform(mid+Leaf)
	Paper.paper(u,Rect2(0,0,942,736),PAPER)
	for i in 13:
		var z=42+i*54.37
		u.draw_circle(Vector2(14,z),7.7,Color("c9b995"))
		u.draw_circle(Vector2(14,z-1),6.14,Color("153738"))
		u.draw_line(Vector2(-12,z+2),Vector2(16,z),Color("556a63"),3.52,true)
		u.draw_line(Vector2(-11,z),Vector2(16,z-1),Color("c3c4a6"),1.36,true)
	for i in 2:
		u.draw_line(Vector2(39+i*3,13),Vector2(39+i*3,713),Color(RUST,.414),1.1)
	for i in 9:Paper.line(u,42,116+i*66,865,Color("8da6a0"),1.04)
	text(u,"随 堂 摘 抄",76,77,42,GREEN,p.header)
	u.draw_line(Vector2(293,65),Vector2(374,65),Color("809987"),1.6)
	text(u,"高 三 （ 三 ） 班" if "2002" in prompt else "县 第 一 中 学",395,75,23,GREEN,p.hand)
	text(u,"第 "+str(first+1 if sequence.size() else 0).pad_zeros(2)+" — "+str(mini(first+WINDOW,sequence.size())).pad_zeros(2)+" 句",862,77,22,RUST,p.hand,2)
	Paper.tape(u,Vector2(858,1),135,.135)
	if sequence.is_empty():
		text(u,"这一面还没录上什么。" if group==0 else "还没听见。",269,306,35,PEN,p.hand)
		text(u,"F   换一面听听",392,405,21,GREEN,p.hand)
	for i in mini(WINDOW,sequence.size()-first):row(u,first+i,line_at(i).position)
	if not sequence.is_empty():
		var ratio=(target+.5)/sequence.size()
		var tip=Vector2(925,120+518*ratio)
		u.draw_rect(Rect2(tip.x-7,tip.y-17,34,34),RUST)
		u.draw_line(tip+Vector2(7,-12),tip+Vector2(7,12),Color("e5b79c"),1.)
	var written="E 或点一句话，抄在车票背面。只能留一句。"
	if not picked.is_empty():written="已抄下  「"+picked[1]+"」"
	if show_time>0.:written=hint
	text(u,written,76,698,24,RUST,p.hand,0,628)
	text(u,"Tab  合上",852,698,23,GREEN,p.sign,2)
	if Rect2(711,643,207,89).has_point(u.get_local_mouse_position()-mid-Leaf):Paper.oval(u,Vector2(803,689),139,49,RUST)
	u.draw_set_transform(Vector2.ZERO)

func draw(u):
	var mid=u.size*.5
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color(.019,.067,.071,.782))
	u.draw_texture_rect(u.press.shadow,Rect2(Vector2.ZERO,u.size),false,Color(1.,1.,1.,.917))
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
	p.print_ink(u,"NO. 190037",Vector2(-x-31,-69),19,IVORY,p.mono,2)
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
