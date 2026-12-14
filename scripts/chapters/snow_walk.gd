extends RefCounted
# In the snow, the pace and distance of the other walker determine the father's stride.
const START=Vector3(31.134,0,.647)
const END_Z=-5.892
const REST_Z=-2.322
const BIKE_X=31.709
const TARGETS={
	"father":[START+Vector3.UP*1.52,"走到爸爸身边","车棚右手边，爸爸在绿车旁等你",2.14],
	"saddle":[Vector3(BIKE_X,.766,REST_Z+.564),"帮爸爸扶车","跟爸爸走到路灯下，看绿车后座",2.09],
	"gate":[Vector3(30.,1.34,-6.83),"把车推出校门","陪爸爸从两根砖柱之间走出去",2.353]
}
const ORDER={"father":"saddle","saddle":"gate"}
const LINES={
	"saddle":["父亲|哎，等会儿。你给我扶下车。","!weld",
	"周远|后座上多了两道焊疤，摸着扎手。","父亲|修车的老吴给了我一块胶皮。我揣了一路，刚捂软了。",
	"!cushion","父亲|你把那头拽过来。使点儿劲。","!tie",
	"周远|他在底下打了个结，让我再摸摸。","周远|爸，我又不坐后座。",
	"!inspect","父亲|我知道。你坐前头。","!again"]
}
var cycle:Node3D
var rims=[]
var foam
var ties=[]
var axle
var bike_collider
var shadow
var shoe=0.
var rolling=false
var moving=false
var walked=0.
var footstep=0.
var tying=false
var pull=0.
var auto_pull=false
var stopped=false
var heading=0.
var turn_time=0.
var links=0.

func build(g):
	var w=g.room
	cycle=w.pivot(Vector3(BIKE_X,0,START.z),w.gate_group)
	w.module("Phoenix",Vector3.ZERO,cycle)
	for z in [-.558,.572]:
		var hub=w.pivot(Vector3(0,.344,z),cycle)
		w.module("Rim",Vector3(0,-.344,0),hub)
		rims.append(hub)
	foam=w.module("Foam",Vector3.ZERO,cycle)
	for id in ["Tuck","Loop"]: ties.append(w.module(id,Vector3.ZERO,cycle))
	axle=w.pivot(Vector3(-.263,1.055,-.339),cycle)
	bike_collider=w.solid(BIKE_X,.547,START.z,.398,1.099,1.661)
	shadow=w.pivot(START,w.gate_group)
	for at in [Vector3(0,.007,0),Vector3(.59,.006,-.027)]:
		var mesh=MeshInstance3D.new()
		mesh.mesh=PlaneMesh.new()
		mesh.material_override=w.shadow_mat
		mesh.position=at
		mesh.scale=Vector3(.78,1.,.51) if at.x==0 else Vector3(.29,1.,1.024)
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadow.add_child(mesh)
	g.spots.merge(TARGETS,true)
	g.story.merge(LINES)
	g.next.merge(ORDER,true)

func at_gate(g):
	g.dad.position=START
	g.dad.rotation.y=-.441
	g.dad.following=true
	g.dad.handle=null
	g.dad.steps=0.
	g.dad.stride=0.
	g.dad.grip=0.
	foam.hide()
	for tie in ties: tie.hide()
	update_contacts(g)
	g.place(Vector3(30.355,0,4.634),Vector3(31.209,1.111,.803))

func update_contacts(g):
	g.dad_collider.position=g.dad.position+Vector3.UP*.9
	shadow.position=g.dad.position
	cycle.position.z=g.dad.position.z
	bike_collider.position.z=cycle.position.z

func start(g,again):
	rolling=true
	moving=true
	stopped=false
	g.dad.gift.hide()
	g.dad.offering=false
	g.dad.following=false
	g.dad.handle=axle
	heading=g.dad.rotation.y
	turn_time=.91 if again else 0.
	g.snd.fx("paper",-13,.942)
	g.snd.fx("ring",-22,.571,cycle.position)
	g.ui.tip("车轮压过雪地，咯吱，咯吱。",2.6)

func walk(g,dt):
	if not rolling: return
	var dad=g.dad
	var advance=0.
	if moving and not stopped:
		turn_time=minf(1.,turn_time+dt*1.59)
		dad.rotation.y=lerp_angle(heading,-PI,smoothstep(0.,1.,turn_time))
		var end=REST_Z if g.phase=="saddle" else END_Z
		var close=clampf((3.341-g.player.position.z+dad.position.z)*.625,0.,1.)
		if absf(g.player.position.x-30.789)>2.94: close=0.
		var left=maxf(0.,dad.position.z-end)
		advance=minf(left,1.246*dt*close*smoothstep(.54,1.,turn_time)*clampf(left*2.577,.357,1.))
		dad.position.z-=advance
		walked+=advance
		footstep+=advance
		links+=advance
		if footstep>.562:
			footstep-=.562
			g.snd.fx("snowstep",-16,.91,dad.position)
		if links>.891:
			links-=.891
			g.snd.fx("tick",-19,.74,axle.global_position)
		if left<.003:
			stopped=true
			moving=false
			g.snd.fx("brake",-25,.493,axle.global_position)
		for wheel in rims: wheel.rotation.x=-walked/.344
		cycle.rotation.z=.009*sin(walked*5.56)
		update_contacts(g)
	dad.steps=walked*PI/.562
	dad.stride=move_toward(dad.stride,minf(1.,advance*51.),dt*5.65)
	dad.grip=smoothstep(.57,1.,turn_time)
	if stopped:
		dad.following=true
		dad.rotation.y=lerp_angle(dad.rotation.y,-PI+.35,1.-exp(-dt*3.))

func event(g,cmd):
	match cmd:
		"weld":
			rolling=false
			g.dad.stride=0.
			g.hold_view(Vector3(31.143,0,-1.176),cycle.position+Vector3(0,.766,.519),35.)
			g.snd.fx("tin",-14,.846)
		"cushion":
			foam.show()
			g.snd.fx("paper",-12,.78)
		"tie":
			tying=true
			g.ui.hands=true
			g.ui.touch_time=0.
			g.ui.touch_line="向左拖动鼠标  或  按住 A  把绑带拉紧      E  自动系好"
			pull=0.
			auto_pull=false
			g.ui.dot=false
			show_straps()
			return true
		"inspect":
			g.hold_view(Vector3(30.394,0,-1.033),g.dad.position+Vector3.UP*1.379,49.)
			g.dad.following=true
			g.dad.rotation.y=-.442
			g.dad.handle=null
		"again":
			g.focusing=false
			g.place(Vector3(30.325,0,-1.295),Vector3(30.524,1.272,-6.537))
			start(g,false)
	return false

func input(ev,key):
	if key in [KEY_E,KEY_SPACE,KEY_ENTER]: auto_pull=true
	if ev is InputEventMouseMotion and (ev.button_mask&MOUSE_BUTTON_MASK_LEFT):
		pull=clampf(pull-ev.relative.x*.0035,0.,1.)

func show_straps():
	for i in 2:
		var tie=ties[i]
		tie.visible=pull>=.5*i
		var t=smoothstep(.5*i,.495+.5*i,pull)
		tie.position=Vector3(.201*(1.-t),.056*sin(t*PI),.03*(1.-t))
		tie.scale.x=.42+.58*t

func bind_seat(g,dt):
	var previous=pull
	if auto_pull or Input.is_physical_key_pressed(KEY_A):
		pull=minf(1.,pull+dt*.633)
	if previous<.5 and pull>=.5: g.snd.fx("tin",-14,.743)
	show_straps()
	if pull>=1.:
		tying=false
		g.snd.fx("slide",-14,.78)
		g.ui.dot=true
		g.ui.hands=false
		g.ui.touch_line=""
		g.advance()
