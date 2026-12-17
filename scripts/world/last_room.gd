extends RefCounted
# The same two sets of bearings in September and at the end of June.
const HERE=Vector3(-3.054,1.088,-4.8)
const THEN=Vector3(150,0,0)
const MOTORS=[Vector3(-1.23,3.017,0.),Vector3(1.23,3.017,0.)]
const TARGETS={
	"fall_switch":[HERE,"拧电扇旋钮","黑板左下角，白盒子上有个黑旋钮。",1.58],
	"last_switch":[HERE+THEN,"再拧一下电扇","黑板左下角，白盒子还钉在原处。",1.58]}
const NEXT={3:2,2:0,0:3}
const SPEED={0:0.,2:2.71,3:4.32}
var screws=[]
var rotors=[]
var present=false
var setting=0
var speed=.0
var direction=.0
var motor
var turn=.0

func install(g,street,ruins):
	var w=g.room
	var room=w.pivot(Vector3(50,0,0),ruins)
	for model in ["FamilyHousing","WireStaves","SchoolPoplars","ShadeOutside","CopperLeaves","LastBranch"]:
		var tree=w.module(model,Vector3.ZERO,room)
		if model=="FamilyHousing":tree.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif model in ["ShadeOutside","CopperLeaves","LastBranch"]:
			tree.material_override=w.enamel.duplicate()
			tree.material_override.set_shader_parameter("breeze",.56)
			tree.material_override.set_shader_parameter("leaf_tint",Vector3(.93,1.06,.82))
	for p in MOTORS:
		w.module("FanStem",Vector3(p.x,.028,p.z),room)
		rotors.append(w.module("Fan",p,room,Vector3(0,.54*p.x,0)))
	var plate=street.find_child("WallPlate",true,false)
	var knob=street.find_child("Bakelite",true,false)
	plate.reparent(room,false)
	knob.reparent(room,false)
	plate.position=HERE
	knob.position=HERE
	var first=plate.duplicate()
	var first_knob=knob.duplicate()
	w.add_child(first)
	w.add_child(first_knob)
	screws=[first_knob,knob]
	for scene in [w,room]:
		var base=w.pivot(HERE,scene)
		# A short board under the Bakelite case. On each visit the same
		# two screws reach from the plywood through to the classroom wall.
		w.box(0,0,-.071,.163,.188,.142,"7b6449",base)
		for i in 3:
			var a=[1.74,.0,-1.74][i]
			var t=w.ink(["关","二","三"][i],-sin(a)*.055,cos(a)*.056,.037,.014,"443421",0,0,base)
			t.shaded=false

func enter(g,id):
	present=id=="lastdesk"
	var school=id=="newmate"
	setting=g.read.get("fan_june" if present else "fan_autumn",0 if present else 3)
	if not setting in NEXT or (not present and not school):setting=0
	speed=SPEED[setting]
	if school:g.room.fan_setting=speed
	direction=angle()
	screws[int(present)].rotation.z=direction
	turn=0.
	if motor:motor.stop()

func angle():
	return {0:1.74,2:0.,3:-1.74}[setting]

func action():
	return {3:"把吊扇拧到二挡",2:"关掉吊扇",0:"试一试吊扇"}[setting]

func use(g):
	var key="fan_june" if present else "fan_autumn"
	var first=not g.read.has(key)
	setting=NEXT[setting]
	g.read[key]=setting
	if not present:g.room.fan_setting=SPEED[setting]
	g.snd.fx("flick",-11,1.09 if setting else .807,screws[int(present)].global_position)
	if present and setting==2:g.read.fan_quiet=true
	if first and not present:
		g.read.fan_tip=true
		g.ui.remember("王杰","就搁二挡。三挡转一圈，磕一下。")
		g.ui.bike_speaker="王杰"
		g.ui.pedal_text="就搁二挡。三挡转一圈，磕一下。"
		g.ui.bike_talk=4.3
	g.saves.remember_walk(g)
	g.update_target()

func step(g,dt):
	if g.west.active or g.phase not in ["newmate","looseleaf","blink","lastdesk","lastglass"]:
		if motor and motor.playing:motor.stop()
		return
	var p=MOTORS[0]+(THEN if present else Vector3.ZERO)
	direction=move_toward(direction,angle(),dt*10.)
	screws[int(present)].rotation.z=direction
	if present:
		speed=move_toward(speed,SPEED[setting],dt*1.85)
		for i in rotors.size():rotors[i].rotate_y(speed*dt*(1.+i*.09))
	else:speed=g.room.fan_speed
	if speed<.13:
		if motor and motor.playing:motor.stop()
		return
	turn+=speed*dt
	if turn>=TAU:
		turn-=TAU
		if speed>3.37:g.snd.fx("bearing",-16.,1.,p)
	if not g.snd.audible:return
	if not motor:
		motor=AudioStreamPlayer3D.new()
		g.snd.add_child(motor)
		motor.unit_size=3.7
		motor.max_distance=13.
		motor.stream=g.snd.bank.fan_spin
	motor.global_position=p
	motor.pitch_scale=.63+.091*speed
	motor.volume_db=-43.+speed*4.05
	if not motor.playing:motor.play()
