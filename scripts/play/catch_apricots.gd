extends RefCounted
# Move the two hems under a ripening apricot. A missed one ends up in the grass.
# Between sessions only the ripeness order and each landing have to be saved.
const Bank=preload("res://scripts/world/high_bank.gd")
const ORIGIN=Vector3(-17.61,1.332,-5.174)
const CAMERA=Vector3(-15.938,2.134,-5.174)
const LOOK=Vector3(-17.657,1.897,-5.174)
const REST=[Vector2(-.018,-.028),Vector2(-.078,.097),Vector2(.065,.116),Vector2(.008,-.153),Vector2(.09,-.047)]
const TARGET=[.206,-.692,.751,.079,-.881]
const FRUIT=[0,1,0,1,2]
const SIDE=1.016
const TIME=.677
const HEIGHT=1.454
const WIDTH=.416
var site
var eye
var cloth
var ink
var fruits=[]
var pos=.0
var aim=.0
var shift=.0
var press_left=false
var press_right=false
var help=false
var repeat=false
var stage=""
var clock=.0
var elapsed=.0
var waits=.0
var pulse=.0
var caught=[]
var seat=Vector2.ZERO
var hit=.0

func begin(g):
	site=g.north.land.bank
	eye=g.eye
	g.orchard.focus(g,Bank.P+CAMERA,Bank.P+LOOK,65.)
	g.ui.game=self
	site.pieces.SecondJacket.hide()
	site.pieces.HoldLeft.show()
	site.pieces.HoldRight.show()
	cloth=MeshInstance3D.new()
	cloth.mesh=PlaneMesh.new()
	cloth.mesh.size=Vector2(.738,.958)
	cloth.mesh.subdivide_width=40
	cloth.mesh.subdivide_depth=52
	cloth.extra_cull_margin=.49
	ink=ShaderMaterial.new()
	ink.shader=preload("res://shaders/apron.gdshader")
	cloth.material_override=ink
	site.root.add_child(cloth)
	repeat=g.read.has("grove_share")
	caught=g.read.get("grove_catch",[]).duplicate()
	for i in FRUIT.size():
		var fruit=site.pieces["SplitGold"+str(FRUIT[i])].duplicate()
		site.root.add_child(fruit)
		fruit.rotation=Vector3(.114,.996*i,.147)
		fruit.hide()
		fruits.append(fruit)
	for i in caught.size():
		if caught[i]:fruits[i].show()
	elapsed=.0
	pos=.0
	aim=.0
	shift=.0
	clock=.0
	pulse=.0
	seat=Vector2.ZERO
	help=false
	cancel_press()
	prepare()
	show_cloth()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func prepare():
	stage="rustle"
	elapsed=.0
	var i=caught.size()
	waits=1.55 if i==0 else 1.013+(i%2)*.14
	fruits[i].position=ORIGIN+Vector3(-.117,HEIGHT,TARGET[i])
	fruits[i].show()

func cancel_press():
	press_left=false
	press_right=false

func finish(g):
	for node in fruits:node.queue_free()
	fruits.clear()
	cloth.queue_free()
	ink=null
	site.pieces.SecondJacket.show()
	site.pieces.HoldLeft.hide()
	site.pieces.HoldRight.hide()
	site=null
	eye=null
	g.orchard.back(g)
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if caught.size()==5:
		g.read.erase("grove_catch")
		if not repeat:
			g.read["grove_yield"]=caught.duplicate()
			g.read["grove_coat"]=true
		g.play_lines("grove_more" if repeat else "grove_take")
	else:
		if not repeat:g.read.erase("grove_coat")
		if not caught.is_empty():g.read["grove_catch"]=caught.duplicate()
		g.timeline=[]
		g.advance()

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed):
		finish(g)
		return
	if k==KEY_F:help=not help
	if e is InputEventKey and not e.echo:
		if e.keycode in [KEY_LEFT,KEY_A]:
			press_left=e.pressed
			if e.pressed:
				help=false
				aim=minf(pos,aim)-.114
		if e.keycode in [KEY_RIGHT,KEY_D]:
			press_right=e.pressed
			if e.pressed:
				help=false
				aim=maxf(pos,aim)+.114
	if click or (e is InputEventMouseMotion and not help):
		var at=eye.project_ray_origin(e.position)-Bank.P
		var dir=eye.project_ray_normal(e.position)
		if absf(dir.x)>.01:
			aim=at.z-ORIGIN.z+dir.z*(ORIGIN.x-at.x)/dir.x
			help=false
	if k in [KEY_SPACE,KEY_ENTER,KEY_E] and stage=="rustle":elapsed=maxf(elapsed,waits)

func show_cloth():
	cloth.position=ORIGIN+Vector3(.0,.0,pos)
	for side in [-1,1]:
		var grip=site.pieces.HoldLeft if side>0 else site.pieces.HoldRight
		grip.position=cloth.position+Vector3(.296,.037+.014*cos(2.*clock+.36)-.05*side*shift,.461*side)
		grip.rotation.y=pos*.433
	ink.set_shader_parameter("swing",shift)
	ink.set_shader_parameter("clock",clock)
	ink.set_shader_parameter("pulse",pulse)
	ink.set_shader_parameter("dimple",seat)
	var rests=PackedVector4Array()
	for j in 5:
		var q=REST[j]
		var weight=.0
		if j<caught.size() and caught[j]:
			weight=1.
			var lift=.0
			if stage=="land" and j==caught.size()-1:
				weight=smoothstep(.0,.182,elapsed)
				q=seat.lerp(q,smoothstep(.0,.529,elapsed))
				lift=.111*maxf(.0,sin(elapsed*10.61))-.03*pulse
			var bounce=-.101+.014*cos(2.*clock+q.x)+.13*(q.x*q.x*4.3+q.y*q.y*1.83)-.1*q.y*shift
			fruits[j].position=cloth.position+Vector3(q.x,bounce+lift,q.y)
		rests.append(Vector4(q.x,q.y,weight,.0))
	ink.set_shader_parameter("rests",rests)

func step(g,dt):
	clock+=dt
	elapsed+=dt
	pulse=maxf(.0,pulse-2.36*dt)
	var i=caught.size()
	if help and i<5 and stage!="land":aim=TARGET[i]
	elif press_left!=press_right:aim+=dt*(2.36 if press_left else -2.36)
	aim=clampf(aim,-SIDE,SIDE)
	var old=pos
	pos=move_toward(pos,aim,dt*3.2)
	shift=lerpf(shift,clampf((pos-old)/maxf(.001,dt*2.),-1.,1.),1.-exp(-dt*12.))
	match stage:
		"rustle":
			fruits[i].position.z=ORIGIN.z+TARGET[i]+.038*sin(22.31*elapsed)
			fruits[i].rotation.z=.31*cos(9.8*elapsed)
			if elapsed>=waits:
				g.snd.fx("paper",-21.,1.384+.047*i)
				stage="fall"
				elapsed=.0
		"fall":
			var t=minf(1.,elapsed/TIME)
			var x=lerpf(-.117,REST[i].x,t)
			fruits[i].position=ORIGIN+Vector3(x,HEIGHT-(HEIGHT+.05)*t*t,TARGET[i]+.052*sin(t*PI))
			fruits[i].rotation.z+=dt*3.738
			if t>=1.:
				hit=TARGET[i]-pos
				stage="land"
				elapsed=.0
				if absf(hit)<WIDTH:
					seat=Vector2(x,hit)
					caught.append(true)
					pulse=1.
					g.snd.fx("apron",-8.,1.074-.048*i)
				else:
					caught.append(false)
					g.snd.fx("step",-23.,1.641)
		"land":
			if not caught[-1]:
				var y=maxf(.0,1.-elapsed*3.338)
				fruits[i-1].position.y=Bank.LOW+.062+.963*y*y
				fruits[i-1].position.z+=signf(hit)*dt*.673
				fruits[i-1].rotation.z+=dt*5.128
			if elapsed>.617:
				if not caught[-1]:fruits[i-1].hide()
				if i==5:
					finish(g)
					return
				prepare()
	show_cloth()

func draw(u):
	var h=u.size.y
	var w=u.size.x
	var text="校服扯平。往晃的那颗底下站。"
	if stage=="land":
		text="底下软，掉了也能吃。" if not caught[-1] else ("哎，兜住了！" if caught.count(true)==1 else "别叫它跳出来。")
	elif caught.size()==4:text="最后一颗。你看，鸟啄了一小口。"
	elif not caught.is_empty():text="你把衣服往那边带一点儿。"
	if stage=="rustle":
		var f=fruits[caught.size()]
		var mark=eye.unproject_position(Bank.P+f.position)
		var r=h*(.029+.004*sin(5.4*elapsed))
		var a=mark+Vector2(-.033,.12)*r
		for side in [-1,1]:
			var p=a+Vector2(r*side,0)
			u.reply.pencil(u,p,p+Vector2(6.*side,-4.),Color("ffe2a8"),1.77)
			u.reply.pencil(u,p+Vector2(1,4.),p+Vector2(8.*side,6.),Color("ffe2a8"),1.69)
	var keys="← → 或鼠标  移衣角       空格  摇一下       F  "+("自己来" if help else "让小满带我接")+"       X  歇会儿"
	u.draw_texture_rect(u.grad,Rect2(.0,h-164.,w,166.),false,Color(1.,1.,1.,.89))
	u.press.print_ink(u,text,Vector2(w*.5,h-77.),27 if u.large else 24,Color("ffedc9"),u.press.hand,1,3,w*.93)
	u.press.print_ink(u,keys,Vector2(w*.5,h-32.),24 if u.large else 21,Color("dae8dc"),u.press.hand,1,3,w*.94)
