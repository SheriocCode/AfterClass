extends RefCounted
# The plate is beside the red telephone. Nobody grades an imitation.
# Four taps are enough to call back. A reply can also be one or no taps.
const Foley=preload("res://scripts/audio/chopsticks.gd")
const CALL=[0,373,346,1016]
const SEAT=Vector3(.658,.859,-1.705)
const CENTER=Vector3(.946,.805,-1.818)
const WARM=Color("f5d596")
const PAPER=Color("f1ead5")
const GREY=Color("c9d2c9")
var hits=[]
var replay=[]
var mode=""
var elapsed=.0
var start=.0
var until=.0
var next=0
var ring=.0
var echo=.0
var at=.0
var turn=.0
var tin=Vector2.ZERO
var ear=Vector2.ZERO
var via=false

static func valid(r):
	var taps=r.get("lane_beats",[])
	if not taps is Array or taps.size()>4:return false
	for i in taps.size():
		if not taps[i] is int:return false
		if i==0 and taps[i]!=0:return false
		if i>0 and (taps[i]<76 or taps[i]>1800):return false
	if r.has("lane_beats") and r.get("lane_reply","")!="wait":return false
	return r.get("lane_duet",false) is bool

func begin(g):
	Foley.fill(g.snd)
	var h=g.eve
	h.hold(g,Vector3(.769,-.231,-1.524),Vector3(.791,.807,-1.848),38.6)
	for p in [h.pieces.SugarTin,h.pieces.SugarStick,h.pieces.SugarCord]:p.show()
	h.pieces.EveReceiver.position=SEAT
	h.pieces.EveReceiver.rotation.x=PI
	h.pieces.EveReceiver.show()
	h.pieces.LongCord.hide()
	h.pieces.ShortCord.hide()
	g.ui.game=self
	g.ui.dot=false
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.action=""
	elapsed=.0
	ring=.0
	echo=.0
	at=-.167
	turn=at
	ear=g.eye.unproject_position(h.HERE+SEAT+Vector3(.121,.014,.0))
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	reset()
	step(g,0.)

func cancel_press():pass

func reset():
	hits.clear()
	next=0
	via=false
	mode="listen"
	until=elapsed+.383

func strike(g):
	if not hits.is_empty() and elapsed-start<.076:return
	mode="tap"
	hits.append(0 if hits.is_empty() else clampi(roundi((elapsed-start)*1000.),76,1800))
	start=elapsed
	ring=.213
	at=turn
	g.snd.fx(Foley.TIN,-11.,1.+.044*cos(turn*3.62))
	if hits.size()==4:send_reply()

func send_reply():
	mode="reply"
	replay=hits.duplicate() if hits else CALL.duplicate()
	next=0
	until=elapsed+.543

func input(g,ev,k,click):
	if mode=="reply":
		if k==KEY_X:finish(g)
		return
	if k==KEY_R:
		reset()
		return
	if k==KEY_X or ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT:
		send_reply()
		return
	if k==KEY_F:
		via=true
		next=hits.size()
		mode="together"
		until=elapsed+.157
		return
	if mode=="together":return
	if ev is InputEventMouse:
		var dir=g.eye.project_ray_normal(ev.position)
		if dir.y<-.01:
			var orig=g.eye.global_position-g.eve.HERE
			var local=orig+dir*((.854-orig.y)/dir.y)-CENTER
			turn=atan2(local.x,local.z)
	if k==KEY_LEFT or k==KEY_A:turn-=.421
	if k==KEY_RIGHT or k==KEY_D:turn+=.421
	if click or k in [KEY_SPACE,KEY_E,KEY_ENTER]:strike(g)

func step(g,dt):
	elapsed+=dt
	ring=maxf(.0,ring-dt)
	echo=maxf(.0,echo-dt)
	if mode!="tap" and elapsed>=until:
		if mode=="together":
			strike(g)
			if mode!="reply":
				mode="together"
				next=hits.size()
				until=elapsed+CALL[next]*.001
		elif mode=="reply":
			if next==replay.size():
				finish(g)
				return
			g.snd.fx(Foley.PHONE,-7.8,.984+.031*next)
			echo=.249
			next+=1
			until=elapsed+(.769 if next==replay.size() else replay[next]*.001)
		elif next>=CALL.size():
			mode="tap"
			start=elapsed
		else:
			g.snd.fx(Foley.BOARD,-8.,.926+.047*next)
			echo=.248
			next+=1
			until=elapsed+(.376 if next==CALL.size() else CALL[next]*.001)
	var p=g.eve.pieces
	var strength=ring/.213
	var lift=.042*(1.-strength)+.009*sin((1.-strength)*PI)
	if ring<.102:at=lerp_angle(at,turn,1.-exp(-dt*19.5))
	p.SugarTin.position=CENTER+Vector3(.0,.0016*strength*sin(ring*79.),.0)
	p.SugarStick.position=CENTER+Vector3(.119*sin(at),.051+lift,.119*cos(at))
	p.SugarStick.rotation=Vector3(-.274-lift*2.417,.716+.123*sin(at),.0)
	p.SugarStick.visible=mode!="reply"
	tin=g.eye.unproject_position(g.eve.HERE+p.SugarStick.position-Vector3.UP*lift)

func finish(g):
	var p=g.eve.pieces
	for obj in [p.SugarTin,p.SugarStick,p.SugarCord]:obj.hide()
	p.EveReceiver.hide()
	p.EveReceiver.position=g.eve.receiver
	p.EveReceiver.rotation.x=.0
	g.read["lane_beats"]=hits.duplicate()
	g.read["lane_duet"]=via
	g.ui.game=null
	g.ui.dot=true
	mode=""
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.eve.hold(g,Vector3(.557,-.241,-1.366),Vector3(.695,.917,-1.907),43.3)
	var after=["姑姑|咱家的菜板，怎么听着是铁的？","远然|您听出来啦。"]
	if via:after=["妹妹|咱俩敲的。","姑姑|听出来了，还有个小的使筷子刮盘底呢。"]
	elif hits.is_empty():after=["姑姑|没带筷子啊？我给你学一个。","远然|那几下，全搁她那头响了。我奶奶在这头也停了手。"]
	elif hits.size()==1:after=["姑姑|就一下？","远然|让您听听咱家糖盘还结实不。"]
	elif hits.size()<4:after=["姑姑|人家切半天，你就切了这么两下？","远然|那点馅够咱俩吃了。"]
	elif hits[3]>(hits[1]+hits[2])*.847 and hits[3]>=624:
		after=["姑姑|你也记得她要歇一下啊。","远然|她拿刀背把馅往回拢拢，再这么一下。","姑姑|对喽，那一下，床头的玻璃就不响了。"]
	elif hits[3]<240:after=["姑姑|你切得这么急，葱跑啦。","远然|我妹摁着呢。"]
	g.timeline=after+g.timeline
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var gold=WARM
	var msg="奶奶在灶屋剁馅。听听，她在哪儿歇了一下。"
	var help="空格 或 点一下    敲糖盘       R   再听听       F   跟妹妹敲       X   先听她的"
	if mode=="tap":
		msg="想怎么敲，就怎么敲。姑姑等着呢。" if not hits else "听筒那头，也有人拿起了筷子。"
		if hits:help=help.replace("先听她的","就这几下")
	elif mode=="reply":
		msg="姑姑在那头敲饭盒。"
		help="X    接着说"
	elif mode=="together":
		msg="妹妹在等那最后一下。"
		help="X    就这几下"
	u.draw_texture_rect(u.grad,Rect2(0,y-183.,u.size.x,186.),false,Color(1.,1.,1.,.93))
	var pos=ear if mode=="reply" else tin
	var pulse=echo/.249 if mode=="reply" or mode=="listen" else ring/.213
	if mode!="listen":
		for j in [0,1]:
			var r=13.+(1.-pulse)*(29.+j*17.)
			var opacity=(.149+.63*pulse)*(1.-.48*j)
			u.draw_arc(pos,r,.88 if j else -2.14,2.43 if j else -.98,13,Color(gold,opacity),2.25,true)
	var cue=CALL if mode=="listen" else (replay if mode=="reply" else hits)
	var n=next if mode in ["listen","reply"] else hits.size()
	# Subtitles also encode the pause, so the pattern works with sound off.
	var gap=[0.,38.,76.,162.]
	if cue!=CALL:
		for j in range(1,cue.size()):gap[j]=gap[j-1]+clampf(cue[j]*.081+9.,30.,89.)
	for j in 4:
		var h=x-84.+gap[j]
		var lit=j<n
		if not lit and mode=="reply":continue
		var bump=8.*pulse if j==n-1 else .0
		if lit:d.print_ink(u,"笃" if mode=="listen" else "当",Vector2(h,y-116.-bump),26,gold,d.hand,1,3)
		else:u.draw_circle(Vector2(maxf(h,x-76.+(gap[n-1] if n else -38.)+(j-n+1)*37.),y-124.),2.9,Color(GREY,.62))
	d.print_ink(u,msg,Vector2(x,y-74.),33 if u.large else 28,PAPER,d.hand,1,4,x*1.83)
	d.print_ink(u,help,Vector2(x,y-31.),26 if u.large else 22,GREY,d.hand,1,3,x*1.836)
