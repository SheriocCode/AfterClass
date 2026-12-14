extends RefCounted
# Two planar steel discs. World units are metres and seconds. Integrate the stop
# point under dry friction rather than mapping the charge to a pre-set outcome.
const ORIGIN=Vector3(-.441,.832,-1.349)
const RED=Vector3(-.318,.832,-1.731)
const LINE=-1.727
const DECEL=1.411
var blue
var red
var mode=""
var v1=Vector2.ZERO
var v2=Vector2.ZERO
var lever=0.
var held=false
var yaw=0.
var delay=0.
var knocks=0
var target
var tries=0
var bump=false
var assisted=false
var success=false
var passed=false

func install(_g,a,b):
	blue=a
	red=b
	restart()
func restart():
	blue.position=ORIGIN
	red.position=RED
	blue.rotation=Vector3.ZERO
	red.rotation=Vector3.ZERO
	lever=0.
	held=false
	delay=0.
	bump=false
	v1=Vector2.ZERO
	v2=Vector2.ZERO
func look(g):
	g.hold_view(Vector3(309.561,0,-.913),Vector3(309.551,.824,-1.476),37.)
func begin(g):
	mode="aim"
	yaw=0.
	tries=0
	passed=false
	assisted=false
	restart()
	look(g)
	g.ui.date_time=0.
	g.ui.dot=false
	g.ui.game=self
func hit(g,auto):
	mode="roll"
	held=false
	assisted=auto
	if auto:
		yaw=0.
		lever=.59
	var speed=sqrt(2.*DECEL*(.033+lever*.585))
	v1=Vector2(sin(yaw),-cos(yaw))*speed
	g.snd.fx("flick",-8,1.02)
	g.snd.fx("slide",-22,1.34)
func stop(g):
	mode="rest"
	delay=.0
	tries+=1
	var d=blue.position.z-LINE
	success=absf(d)<.032 and absf(blue.position.x+.38)<.349
	passed=d<-.031
	if success:
		g.snd.fx("note",-14,1.16)
		if not assisted: g.read["landed"]=true
		if bump: g.read["bumped"]=true
	else:
		g.snd.fx("tick",-10,.78)
func knock(g,label):
	mode="knock"
	knocks=0
	delay=0
	target=label
	g.ui.dot=false
	g.ui.game=self
func cancel_press():
	if mode=="aim":
		held=false
		lever=0.
func input(g,ev,key,down):
	var stroke=ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT
	var press=ev is InputEventKey and ev.keycode==KEY_SPACE and not ev.echo
	if mode=="knock":
		if down or key in [KEY_E,KEY_SPACE,KEY_ENTER]:
			knocks+=1
			delay=0.
			g.snd.fx("knock",-7,1.31 if knocks==1 else 1.58)
			if knocks==1:
				target.text="37 号\n周   远"
			else:
				target.text="37 号\n到"
				mode="arrived"
		return
	if mode=="rest" and not success:
		if key in [KEY_E,KEY_ENTER]:
			restart()
			hit(g,true)
		elif down or key==KEY_SPACE:
			restart()
			mode="aim"
			held=true
		return
	if mode!="aim":return
	if key in [KEY_E,KEY_ENTER]:
		hit(g,true)
	elif press or stroke:
		if ev.pressed and not held:
			lever=0.
			delay=0.
			held=true
		elif held and not ev.pressed: hit(g,false)
	elif ev is InputEventMouseMotion and held:
		yaw=clampf(yaw+ev.relative.x*.00164,-.48,.48)
func integrate(item,v,dt):
	var next=v.move_toward(Vector2.ZERO,DECEL*dt)
	var shift=(v+next)*.5*dt
	item.position+=Vector3(shift.x,0,shift.y)
	item.rotation.y+=shift.length()*14.
	if item.position.z< -1.962:
		item.position.z=-1.962
		next.y=absf(next.y)*.15
	return next
func step(g,dt):
	delay+=dt
	match mode:
		"aim":
			var dx=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
			yaw=clampf(yaw+dt*dx*.664,-.48,.48)
			if held: lever=pingpong(delay*.72,1.)
		"roll":
			v1=integrate(blue,v1,dt)
			v2=integrate(red,v2,dt)
			var rel=Vector2(red.position.x-blue.position.x,red.position.z-blue.position.z)
			if rel.length()<.037 and (v1-v2).dot(rel)>0.:
				var normal=rel.normalized()
				var impulse=(v1-v2).dot(normal)*.791*normal
				v1-=impulse
				v2+=impulse
				g.snd.fx("flick",-9,1.49)
				bump=true
			if v1.length_squared()+v2.length_squared()<.00001: stop(g)
		"rest":
			if success and delay>.723:
				g.timeline.push_front("赵小满|喂，你把我的撞出去了！" if bump else ("赵小满|你看，两个人都到了。" if not assisted else "赵小满|你这一下轻点儿。哎，刚好。"))
				finish(g)
			elif not success and delay>2.416:
				restart()
				mode="aim"
		"arrived":
			if delay>.425: finish(g)
func finish(g):
	mode=""
	g.ui.game=null
	g.ui.dot=true
	g.advance()

func draw(ui):
	var mid=ui.size*.5
	var h=ui.size.y
	var x=mid.x
	ui.draw_texture_rect(ui.grad,Rect2(0,h-236,ui.size.x,236),false)
	if mode in ["knock","arrived"]:
		for i in 2:
			var p=Vector2(x+31.*i-15.5,h-135)
			ui.draw_arc(p,8,0,TAU,26,ui.amber,1.5,true)
			if i<knocks: ui.draw_circle(p,5,ui.amber)
		ui.say("敲两下，让他听见。",Vector2(x,h-87),29,ui.white,1,true)
		ui.say("空格 / 左键 / E      敲一下",Vector2(x,h-43),21,ui.amber)
		return
	var line="蓝盖子停在白线上"
	if mode=="rest":
		line="刚好！" if success else ("过了。再轻一点。" if passed else "还差一点。再试试。")
		if bump and not success: line="碰到她的了。朝旁边一点。"
		if not success and tries>=3: line+="    E  让小满教你"
	elif mode=="aim" and tries>0:line="按住，等指针碰到黄线再松手"
	if absf(yaw)>.016:
		var dir=Vector2(sin(yaw),-cos(yaw))
		var pt=Vector2(x+16,h-236)
		ui.draw_line(pt,pt+dir*47,ui.amber,2.,true)
	ui.say(line,Vector2(x,h-145),27,ui.white,1,true)
	var p=Vector2(x-184,h-104)
	ui.draw_rect(Rect2(p,Vector2(368,5)),Color(1.,.93,.79,.24))
	ui.draw_rect(Rect2(p+Vector2(198,0),Vector2(37,5)),ui.amber)
	ui.draw_rect(Rect2(p+Vector2(368*lever-2,-7),Vector2(4,20)),ui.white)
	ui.say("按住空格或左键，松手弹出        A / D  调方向        E  帮弹",Vector2(x,h-41),21,ui.white)
