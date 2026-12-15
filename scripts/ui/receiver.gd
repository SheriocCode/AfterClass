extends RefCounted
# The receiver lives with the pass. The dial, the pointer, the static and
# the subtitle signal all use one tuning value, in tenths of a MHz.
const Print=preload("res://scripts/ui/paper_ink.gd")
const Score=preload("res://scripts/audio/score.gd")
const MILK=Color("f1e6ca")
const AMBER=Color("f39b56")
const RED=Color("af4133")
const LETTER=Color("16353a")
const TEAL=Color("1a5754")
const PEN=Color("27466c")
const HOUSE=Vector2(172,-30)
const LEAF=Vector2(-427,-24)
const DIAL=Vector2(257,76)
const NEEDLE=Rect2(-343,-143,686,115)
const GAIN=Vector2(51,110)

const LOW=760
const HIGH=1080
const AIR=[
	["司机师傅","县中下一站呢？","后排有个小孩儿天天背，今天怎么不背了？","我以为他放假了。刚一靠站，人都跟我一般高了。"],
	["值周生","操场西边，捡到半张照片。","正面没照着人，背面写的「我」。","……另半张也捡到了。俩人各写了一个「我」。"],
	["播音员","高二三班有位同学，给同桌点了这首歌。","他说请一定一定不要念他的名字。","周远，听见了吗？给你放了啊。"],
	["试音员","下面试音。听到自己名字的，请举手。","周远。","后三排的家长，把他的手放下。"],
	["出租车司机","有个姑娘，出了考场，叫我绕县第一中学开一圈。","我说这是你学校？她说是。","我说今天不堵，给你绕两圈。她说，那表开着啊。"],
	["英语老师","听力最后一题。Where does the conversation take place?","你们都填教室，我听着怎么像咱们楼底下？","听。一放学，卖凉粉的就开始拿勺子敲盆儿。"]]
var active=false
var frequency=888.
var velocity=0
var repeated=0.
var playing=-1
var intensity=0.
var quality=0.
var drag=""
var pointer=Vector2.ZERO
var mark=-1
var gain=9
var background=true
var hover=""
var age=0.
var elapsed=0.
var sentence=0

var ring=false
var glow=0.
var temporary=false
var desk_note=""
var ref=[]
var peak=0.

var direct=false
func open(g,from_title=false):
	direct=from_title
	active=true
	age=0.
	elapsed=0.
	sentence=0
	velocity=0
	drag=""
	hover=""
	gain=g.score.volume
	background=g.score.score_on
	ring=g.phase in ["window","four","five","home","player","answer","satchel","roll","receipt","rewind","walkout"]
	var preset=g.read.get("frequency",-1)
	mark=preset if preset is int and preset>=0 and preset<6 else -1
	if mark>=0:frequency=Score.CHANNELS[mark]
	elif ring:frequency=937.
	else:frequency=888.
	temporary=g.ui.side_trip
	playing=-1
	desk_note=""
	if g.read.get("meal_place",-1)==1:desk_note="李佳在上头写了「查余额」。"
	if g.read.has("returned_signal"):desk_note="有人在机背上敲了两下。"
	ref=[]
	if g.ui.replay.safe_quote(g.read.get("underline")):
		ref=g.read.underline.duplicate()
		if ref[1].length()>44:ref[1]=ref[1].left(43)+"……"
	find_channel(g)
	g.ui.journal.rustle()

func close(g):
	active=false
	velocity=0
	drag=""
	g.score.silence_receiver()
	if direct:
		direct=false
		g.pause_game(false)
	g.ui.journal.rustle()

func find_channel(g):
	var nearest=-1
	var gap=15.
	for i in Score.CHANNELS.size():
		var d=absf(Score.CHANNELS[i]-frequency)
		if d<gap:
			nearest=i
			gap=d
	if nearest!=playing or gap>=5.:
		elapsed=0.
		sentence=0
	playing=nearest
	quality=1.-smoothstep(1.,15.,gap)
	g.score.dial(g,playing,quality,1.-gap/15.)

func tidy():
	if playing>=0 and quality>.739:frequency=float(Score.CHANNELS[playing])

func shift(g,amount):
	frequency=clampf(frequency+amount,LOW,HIGH)
	find_channel(g)

func seek(g,forward=1):
	var next=0 if forward>0 else Score.CHANNELS.size()-1
	for n in Score.CHANNELS.size():
		var i=n if forward>0 else Score.CHANNELS.size()-1-n
		if (Score.CHANNELS[i]-frequency)*forward>2.:
			next=i
			break
	frequency=float(Score.CHANNELS[next])
	find_channel(g)

func set_volume(g,n):
	var new_gain=clampi(n,0,10)
	if new_gain!=gain:
		gain=new_gain
		g.score.volume=gain
		g.score.store_settings(g)
		g.ui.journal.rustle()

func lines():
	if playing<0:return ["调频","……","……","……"]
	if playing==3 and ref.size()==2:
		return ["试音员","请核对上一次考试中画线的原句。",ref[0]+"说，「"+ref[1]+"」","请各位家长照原样再念一遍。"]
	if playing==4 and ring:
		return ["出租车司机","谁叫的车？这已经是第三圈了。","我问她到底哪个门，她说东门。","我说你数数，咱刚才路过几个东门？"]
	return AIR[playing]

func keep(g):
	if playing<0 or quality<.83:return
	var clear=mark==playing
	if clear:
		g.read.erase("frequency")
		mark=-1
	else:
		mark=playing
		g.read.frequency=mark
	g.saves.remember_walk(g)
	g.ui.journal.rustle()

	glow=2.8

func advance(dt):
	age+=dt
	glow=maxf(0.,glow-dt)
	if playing>=0 and quality>=.82:
		elapsed+=dt
		sentence=mini(2,int(elapsed/4.4))
	peak=lerpf(peak,quality*(.77+.124*cos(age*21.)+.105*sin(age*29.)),1.-exp(-dt*11.))

func tick(g,dt):
	if velocity:
		repeated-=dt
		if repeated<=0.:
			repeated+=.041
			shift(g,float(velocity)*1.9)
	if playing>=0 and g.score.listener.stream and g.score.allowed and not g.score.listener.playing:
		g.score.listener.play()

func body(u):
	return Transform2D(.047,u.size*.5+HOUSE+Vector2(0,exp(-age*13.)*44.))

func page(u):
	return Transform2D(-.105,u.size*.5+LEAF+Vector2(-exp(-age*11.)*43.,0.))

func sheet_row(g,point):
	var p=page(g.ui).affine_inverse()*point
	if absf(p.x)>179.:return -1
	var n=roundi((p.y+107)/49.)
	if n<0 or n>5 or absf(p.y+107.-49*n)>24.:return -1
	return n

func region(g,point):
	var p=body(g.ui).affine_inverse()*point
	if NEEDLE.has_point(p):return "scale"
	if DIAL.distance_to(p)<102:return "tune"
	if GAIN.distance_to(p)<58:return "volume"
	if Rect2(-5,-4,115,65).has_point(p):return "music"

	var q=point-g.ui.size*.5
	if Rect2(493,-418,221,76).has_point(q):return "close"
	if Rect2(-663,275,312,98).has_point(q):return "save"
	if Rect2(-370,275,307,98).has_point(q):return "music"
	if Rect2(-64,275,344,98).has_point(q):return "scan"
	if Rect2(282,275,402,98).has_point(q):return "advance"
	if sheet_row(g,point)>=0:return "memo"
	return ""

func pointer_input(g,ev):
	var point=ev.position
	var p=body(g.ui).affine_inverse()*point
	hover=region(g,point)
	if ev is InputEventMouseButton:
		if not ev.pressed:
			if drag=="tune" or drag=="scale":
				tidy()
				find_channel(g)
			drag=""
			return
		if ev.button_index==MOUSE_BUTTON_RIGHT:close(g)
		if ev.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			var dir=1 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else -1
			if hover=="volume":set_volume(g,gain+dir)
			else:shift(g,dir*2.)
			return
		if ev.button_index!=MOUSE_BUTTON_LEFT:return
		drag=hover
		match hover:
			"save":keep(g)
			"advance":talk()
			"music":toggle(g)
			"scan":seek(g)
			"close":close(g)
			"memo":
				frequency=Score.CHANNELS[sheet_row(g,point)]
				find_channel(g)
			"tune":pointer=p
	if drag=="tune":
		var delta=angle_difference((pointer-DIAL).angle(),(p-DIAL).angle())
		shift(g,delta*18.4)
		pointer=p
	if drag=="volume" and p.distance_to(GAIN)>6.:
		var a=(p-GAIN).angle()
		if a>PI*.5:a-=TAU
		set_volume(g,roundi(10.*clampf(inverse_lerp(-3.93,.788,a),0.,1.)))
	if drag=="scale":
		frequency=lerpf(LOW,HIGH,clampf(inverse_lerp(-320.,320.,p.x),0.,1.))
		find_channel(g)

func talk():
	elapsed=4.4*posmod(sentence+1,3)
	sentence=posmod(sentence+1,3)

func toggle(g):
	background=not background
	g.score.score_on=background
	g.score.store_settings(g)
	g.ui.journal.rustle()

func respond(g,ev,key):
	if ev is InputEventMouse:pointer_input(g,ev)
	if ev is InputEventKey and not ev.pressed and ev.keycode in [KEY_A,KEY_LEFT,KEY_RIGHT,KEY_D]:
		velocity=0
		find_channel(g)
	if key in [KEY_F8,KEY_ESCAPE,KEY_BACKSPACE]:close(g)
	elif key in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		velocity=1 if key in [KEY_D,KEY_RIGHT] else -1
		repeated=.34
		shift(g,velocity*2.)
	elif key in [KEY_W,KEY_UP,KEY_EQUAL,KEY_S,KEY_DOWN,KEY_MINUS]:
		set_volume(g,gain+(1 if key in [KEY_W,KEY_UP,KEY_EQUAL] else -1))
	elif key in [KEY_SPACE,KEY_TAB]:seek(g)
	elif key==KEY_M:toggle(g)
	elif key==KEY_E:keep(g)
	elif key==KEY_ENTER:talk()
	return -1

func roundbox(u,r,c,radius=12.):
	var faceplate=StyleBoxFlat.new()
	faceplate.bg_color=c
	faceplate.set_corner_radius_all(roundi(radius))
	faceplate.corner_detail=7
	u.draw_style_box(faceplate,r)

func printed(u,s,v,size=24,color=LETTER,font=null,maxw=0):
	u.press.print_ink(u,s,v,size,color,font if font else u.press.narrow,1,0,maxw)

func contact(u,p):
	u.draw_circle(p+Vector2(0,1.4),5.6,Color("faf7d192"),true,-1.,true)
	u.draw_circle(p,5.2,Color("394344"),true,-1.,true)
	u.draw_line(p-Vector2(3.,1.),p+Vector2(3.,1.),Color("101d22"),1.48,true)

func note_page(u):
	var d=u.press
	u.draw_set_transform_matrix(page(u))
	var edge=PackedVector2Array([Vector2(-199,-263),Vector2(169,-263),Vector2(207,-225),Vector2(207,224)])
	for i in range(59):
		edge.append(Vector2(207-i*7.,226+1.78*sin(i*.42)+2.48*cos(i*3.42)))
	u.draw_colored_polygon(edge,Color("eadcb5"))
	u.draw_colored_polygon(PackedVector2Array([Vector2(169,-263),Vector2(165,-219),Vector2(207,-225)]),Color("b5a887"))
	u.draw_colored_polygon(PackedVector2Array([Vector2(169,-263),Vector2(171,-226),Vector2(207,-225)]),Color("fbebca"))
	d.rule(u,Vector2(-166,-258),Vector2(-166,218),Color("b97868"),1.45)
	for i in 6:
		u.draw_circle(Vector2(-184,-202+i*74),6.7,Color("1e2929"),true,-1.,true)
	printed(u,"英语听力试音单",Vector2(6,-206),31,TEAL,d.header)
	printed(u,"高 二 （ 三 ）     ·     周  远",Vector2(7,-164),21,TEAL,d.hand)
	d.rule(u,Vector2(-166,-145),Vector2(207,-145),Color("498278"),2.)
	for i in 6:
		var y=-96+49*i
		d.rule(u,Vector2(-166,y+12),Vector2(207,y+12),Color("63918ea8"),1.)
		var words="%.1f"%(Score.CHANNELS[i]*.1)
		var ink=RED if i==playing and quality>.8 else PEN
		printed(u,words,Vector2(-97,y),24,ink,d.mono)
		printed(u,Score.TITLES[i],Vector2(72,y-1),25,ink,d.hand,212)
		if i==playing and quality>.8:Print.oval(u,Vector2(-97,y-9),91,37,RED,1.64,-.135)
		if mark==i:Print.checkmark(u,Vector2(174,y-4),.75,RED)
	var c=RED if mark>=0 else PEN
	var text=desk_note if desk_note!="" else "试完音，别把电池装反了。"
	if mark>=0:text="选读留在这页。" if temporary else "这一首，放到散场的时候。"
	printed(u,text,Vector2(12,201),21,c,d.hand,340)
	var shades=PackedColorArray()
	var uv=PackedVector2Array()
	for pt in edge:
		uv.append((pt+Vector2(203,266))/Vector2(415,501))
		shades.append(Color(.67,.489,.31,.146))
	u.draw_polygon(edge,shades,uv,u.grain)
	u.draw_set_transform_matrix(page(u)*Transform2D(-.302,Vector2(-102,-253)))
	d.box(u,Vector2(-63,-18),Vector2(126,36),Color("dac480ad"))
	d.rule(u,Vector2(-54,6),Vector2(56,6),Color("ffe8a254"),1.2)

func knob(u,p,r,theta,selected=false):
	u.draw_circle(p+Vector2(5,12),r*1.07,Color("061e2d50"),true,-1.,true)
	u.draw_circle(p,r*1.073,Color("112932"),true,-1.,true)
	u.draw_circle(p-Vector2(0,1),r*.995,Color("87968c"),true,-1.,true)
	for j in range(52):
		var v=Vector2.from_angle(j*TAU/52.+theta)
		var shade=Color("35494a") if v.y>0. else Color("c3c7b0")
		u.draw_line(p+v*r*.89,p+v*r*.995,shade,1.77,true)
	u.draw_circle(p,r*.90,Color("314c50"),true,-1.,true)
	u.draw_circle(p-Vector2(1.,2.),r*.872,Color("cad1be"),true,-1.,true)
	u.draw_circle(p-Vector2(1.1,1.5),r*.81,Color("b2bbaa"),true,-1.,true)
	for i in 4:
		u.draw_arc(p,r*(.801-i*.094),-3.18,.07,56,Color("ffffe68c"),.98,true)
		u.draw_arc(p,r*(.801-i*.094),.06,3.08,56,Color("5d786a96"),1.,true)
	var v=Vector2.from_angle(theta)
	u.draw_line(p+v*r*.406,p+v*r*.856,Color("822e22"),5.8,true)
	u.draw_line(p+v*r*.412,p+v*r*.806,Color("fa7735"),3.13,true)
	if selected:u.draw_arc(p,r*1.11,0.,TAU,72,AMBER,2.4,true)

func face(u):
	var d=u.press
	u.draw_set_transform_matrix(body(u))
	# A cable dropping from a single jack, and two bent aerial sleeves.
	var cord=PackedVector2Array()
	for j in range(47):
		var t=j/46.
		cord.append(Vector2(-297-148*sin(t*PI*.86)+48*sin(t*PI*2.82),-221-463*t))
	u.draw_polyline(cord,Color("0a1518"),10.,true)
	u.draw_polyline(cord,Color("536760"),2.,true)
	roundbox(u,Rect2(-313,-269,30,65),Color("102228"),6.)
	for i in 5:d.rule(u,Vector2(-312,-264+i*6),Vector2(-286,-264+i*6),Color("50605b"),2.)
	roundbox(u,Rect2(-321,-233,45,27),Color("b8ba9f"),4.)
	d.rule(u,Vector2(184,-193),Vector2(287,-571),Color("6c897f"),11.)
	d.rule(u,Vector2(184,-195),Vector2(287,-573),Color("d6d2bb"),4.)
	d.rule(u,Vector2(227,-350),Vector2(222,-332),Color("394e51"),11.)
	roundbox(u,Rect2(-378,-193,794,455),Color("030e1355"),51.)
	roundbox(u,Rect2(-396,-211,792,449),Color("0c2228"),49.)
	roundbox(u,Rect2(-397,-218,792,444),Color("1d4145"),49.)
	roundbox(u,Rect2(-399,-226,791,445),Color("c9d1bb"),49.)
	roundbox(u,Rect2(-397,-223,787,439),Color("92ada0"),48.)
	roundbox(u,Rect2(-393,-222,781,435),Color("bfc9b3"),46.)
	roundbox(u,Rect2(-379,-208,754,405),Color("48665c"),34.)
	roundbox(u,Rect2(-377,-206,750,400),Color("658e83"),32.)
	roundbox(u,Rect2(-375,-203,746,392),Color("296061"),30.)
	for x in [-371,364]:
		for y in [-193,180]:contact(u,Vector2(x,y))
	printed(u,"校  园    /    英语听力专用机",Vector2(-196,-164),20,MILK,d.header)
	printed(u,"BC - 22",Vector2(237,-164),18,MILK,d.mono)
	u.draw_circle(Vector2(322,-172),7.,Color("102b30"),true,-1.,true)
	u.draw_circle(Vector2(322,-172),5.,Color("ffb556") if quality>.85 else Color("73322d"),true,-1.,true)
	if quality>.85:u.draw_circle(Vector2(322,-172),13.,Color("ff7e3a35"),true,-1.,true)
	roundbox(u,Rect2(-350,-149,700,127),Color("809b87"))
	roundbox(u,Rect2(-350,-151,700,126),Color("112c31"))
	roundbox(u,Rect2(-343,-145,686,113),Color("071f26"))
	roundbox(u,Rect2(-341,-140,682,106),Color("153238"))
	for j in range(81):
		var x=-320+j*8
		var y=-43 if j%5 else -63
		d.rule(u,Vector2(x,-39),Vector2(x,y),Color("e5d5a8"),1.36 if j%5 else 2.37)
		if j%10==0:printed(u,str(76+int(j*.4)),Vector2(x,-72),20,MILK,d.mono)
	for f in Score.CHANNELS:
		var x=(f-LOW)*2-320
		u.draw_circle(Vector2(x,-56),2.48,AMBER,true,-1.,true)
	var arrow=(frequency-LOW)*2-320.
	d.rule(u,Vector2(arrow,-68),Vector2(arrow,-37),Color("fe7338"),3.64)
	u.draw_colored_polygon(PackedVector2Array([Vector2(arrow-6,-37),Vector2(arrow,-54),Vector2(arrow+6,-37)]),Color("fe7a37"))
	var name=Score.STATION[playing] if playing>=0 and quality>.82 else "搜台中"
	printed(u,"FM   %5.1f  MHz"%(frequency*.1),Vector2(-198,-101),23,AMBER,d.mono)
	printed(u,name,Vector2(71,-101),21,Color("cae1bc"),d.narrow)
	for i in 10:
		var c=Color("578076") if (i+.2)/10.>peak else (AMBER if i>6 else Color("d2e7b6"))
		d.box(u,Vector2(196+i*12,-105.-i*.91),Vector2(6,8+i*.91),c)
	u.draw_colored_polygon(PackedVector2Array([Vector2(-340,-139),Vector2(141,-139),Vector2(-184,-35),Vector2(-339,-35)]),Color("e6fff50b"))
	roundbox(u,Rect2(-349,-2,317,175),Color("154549"),16.)
	for j in range(11):
		var y=13.+j*14.
		roundbox(u,Rect2(-331,y+1,280,8),Color("53837c"),4.)
		roundbox(u,Rect2(-332,y,281,7),Color("09292f"),4.)
		d.rule(u,Vector2(-326,y+1),Vector2(-67,y+1),Color("051b21"),2.)
	var accent=AMBER if hover=="music" else MILK
	printed(u,"配 乐",Vector2(51,14),19,accent,d.header)
	roundbox(u,Rect2(4,25,93,26),Color("0d2e34"),9.)
	roundbox(u,Rect2(6+(51 if background else 0),26,37,23),accent,5.)
	printed(u,"开" if background else "关",Vector2(27 if background else 74,44),16,MILK,d.header)
	for i in 11:
		var v=Vector2.from_angle(-3.93+i*.47124)
		d.rule(u,GAIN+v*48,GAIN+v*54,MILK if i<=gain else Color("0d3c41"),2.1)
	knob(u,GAIN,39.,-3.93+gain*.47124,hover=="volume")
	printed(u,"音量    "+str(gain*10)+"%",GAIN+Vector2(0,67),20,MILK,d.sign)
	for i in range(36):
		var v=Vector2.from_angle(TAU*i/36.)
		d.rule(u,DIAL+v*87.,DIAL+v*(96. if i%3==0 else 91.),MILK,1.63)
	knob(u,DIAL,73.,(frequency-LOW)*.055,hover=="tune" or hover=="scale")
	printed(u,"调   频",DIAL+Vector2(0,106),20,MILK,d.header)
	u.draw_texture_rect(u.grain,Rect2(-358,-207,724,396),false,Color(.79,.812,.68,.106))

func draw(u):
	var d=u.press
	var mid=u.size*.5
	note_page(u)
	face(u)
	u.draw_set_transform(mid)
	printed(u,"Esc     收起来",Vector2(582,-371),25,AMBER if hover=="close" else d.CHALK,d.hand)
	var name=lines()
	var line="……嘶……" if quality<.82 else name[sentence+1]
	var title="调频耳机没插好？" if quality<.82 else name[0]
	if glow>0.:
		title="周远"
		line="算了，还是等那天再说。" if mark<0 else "散场那天，放这首《"+Score.TITLES[mark]+"》。"
	printed(u,title,Vector2(0,248),24,d.OCHRE,d.sign)
	printed(u,line,Vector2(0,289),30,d.CHALK,d.hand,1320)
	var places=[-505,-211,96,478]
	var labels=["E    "+("擦掉记号" if playing>=0 and playing==mark else "留作散场曲"),"M    配乐  "+("开" if background else "关"),"空格    搜下一台","回车    听下一句"]
	for j in places.size():
		var c=AMBER if hover==["save","music","scan","advance"][j] else d.CHALK
		if j==0 and quality<.82:c=Color(c,.47)
		printed(u,labels[j],Vector2(places[j],352),24,c,d.hand)
	printed(u,"A  D    调频         W  S    音量         或者点试音单、拖动指针和旋钮",Vector2(0,407),21,d.MINT,d.narrow)
	u.draw_set_transform(Vector2.ZERO)
