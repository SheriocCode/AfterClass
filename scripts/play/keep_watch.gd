extends RefCounted
# The students' imaginary night is recorded on its own strip. It can never
# be sent as the real footage from July, nor replace one of the outdoor takes.
const Film=preload("res://scripts/play/three_seconds.gd")
const SUBJECT=["flowers","roof","chair"]
const NAMES=["墙边那一排","屋顶的天","灯底下那个人"]
const EYE=Vector3(-7.324,.841,-2.202)
const LOOK=[Vector3(-9.814,1.97,-4.471),Vector3(-8.798,3.768,-7.661),Vector3(-6.431,1.026,-5.634)]
const RECORDS={
	"flowers":["远然|才眨一下眼。它们什么时候转的头？","陈小满|咱俩倒回去看。","远然|带子上有一阵风，吹得每朵花都点了下头。"],
	"roof":["陈小满|那条线是电线。底下那个是月亮。","远然|月亮挪过去了。","陈小满|还剩几秒？","远然|一秒多。","陈小满|正好。月亮掉到另一头去了。"],
	"chair":["陈小满|别瞅我，花在你那边儿。","远然|你说话的时候，灯绳一晃一晃的。","陈小满|那你怎么净拍我？","远然|……绳儿细，对不上焦。"]}
var lamp
var tape=Film.new()
var pose=[]
var phase=""
var spot=0
var at=Vector3.ZERO
var point=Vector3.ZERO
var clock=.0
var sweep=.0
var pressed=false
var when=.0
var count=0
var begin_at=.0
var sky=.0

static func valid(r):
	if r.has("husk_watch"):
		if r.husk_watch not in ["flowers","roof","chair","sleep"]:return false
		var time=r.get("husk_time",-1)
		if not time is int or time<0 or time>568:return false
	else:
		if r.has("husk_time") or r.has("husk_word") or r.has("husk_shot"):return false
	if r.has("husk_word") and (r.husk_word not in ["next","ours"] or r.husk_watch=="sleep"):return false
	if r.has("husk_shot"):
		var packet=r.husk_shot
		if not packet is Array or packet.size()!=Film.FRAMES or r.husk_watch=="sleep":return false
		for img in packet:
			if not Film.readable(img):return false
	return true

static func watch_time(minutes):
	var value=20*60+8+minutes
	return "%02d:%02d"%[floori(value/60.)%24,value%60]

func begin(g):
	lamp=g.late_summer.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	sky=lamp.hours
	spot=0
	phase="look"
	when=.0
	sweep=.0
	clock=.0
	pressed=false
	tape.cancel()
	point=LOOK[0]
	at=g.north.P+EYE
	g.hold_view(at-Vector3.UP*1.58,g.north.P+point,63.)
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.snd.fx("night_flap",-12.,.847)
	lamp.light(g,.0)

func cancel_press():pressed=false

func switch(d):
	spot=posmod(spot+d,SUBJECT.size())

func record(g):
	phase="record"
	begin_at=when
	pressed=false
	count=0
	clock=.0
	tape.cancel()
	g.snd.fx("key",-17.,.863)

func input(g,e,key,click):
	if key==KEY_X:
		close(g,false)
		return
	var confirm=key in [KEY_E,KEY_ENTER,KEY_KP_ENTER]
	if phase=="record" or phase=="doze":return
	if phase=="review":
		if confirm or click:close(g,true)
		elif key in [KEY_R,KEY_BACKSPACE]:
			phase="look"
			tape.cancel()
			clock=.0
			when=begin_at
		return
	if key==KEY_F:
		phase="doze"
		begin_at=when
		clock=.0
		cancel_press()
		return
	if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		switch(1 if key in [KEY_RIGHT,KEY_D] else -1)
		return
	if e is InputEventKey and e.keycode==KEY_SPACE:pressed=e.pressed
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT:pressed=e.pressed
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			when=clampf(when+(.083 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -.083),0.,1.)
	if click:
		if e.position.x<g.ui.size.x*.222:
			switch(-1)
			return
		elif e.position.x>g.ui.size.x*.778:
			switch(1)
			return
	if confirm or click:record(g)

func step(g,dt):
	clock+=dt
	point=point.lerp(LOOK[spot],1.-exp(-dt*6.108))
	g.hold_view(at-Vector3.UP*1.58,g.north.P+point,53. if spot==0 else (43. if spot==1 else 48.))
	if phase=="doze":
		when=lerpf(begin_at,1.,smoothstep(.07,3.14,clock))
		if clock>3.812:
			close(g,true)
			return
	elif phase=="look" and pressed:
		when=minf(1.,when+dt*.124)
		sweep-=dt
		if sweep<=.0:
			sweep=.716
			g.snd.fx("night_flap",-18.,.94+when*.157)
	elif phase=="record":
		when=minf(1.,begin_at+clock*.091)
		# Wait for the camera to settle before the first exposure.
		if clock>.325+count*.2 and count<Film.FRAMES:
			tape.record_frame(g)
			count+=1
		if count>=Film.FRAMES and clock>3.362:
			g.snd.fx("key",-16.,1.19)
			phase="review"
			pressed=false
			clock=.0
	lamp.light(g,when)

func close(g,keep):
	if keep:
		var asleep=phase=="doze"
		g.read["husk_watch"]="sleep" if asleep else SUBJECT[spot]
		g.read["husk_time"]=roundi(568.*begin_at)
		if asleep:g.timeline=g.story.shade_sleep.duplicate(true)
		else:
			if tape.packet.size()==Film.FRAMES:g.read["husk_shot"]=tape.packet.duplicate()
			g.timeline=RECORDS[SUBJECT[spot]].duplicate()+g.story.shade_keep.duplicate(true)
			g.town.south.recall(g,"shade_keep")
	else:g.read.erase("shade_cot")
	tape.cancel()
	lamp.light(g,.835 if keep else sky)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	cancel_press()
	phase=""
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func draw(u):
	var w=u.size.x
	var h=u.size.y
	var centre=w*.5
	var d=u.press
	var sun=Color("ffdf99")
	var white=Color("f2e5cd")
	if phase=="doze":
		var blink=(1.-smoothstep(2.52,3.776,clock))*smoothstep(.0,1.268,clock)
		u.draw_rect(Rect2(Vector2.ZERO,u.size),Color(.016,.028,.036,blink))
		return
	u.draw_texture_rect(u.grad,Rect2(.0,h-161.,w,163.),false,Color(1.,1.,1.,.841))
	d.print_ink(u,watch_time(roundi(568.*when)),Vector2(centre,h*.091),22,white,d.mono,1,3)
	var line="‹      "+NAMES[spot]+"      ›"
	var keys="左右换镜头    右键或空格按住扇风    E 或点中间拍三秒    F 打个盹    X 起身"
	if phase=="record":
		keys=""
		line="还剩  %.1f  秒"%maxf(0.,3.362-clock)
		u.draw_circle(Vector2(centre-88,h-75.),5.,Color("e5a47e"))
	elif phase=="review":
		line="陈小满    这一小截儿留着吗？"
		keys="E 留下   R 再拍一次   X 先不拍了"
	elif when>.975:line="陈小满    远然，你看那边。"
	d.print_ink(u,line,Vector2(centre,h-74.),28 if u.large else 25,sun,d.hand,1,3,w*.876)
	d.print_ink(u,keys,Vector2(centre,h-37.),22 if u.large else 20,white,d.hand,1,3,w*.897)
