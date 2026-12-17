extends "res://scripts/play/in_the_gatehouse.gd"
# The player takes up the slack on a hank. A full turn of the wrist winds a
# loop. The three snags stay put when the player goes away to do something else.
const POSTS={3:-1,6:1,10:-1}
const ECHO={3:"陈小满    我小时候，她叫我伸着俩胳膊。",6:"陈小满    一犯困，手就往一块儿合。",10:"陈小满    再后来就用椅子了。椅子也犯困。"}
var n=0
var side=0
var center=Vector2.ZERO
var post=Vector2.ZERO
var pulled=.0
var turn=.0
var lead=.0
var snag=.0
var drag=false
var holding=false
var helping=false
var thread_at=Vector2.ZERO

func begin(g):
	start(g,"yarn")
	cancel_press()
	n=g.read.get("porter_loops",0)
	side=POSTS.get(n,0)
	pulled=.0
	turn=.0
	lead=.0
	snag=.0
	step(g,.0)

func cancel_press():
	holding=false
	drag=false
	helping=false
	pulled=.0
	thread_at=Vector2.ZERO

func post_end():
	return Room.CHAIR+Vector3(.356*side,.18,.195)

func unhook(g,s):
	if s!=side:
		say("陈小满    看，另一边绷紧了。",1.728)
		g.snd.fx("bobbin",-21.,.88)
		return
	say(ECHO[n],3.14)
	g.snd.fx("green_bead",-23.,.74+.047*n)
	side=0
	snag=.0
	lead=.394
	turn=.038

func step(g,dt):
	if screen!=g.ui.size:fit(g)
	now+=dt
	age=maxf(.0,age-dt)
	if n==12:
		lead+=dt
		if lead>=1.724:
			cancel_press()
			done(g,"porter_yarn",true)
			return
	elif side!=0:
		snag+=dt
		if helping and snag>1.632:unhook(g,side)
	elif lead>.0:lead-=dt
	else:
		var amount=minf(pulled,dt*2.395)
		pulled-=amount
		if holding or helping:amount=dt*(1.013 if helping else 1.139)
		turn+=amount
		if turn>=1.:
			room.loops[n].hide()
			turn=.0
			n+=1
			g.read.porter_loops=n
			g.snd.fx("paper",-25.3,.821+n*.021)
			if n==12:
				age=.0
				lead=.0
				g.snd.fx("bobbin",-18.,1.24)
			elif POSTS.has(n):
				side=POSTS[n]
				pulled=.0
				snag=.0
				age=.0
				g.snd.fx("key",-24.,.87)
	draw_yarn(g,dt)

func draw_yarn(g,_dt):
	var a=TAU*turn
	var speed=n+turn
	var roll=room.roll
	var up=Room.LOOSE+Vector3(.098+.045*sin(a),.167+.014*cos(a*2.)+.006*sin(3.734*now),-.113)
	var pull=.5+.5*sin(snag*9.24)
	if side:up.x+=.056*side*pull
	var size=.286+.061*speed
	roll.scale=Vector3.ONE*size
	roll.position=up.lerp(Vector3(-1.832,.614,.527),smoothstep(.64,1.54,lead)) if n==12 else up
	roll.rotation=Vector3(-.46*speed,.44*sin(2.38*speed),speed*TAU)
	center=g.eye.unproject_position(Room.P+roll.position)
	if n==12:
		for part in room.heat:part.hide()
		return
	var dir=1. if n%2==0 else -1.
	# The last pass crosses from the far side.
	if n>=10:dir=-dir
	var fraction=.98*dir*cos(PI*turn)
	if n==9:fraction=-.98*cos(TAU*turn)
	var at=room.yarn_at(n,fraction)
	var caught=null
	if side:
		caught=post_end()
		post=g.eye.unproject_position(Room.P+caught)
		caught.y+=pull*.011
	if lead>0. and n<12:
		var q=clampf(lead/.394,.0,1.)
		caught=at+Vector3(.0,.121*q+.078*sin(PI*q),.049)
	room.thread(at,roll.position+Vector3(.0,.037,-.084)*size,.009 if side else .074+.044*sin(a),.012 if side else .017*sin(now*4.1),caught)

func input(g,e,k,click):
	if n==12:return
	if close(e,k):
		cancel_press()
		done(g,"porter_yarn",false)
		return
	if k==KEY_F:
		cancel_or_help()
		return
	if e is InputEventKey and e.keycode in [KEY_E,KEY_SPACE,KEY_ENTER]:
		holding=e.pressed
		if holding:helping=false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		drag=e.pressed
		thread_at=Vector2.ZERO
	if side:
		if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT] or click:
			helping=false
			var s=-1 if k in [KEY_A,KEY_LEFT] else 1
			if click:s=-1 if e.position.x<screen.x*.5 else 1
			unhook(g,s)
		return
	if drag and (click or e is InputEventMouseMotion):
		var point=e.position-center
		if point.length()>screen.y*.027:
			helping=false
			if not thread_at.is_zero_approx():
				var angle=clampf(thread_at.angle_to(point),-1.727,1.727)
				pulled=clampf(pulled+absf(angle)/TAU,.0,1.334)
			thread_at=point
		else:thread_at=Vector2.ZERO

func cancel_or_help():
	var was=helping
	cancel_press()
	helping=not was

func draw(u):
	if n==12:
		draw_words(u,"好了","陈小满    留一截，别缠进去。","")
		return
	var hint="按住 E 或按左键绕圈    F 小满搭手    X 搁下"
	var line="往线团上绕，别叫线绷得太紧。"
	var title="缠毛线"
	if side:
		title="挂住了"
		line="哪边挂住了，往上挑一下。"
		hint="A 左椅背    D 右椅背    F 小满搭手    X 搁下"
		var q=post+Vector2(.0,-23.-6.*sin(6.272*snag))
		u.draw_polyline(PackedVector2Array([q+Vector2(-10.,6.),q+Vector2(-1.,-3.),q+Vector2(8.,6.)]),LIT,2.32,true)
	elif not helping and not holding and not drag:
		var r=u.size.y*(.068+.0041*n)
		u.draw_arc(center,r,.44+now*1.79,4.28+now*1.79,49,Color(CREAM,.675),1.6,true)
		u.draw_circle(center+Vector2.from_angle(4.28+now*1.79)*r,3.118,LIT,true,-1.,true)
	if helping:hint="小满搭着手呢    F 换我来    X 搁下"
	draw_words(u,title,line,hint)
