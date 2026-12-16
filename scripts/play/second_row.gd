extends RefCounted
# Slide the window on its track with one hand, ask for another hand,
# or leave a palm print behind. There is no timing threshold.
const P=preload("res://scripts/world/bean_walk.gd").P
const SEAT=Vector3(-4.683,1.873,14.295)
const GRANDMA=Vector3(-.209,1.236,-5.194)
const S=Vector3(-4.456,1.894,13.283)
const VIEW=38.
var shutter
var frame
var box
var pane
var mouth
var in_seat=false
var age=.0
var pulled=.0
var target=.0
var next_sound=.0
var held=false
var hand=""
var exit_time=.0
var grip=Vector2.ZERO
var ghost
var choice=""
var sailing=false

func build(g):
	var tray=g.north.land.supper
	frame=Node3D.new()
	tray.root.add_child(frame)
	for n in ["LastRow","LuggageRack","WindowLatch"]:tray.parts[n].reparent(frame,false)
	shutter=tray.parts.WindowLatch
	box=tray.parts.GrandmaCuff
	mouth=tray.parts.AtTheGate
	pane=MeshInstance3D.new()
	pane.mesh=QuadMesh.new()
	pane.mesh.size=Vector2(1.847,.691)
	ghost=ShaderMaterial.new()
	ghost.shader=preload("res://shaders/dust_on_glass.gdshader")
	ghost.set_shader_parameter("noise_tex",g.room.grain_map)
	pane.material_override=ghost
	pane.position=Vector3(-.696,-.048,.0)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shutter.add_child(pane)

func camera(g,x=.0):
	frame.position.x=x
	var up=sin(4.48*age)*.0021+sin(x*28.)*.002
	var pos=SEAT+Vector3(x-.025*pulled,up-.026*pulled,.0)
	var look=GRANDMA+Vector3(x*.283-.238,.297,.0)
	g.hold_view(P+pos-Vector3.UP*1.58,P+look,VIEW)
	var p=shutter.to_global(Vector3(.218,-.09,.064))
	grip=g.eye.unproject_position(p)

func board(g):
	if not frame:build(g)
	var land=g.north.land
	for n in land.destination_labels:n.hide()
	land.pieces.CountyLine.hide()
	land.supper.parts.SummerFare.hide()
	land.dog.hide()
	g.girl.hide()
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.dot=false
	land.supper.coach_visible(true)
	frame.show()
	in_seat=true
	sailing=false
	age=.0
	exit_time=.0
	hand=""
	choice=""
	pulled=.0
	target=.0
	next_sound=.0
	shutter.position=S
	box.rotation.z=-.793
	ghost.set_shader_parameter("breath",.0)
	camera(g)

func start(g,drive):
	cancel_press()
	g.ui.game=self
	sailing=drive
	if drive:
		g.snd.fx("bus_away",-13.,1.)
		exit_time=.0
	else:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	held=false
	hand=""

func slide(g,amount):
	var previous=target
	target=clampf(target+amount,.0,1.)
	if target>previous and age>=next_sound:
		g.snd.fx("slide",-18.,.883+pulled*.312)
		next_sound=age+.764
	if target>.994:choose(g,"me")

func choose(g,which):
	if choice!="":return
	choice=which
	cancel_press()
	if which=="both":
		g.snd.fx("slide",-14.,1.173)
		target=1.
	if which=="shut":
		target=.0
		g.snd.fx("wind",-23.,1.183)
	g.read["husk_wave"]=choice

func input(g,e,key,click):
	if sailing or choice!="":return
	if key==KEY_X:choose(g,"shut");return
	if key==KEY_F:choose(g,"both");return
	if e is InputEventKey and not e.echo and e.keycode in [KEY_A,KEY_LEFT,KEY_ENTER,KEY_E,KEY_SPACE]:
		held=e.pressed
		hand="key" if held else ""
		if held:slide(g,.136)
	if click:
		held=true
		hand="mouse"
		slide(g,.071)
	elif e is InputEventMouseButton and not e.pressed and hand=="mouse":cancel_press()
	if held and hand=="mouse" and e is InputEventMouseMotion:
		slide(g,-e.relative.x/(g.ui.size.x*.466))

func leave(g):
	var land=g.north.land
	land.pieces.CountyLine.show()
	land.supper.parts.SummerFare.show()
	for n in land.destination_labels:n.show()
	land.dog.show()
	land.supper.coach_visible(false)
	frame.hide()
	in_seat=false
	cancel_press()

func step(g,dt):
	age+=dt
	if held:
		slide(g,dt*(.891 if hand=="key" else .43))
	if choice!="":
		exit_time+=dt
		if choice=="shut":ghost.set_shader_parameter("breath",smoothstep(.0,1.4,exit_time))
		var lifted=clampf((exit_time-.297)*1.68,.0,1.)
		if sailing:lifted=1.
		box.rotation.z=lerpf(-.793,.642+.316*sin(age*5.46),lifted)
		mouth.rotation.y=-.061+.058*sin(age*1.732)
	pulled=move_toward(pulled,target,dt*1.817)
	shutter.position.x=S.x-.743*pulled
	if sailing:
		var time=clampf(exit_time/3.42,.0,1.)
		camera(g,4.56*time*time)
		if time>=1.:done(g)
		return
	camera(g)
	if choice!="" and exit_time>=1.83:
		match choice:
			"shut":g.timeline=["陈小满|哎，你呵了口气，她的脸都叫你呵没了。","远然|小满在玻璃上擦了个小圆圈，正好装下奶奶的头。"]+g.timeline
			"me":g.timeline=["远然|奶奶，回吧！","陈小满|你们家的人挥手，怎么都先攥一下拳头。"]+g.timeline
			"both":g.timeline=["远然|我俩一块儿使劲，窗子哗啦一下就开了。","陈小满|奶奶！","远然|我也喊了一声。她在那头朝左挥两下，又朝右挥两下。"]+g.timeline
		done(g)

func done(g):
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func draw(u):
	if sailing or choice!="":return
	var c=Color("efdbb6")
	var r=u.size
	u.draw_texture_rect(u.grad,Rect2(0,r.y-144,r.x,145.),false)
	var d=u.press
	d.print_ink(u,"陈小满    你往左推，那个把儿有点涩。",Vector2(.5*r.x,r.y-79),27 if u.large else 24,c,d.hand,1,4,r.x*.89)
	d.print_ink(u,"向左拖动或按住 E    F  一块儿推    X  隔着玻璃招手",Vector2(.5*r.x,r.y-34),22 if u.large else 20,Color("e1e3c8"),d.hand,1,2,r.x*.86)
	if pulled<.51:
		var z=grip+Vector2(-29+sin(age*4.)*5.,.0)
		u.draw_polyline(PackedVector2Array([z,z-Vector2(41,-1),z-Vector2(27,-8),z-Vector2(41,-1),z-Vector2(28,8)]),c,2.14,true)
