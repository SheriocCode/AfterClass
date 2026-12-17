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
	["播音员","高二三班有位同学，给同桌点了这首歌。","他说请一定一定不要念他的名字。","远然，听见了吗？给你放了啊。"],
	["试音员","下面试音。听到自己名字的，请举手。","远然。","后三排的家长，把他的手放下。"],
	["出租车司机","有个姑娘，出了考场，叫我绕县第一中学开一圈。","我说这是你学校？她说是。","我说今天不堵，给你绕两圈。她说，那表开着啊。"],
	["英语老师","听力最后一题。Where does the conversation take place?","你们都填教室，我听着怎么像咱们楼底下？","听。一放学，卖凉粉的就开始拿勺子敲盆儿。"]]
var box=preload("res://scripts/ui/fm_set.gd").new()
var active=false
var frequency=888.
var velocity=0
var repeated=0.
var playing=-1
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
	box.start(g,self)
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
	g.saves.remember_note(g,"frequency")
	g.ui.journal.rustle()

	glow=2.8

func advance(dt):
	box.sync(self,dt)
	age+=dt
	glow=maxf(0.,glow-dt)
	if playing>=0 and quality>=.82:
		elapsed+=dt
		sentence=mini(2,int(elapsed/4.4))

func tick(g,dt):
	if velocity:
		repeated-=dt
		if repeated<=0.:
			repeated+=.041
			shift(g,float(velocity)*1.9)
	if playing>=0 and g.score.listener.stream and g.score.allowed and not g.score.listener.playing:
		g.score.listener.play()

func body(u):
	return Transform2D(.032,u.size*.5+HOUSE+Vector2(0,exp(-age*13.)*44.))

func page(u):
	return Transform2D(-.082,u.size*.5+LEAF+Vector2(-exp(-age*11.)*43.,0.))

func sheet_row(g,point):
	var p=page(g.ui).affine_inverse()*point
	if absf(p.x)>179.:return -1
	var n=roundi((p.y+107)/49.)
	if n<0 or n>5 or absf(p.y+107.-49*n)>24.:return -1
	return n

# The three listening actions live below the line. The controls for sound
# stay on the receiver, at the switches that actually move.
const REQUESTS=["save","scan","advance"]
static func request_box(j):
	return Rect2(Vector2((j-1)*369.-159.,328.),Vector2(318,78))

func region(g,point):
	var p=body(g.ui).affine_inverse()*point
	if NEEDLE.has_point(p):return "scale"
	if DIAL.distance_to(p)<102:return "tune"
	if GAIN.distance_to(p)<58:return "volume"
	if Rect2(-5,-4,115,65).has_point(p):return "music"

	var q=point-g.ui.size*.5
	if Rect2(493,-418,221,76).has_point(q):return "close"
	for j in REQUESTS.size():
		if request_box(j).has_point(q):return REQUESTS[j]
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

func printed(u,s,v,size=24,color=LETTER,font=null,maxw=0):
	u.press.print_ink(u,s,v,size,color,font if font else u.press.narrow,1,0,maxw)

func note_page(u):
	var d=u.press
	u.draw_set_transform_matrix(page(u))
	var edge=PackedVector2Array([Vector2(-199,-263),Vector2(169,-263),Vector2(207,-225),Vector2(207,224)])
	for i in range(59):
		edge.append(Vector2(207-i*7.,226+1.78*sin(i*.42)+2.48*cos(i*3.42)))
	for shadow in [Vector2(9,12),Vector2(5,8),Vector2(2,3)]:
		u.draw_set_transform_matrix(page(u)*Transform2D(0.,shadow))
		u.draw_colored_polygon(edge,Color(.02,.035,.051,.156))
	u.draw_set_transform_matrix(page(u))
	var paper=PackedColorArray()
	for v in edge:paper.append(Color("aaab93").lerp(Color("cac2a7"),clampf(.64+.0018*v.x-.0014*v.y,.03,1.)))
	u.draw_polygon(edge,paper)
	u.draw_colored_polygon(PackedVector2Array([Vector2(169,-263),Vector2(165,-219),Vector2(207,-225)]),Color("897d63"))
	u.draw_colored_polygon(PackedVector2Array([Vector2(169,-263),Vector2(171,-226),Vector2(207,-225)]),Color("b3ad90"))
	d.rule(u,Vector2(-166,-258),Vector2(-166,218),Color("b97868"),1.45)
	for i in 6:
		u.draw_circle(Vector2(-184,-202+i*74),6.7,Color("1e2929"),true,-1.,true)
	printed(u,"听 力 试 音",Vector2(6,-206),31,TEAL,d.header)
	printed(u,"高二（三）      远  然",Vector2(7,-164),21,TEAL,d.hand)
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
		shades.append(Color(.67,.644,.491,.062))
	u.draw_polygon(edge,shades,uv,u.grain)
	u.draw_set_transform_matrix(page(u)*Transform2D(-.302,Vector2(-102,-253)))
	d.box(u,Vector2(-63,-18),Vector2(126,36),Color("948e7397"))
	d.rule(u,Vector2(-54,6),Vector2(56,6),Color("ffe8a254"),1.2)

func face(u):
	var d=u.press
	u.draw_set_transform_matrix(body(u))
	var strong=Color("d3d1b5")
	printed(u,"高 二 三 班    借",Vector2(-217,-174),23,Color("212b29"),d.hand)
	printed(u,"校  园  调  频",Vector2(201,-173),19,strong,d.header)
	for j in 9:
		printed(u,str(76+4*j),Vector2(-320+j*80,-70),20,Color("c4c1a8"),d.narrow)
	var name=Score.STATION[playing] if playing>=0 and quality>.82 else "……"
	printed(u,"F M",Vector2(-279,-103),20,Color("c7af7f"),d.header)
	printed(u,"%.1f   MHz"%(frequency*.1),Vector2(-159,-102),21,Color("dfbe89"),d.mono)
	printed(u,name,Vector2(225,-102),21,Color("d6d7af"),d.hand)
	printed(u,"M   配乐",Vector2(52,13),20,strong,d.header)
	printed(u,"开" if background else "关",Vector2(27 if background else 76,42),17,MILK,d.hand)
	printed(u,"W S    音量 "+str(gain),GAIN+Vector2(0,74),20,strong,d.hand)
	printed(u,"A D    调频",DIAL+Vector2(0,112),20,strong,d.hand)
	if hover in ["music","volume","tune","scale"]:
		var at={"music":Vector2(51,16),"volume":GAIN+Vector2(0,78),"tune":DIAL+Vector2(0,117),"scale":Vector2(-201,-95)}[hover]
		if hover=="scale":d.rule(u,at-Vector2(95,0),at+Vector2(96,-2),AMBER,1.26)
		else:u.reply.pencil(u,at-Vector2(28,1),at+Vector2(30,0),Color("863c2b"),1.58)

func draw(u):
	var d=u.press
	var mid=u.size*.5
	u.draw_set_transform_matrix(body(u))
	box.draw(u)
	note_page(u)
	face(u)
	u.draw_set_transform(mid)
	printed(u,"Esc     收起来",Vector2(582,-371),25,AMBER if hover=="close" else d.CHALK,d.hand)
	var name=lines()
	var line="……嘶……" if quality<.82 else name[sentence+1]
	var title="没调准" if quality<.82 else name[0]
	if glow>0.:
		title="远然"
		line="算了，还是等那天再说。" if mark<0 else "散场那天，放这首《"+Score.TITLES[mark]+"》。"
	printed(u,title,Vector2(0,248),24,d.OCHRE,d.hand)
	printed(u,line,Vector2(0,294),39 if u.large else 31,d.CHALK,d.hand,1320)
	var labels=["E     "+("擦掉记号" if playing>=0 and playing==mark else "留作散场曲"),"空格     搜下一台","回车     听下一句"]
	for j in REQUESTS.size():
		var focused=hover==REQUESTS[j]
		var c=AMBER if focused else d.CHALK
		if j==0 and quality<.82:c=Color(c,.47)
		var at=request_box(j).get_center()+Vector2(0,8)
		printed(u,labels[j],at,25,c,d.hand)
		if focused:u.reply.pencil(u,at+Vector2(-67,12),at+Vector2(75,10),Color(c,.68),1.47)
	u.draw_set_transform(Vector2.ZERO)
