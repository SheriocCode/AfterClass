extends RefCounted
const Roll=preload("res://scripts/play/proof_roll.gd")
const Site=preload("res://scripts/world/xiangyang.gd")
const PRESS=[KEY_A,KEY_D,KEY_RIGHT,KEY_LEFT]
var keys={}
var pose=[]
var roll=[]
var picked=0
var lean=.0
var drag=.0
var wave=.0
var rock=false
var now=.0
var stage=0
var cooldown=.0
var work
var clock=.0

func begin(g):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.ui.dot]
	g.ui.game=self
	Roll.show(g,Site.TRAY+Vector3(.0,.824,.265),Site.TRAY+Vector3(.0,.028,.01),48.)
	roll=g.read.photo_roll
	now=.0
	cooldown=.0
	clock=.0
	select(g,g.read.photo_pick)

func select(g,i):
	cancel_press()
	picked=posmod(i,roll.size())
	work=roll[picked]
	lean=.0
	wave=.0
	stage=floori((work.soak.x+work.soak.y)*2.)
	g.read["photo_pick"]=picked
	g.studio.land.soak(Roll.texture(work))
	refresh(g)

func refresh(g):
	g.studio.land.rock(work.soak,lean,now)

func cancel_press():
	rock=false
	drag=.0
	keys.clear()

func input(g,e,k,click):
	if e is InputEventKey and e.keycode in PRESS:
		if not e.pressed:keys.erase(e.keycode)
		elif not e.echo:
			rock=false
			drag=.0
			keys[e.keycode]=true
		return
	if k==KEY_X:
		done(g,false)
	elif k==KEY_TAB and roll.size()>1:
		g.snd.fx("paper",-16.,.79)
		select(g,picked+(-1 if e.shift_pressed else 1))
	elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER] or (click and visible()):
		if visible():done(g,true)
		else:
			clock=2.786
			g.snd.fx("tick",-20.)
	elif k==KEY_SPACE or click:
		rock=not rock
		keys.clear()
		drag=.0
		wave=.0
	elif e is InputEventMouseMotion and absf(e.relative.x)>2. and not rock:
		drag=clampf(drag+e.relative.x*.043,-1.,1.)

func visible():
	return work.soak==Vector2.ONE

func step(g,dt):
	now+=dt
	wave+=dt
	cooldown=maxf(.0,cooldown-dt)
	clock=maxf(.0,clock-dt)
	var target=drag
	drag=move_toward(drag,.0,dt*.996)
	if rock:target=sin(wave*3.045)
	if not keys.is_empty():target=float(keys.has(KEY_RIGHT) or keys.has(KEY_D))-float(keys.has(KEY_LEFT) or keys.has(KEY_A))
	if visible():target=.0
	lean=move_toward(lean,target,dt*4.334)
	if not visible():
		if absf(lean)>.813 and cooldown<=.0:
			g.snd.fx("splash" if g.snd.bank.has("splash") else "slide",-23.,1.192+lean*.124)
			cooldown=.755
		var pour=Vector2(maxf(-lean,.0),maxf(lean,.0))
		work.soak=(work.soak+dt*pour*.546).min(Vector2.ONE)
		var lap=floori((work.soak.x+work.soak.y)*2.)
		if lap>stage:
			stage=lap
			g.snd.fx("tick",-23.,1.+lap*.025)
		if visible():
			rock=false
			g.snd.fx("note",-21.,1.057)
	refresh(g)

func done(g,take):
	cancel_press()
	if take:
		var first=not g.read.has("photo_keep")
		work.dry=true
		g.read["photo_keep"]=picked
		g.snd.fx("paper",-14.,.862)
		g.timeline=["王杰|先挂上晾一晾。","陈小满|你帮我把右边那个夹子捏开。"] if first else ["远然|我换了个夹子，把这一张也挂了起来。"]
		if first:
			if work.pose[0]:g.timeline.push_front("陈小满|你看，挨我这边的肩膀，光了一小块儿皮。")
			elif work.pose[4]:g.timeline.push_front("陈小满|我都看见领带下面露出来的双面胶了。")
			else:g.timeline.push_front("陈小满|它光着脖子还挺精神。")
		if g.read.has("photo_given"):g.timeline=["王杰|那张留橱窗。这张给你，我找个信封。"]
	g.read["photo_at"]=2
	g.studio.land.drain()
	g.studio.land.hang(g)
	Roll.pose_back(g,pose)
	work=null
	g.advance()

func draw(u):
	var w=u.size.x
	var h=u.size.y
	var s=minf(w/1280.,h/720.)
	var ink=Color("efddbd")
	var edge=Color("e2a479")
	var hand=u.press.hand
	var font=26 if u.large else 22
	var sub=23 if u.large else 19
	var n=["头一张","第二张","第三张"][picked]
	u.press.print_ink(u,n+("    ·    已经挂过了" if work.dry else "    /    试样"),Vector2(43.*s,50.*s),font,ink,hand,0,2,w*.4)
	if roll.size()>1:u.press.print_ink(u,"Tab    换一张",Vector2(w-43.*s,50.*s),sub,edge,hand,2,2,w*.321)
	var tip="王杰    别光往一边儿倒。"
	if visible():tip="小满    行了，快捞！"
	elif work.soak.x-work.soak.y>.271:tip="小满    右边还白着呢。"
	elif work.soak.y-work.soak.x>.271:tip="小满    往左，左。"
	elif clock>.0:tip="王杰    你先别捞。等俩边都有影儿。"
	elif work.soak.x+work.soak.y>.727:tip="小满    慢点儿。我能看见了。"
	elif rock:tip="小满    我替你托着这边。"
	var how="晃鼠标或按左右键    摇盘子       空格    "+("停下来" if rock else "一起摇")
	if visible():how="E    "+("换这张挂上" if work.dry else "挂到绳上去")
	u.draw_texture_rect(u.grad,Rect2(.0,h-149.*s,w,150.*s),false,Color(1.,1.,1.,.829))
	u.press.print_ink(u,tip,Vector2(w*.5,h-79.*s),font,ink,hand,1,3,w*.7)
	u.press.print_ink(u,how,Vector2(w*.5,h-33.*s),sub,edge,hand,1,2,w*.71)
	u.press.print_ink(u,"X    先搁这儿",Vector2(w-44.*s,h-33.*s),sub,ink,hand,2,2,w*.221)
