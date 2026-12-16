extends RefCounted
# Lift the wire into the slipstream. Shielding the loop under the hood
# grows a single bubble. Holding it out to either side frees a stream.
const Road=preload("res://scripts/world/tailboard.gd")
const CREAM=Color("fff0cf")
const MINT=Color("dae4d5")
const LATER={
	"canopy":"远然|有个泡落在黄黄耳朵上。它一抖，耳朵还在，里头的我没了。",
	"wake":"远然|黄黄只在地上左一下、右一下。我俩趴在车帮上，这才看见一串圆影子。",
	"pair":"远然|小满把两个铁丝圈摞起来。打头一个泡泡里，还有个小的。",
	"quiet":"远然|黄黄耳朵都快叫风刮没了。它还知道往阴凉底下跑。"}
const KEEP={"canopy":"黄黄耳朵上有个我。","wake":"它追的是地上的影子。","pair":"小满教我往泡泡里再吹一个。","quiet":"谁也没动。光等风。"}
const SIDE={KEY_A:-1.,KEY_LEFT:-1.,KEY_D:1.,KEY_RIGHT:1.}
const UP=[KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_W,KEY_UP]
var road=Road.new()
var t=.0
var press=false
var mouse=false
var held={}
var steer=.0
var target=.0
var raised=.0
var partner=.0
var invite=false
var next=.0
var next_pair=.0
var message=""
var until=.0
var kind="quiet"
var first=false
var made=0

static func valid(r):
	return not r.has("town_breeze") or r.town_breeze in KEEP

func begin(g):
	t=.0
	next=.0
	next_pair=.0
	partner=.0
	raised=.0
	steer=.0
	invite=false
	first=false
	kind="quiet"
	made=0
	cancel_press()
	g.ui.action=""
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.dot=false
	g.ui.game=self
	say(g,"陈小满|举起来。车一跑，不用吹。",3.7)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	step(g,.0)

func say(g,words,span):
	var cue=words.split("|",false,1)
	g.ui.remember(cue[0],cue[1])
	message=cue[0]+"    "+cue[1]
	until=t+span

func cancel_press():
	press=false
	mouse=false
	target=.0
	held.clear()

func input(g,e,k,click):
	if k==KEY_X or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		finish(g)
		return
	if k==KEY_F and not invite:
		invite=true
		kind="pair"
		g.snd.fx("tin",-22.,1.32)
		say(g,"陈小满|咱俩往一块儿凑凑。",2.7)
	if e is InputEventKey and not e.echo:
		if e.keycode in UP:press=e.pressed
		if e.keycode in SIDE:
			if e.pressed:held[e.keycode]=SIDE[e.keycode]
			else:held.erase(e.keycode)
	if click:mouse=true
	if e is InputEventMouse and mouse:target=clampf((e.position.x/g.ui.size.x-.5)*3.5,-1.,1.)
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
		mouse=false
		target=.0

func bubble(g):
	var scattered=absf(steer)>.551
	var r=.066+.008*sin(t*5.4) if scattered else .168+.026*sin(t*1.73)
	if scattered:
		for j in 3:road.birth(0,r*(.67+.36*j),.72*steer+(j-1)*.456)
	else:road.birth(0,r,steer)
	if not invite:kind="wake" if scattered else "canopy"
	if ((t>1.61 and t<2.91) or (t>14.6 and t<16.2)) and not first and (not invite or partner>.864):
		first=true
		say(g,"陈小满|往外挪挪……呀，这么多！" if scattered else "陈小满|嘘。里头还有一个镇子。",2.65)
	if made%3==0:g.snd.fx("whiff",-24.,1.08+.227*steer)
	g.snd.fx("soap",-20.3 if scattered else -18.7,1.216 if scattered else .78)
	next=t+(.248 if scattered else .612)
	made+=1

func step(g,dt):
	t+=dt
	if t>=Road.LENGTH:
		finish(g)
		return
	var dir=.0
	for d in held.values():dir+=d
	if mouse:dir=target
	steer=move_toward(steer,dir,dt*3.67)
	var was_up=raised>.66
	raised=move_toward(raised,1. if press or mouse else .0,3.147*dt)
	partner=move_toward(partner,1. if invite else .0,dt*1.84)
	road.travel(g,t,dt,steer)
	road.hands(t,steer,raised,partner)
	if not was_up and raised>.66:g.snd.fx("whiff",-21.,.817)
	if t>.57 and t<Road.LENGTH-.8:
		if raised>.85 and t>=next:bubble(g)
		if partner>.89 and t>=next_pair:
			road.birth(1,.118+.055*cos(t*4.21),.388)
			if raised>.85:road.birth(1,.051,.414)
			g.snd.fx("soap",-21.1,.966)
			next_pair=t+.69
	road.breeze(t,dt)
	if t-dt<4.34 and t>=4.34:
		if g.read.has("shells"):say(g,"陈小满|又想踩我的鞋呀，黄黄！",2.678)
		elif g.read.has("village"):say(g,"陈小满|黄黄，你咋跟到镇上来了？",2.678)
		else:say(g,"陈小满|哎，这谁家的狗？",2.678)
	if t-dt<7.15 and t>=7.15:say(g,"远然|你看，它追的底下那个！" if road.saw_shadow else "远然|黄黄，你先走！",2.665)
	if t-dt<11.46 and t>=11.46:say(g,"陈小满|钻玉米地里去了。",3.45)
	if t-dt<18.68 and t>=18.68:say(g,"陈小满|它怎么比咱们还早？",3.64)

func finish(g):
	if t<Road.LENGTH:
		road.arrive(g)
	g.read["town_breeze"]=kind
	cancel_press()
	g.ui.game=null
	road.audio.stop()
	road.hands(t,0.,.0,.0)
	for b in road.bubbles:
		b.sphere.hide()
		b.spot.hide()
	g.timeline=[LATER[kind]]+g.timeline
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func draw(u):
	var h=u.size.y
	var x=u.size.x*.5
	u.draw_texture_rect(u.grad,Rect2(0,h-157.,u.size.x,158.),false)
	var d=u.press
	if t<until:d.print_ink(u,message,Vector2(x,h-78),27 if u.large else 24,CREAM,d.hand,1,3,1.87*x)
	var words="按住 E 或左键举起    左右挪到风口    F  递一个给小满    X  到桥那头"
	if invite:words="按住 E 或左键一起吹     左右挪一挪     X  到桥那头"
	elif t>6.3 and raised>.73:words="中间一个大泡    两边一串小的    F  一起吹    X  到桥那头"
	d.print_ink(u,words,Vector2(x,h-33),22 if u.large else 19,MINT,d.hand,1,2,x*1.87)
