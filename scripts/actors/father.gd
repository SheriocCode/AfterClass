extends "res://scripts/actors/person.gd"

const FILE = "res://assets/actors/Father06.glb"
var rig
var model
var book
var offering := false
var gift
var gesture := 0.
var glance_at_window := false
var handle:Node3D
var grip=0.
var stride=0.
var steps=0.

func make(room,dad=true):
	is_dad=true
	var args=OS.get_cmdline_user_args()
	if not args.has("--legacy") and not args.has("--classic") and FileAccess.file_exists(FILE):
		var source
		if room.has_meta("father_skin"):
			source=room.get_meta("father_skin").duplicate()
		else:
			var doc=GLTFDocument.new()
			var state=GLTFState.new()
			if doc.append_from_file(FILE,state)==OK:
				source=doc.generate_scene(state)
		rig=preload("res://scripts/actors/actor_rig.gd").new()
		if source and rig.bind(self,source,"Father"):
			if not room.has_meta("father_skin"): room.set_meta("father_skin",source)
			book=room.book
			stand(false)
			print("FATHER_RIG_OK bones=",rig.skeleton.get_bone_count())
			return
		rig=null
	super.make(room,dad)

func stand(on):
	if not rig:
		super.stand(on)
		return
	seated=not on
	rig.set_stance(self)
	if seated:
		model.position.y = .56-rig.rest["LeftUpLeg"].origin.y
	glance_at_window=false
	gesture=0.
	lift=0.
	offering=false

func watch():
	following=true
	lift=.075
	if rig:
		glance_at_window=true
		rig.yaw=-1.12
	else:
		head.rotation.y=-1.22

func _process(dt):
	if not rig:
		super._process(dt)
		return
	if not is_visible_in_tree():return
	age+=dt
	rig.feeling(feeling,dt)
	var turn=0.
	var tilt=.19
	var cam=get_viewport().get_camera_3d()
	if following and cam:
		var target=to_local(cam.global_position)
		turn=clampf(atan2(target.x,maxf(.12,target.z)),-1.17,1.17)
		tilt=clampf(atan2((1.20 if seated else 1.66)-target.y,Vector2(target.x,target.z).length()),-.23,.29)
	if glance_at_window: turn=-1.13
	if lift>.4 and not speaking: tilt=.26
	if offering: tilt=.28
	var speed=1.-exp(-dt*4.5)
	rig.yaw=lerpf(rig.yaw,turn,speed)
	rig.pitch=lerpf(rig.pitch,tilt,speed)
	var breathe=sin(age*2.18)*.013
	var lean=(.13 if seated else .03)+breathe
	rig.orient("Spine",Basis(Vector3.RIGHT,lean*.65))
	rig.orient("Spine2",Basis.from_euler(Vector3(lean,rig.yaw*.24,breathe*.48)))
	rig.orient("Neck",Basis.from_euler(Vector3(rig.pitch*.6,rig.yaw*.59,0.)))
	rig.orient("Head",Basis.from_euler(Vector3(rig.pitch+(.022*sin(age*4.) if speaking else breathe),rig.yaw,.014)))
	rig.speech=lerpf(rig.speech,.48+.34*sin(age*16)+.18*cos(age*21) if speaking else 0.,1.-exp(-dt*20.))
	rig.skin.set_blend_shape_value(rig.jaw,rig.speech)
	if rig.lids>=0:
		var blink=1.-smoothstep(.021,.108,absf(fmod(age,4.791)-2.674))
		rig.skin.set_blend_shape_value(rig.lids,blink)
		rig.skin.material_override.set_shader_parameter("close_eyes",blink)
	if seated:
		rig.reach("Right",-1.,Vector3(-.185,.878,.317)-model.position,Vector3(.55,-.1,1.))
		rig.reach("Left",1.,Vector3(.172,.89,.307)-model.position,Vector3(-.47,-.07,1.))
		return
	gait()
	idle_arms()
	if lift>.4 and book.visible:
		var center=to_local(book.global_position)
		rig.reach("Left",1.,center+Vector3(.128,-.038,.055),Vector3(-1.,.22,0.),Vector3.FORWARD)
		rig.reach("Right",-1.,center+Vector3(-.19,-.095,-.01),Vector3(.8,-.38,.15),Vector3.UP)
	gesture=lerpf(gesture,1. if offering else 0.,speed)
	if gesture>.01 and gift:
		var palm=Vector3(-.278,.913,.152).lerp(Vector3(-.175,1.129,.468),gesture)
		rig.reach("Right",-1.,palm,Vector3(.26,.18,1.),Vector3.UP)
		gift.position=model.position+rig.skeleton.get_bone_global_pose(rig.ids["RightHand"]).origin+Vector3(.025,.067,.092)

func idle_arms():
	for side in ["Left","Right"]:
		var s=1. if side=="Left" else -1.
		var swing=-cos(steps)*stride*s
		rig.aim(side+"Arm",side+"ForeArm",Vector3(.31*s,-1.,.08+.233*swing))
		rig.aim(side+"ForeArm",side+"Hand",Vector3(.025*s,-1.,.24+.301*swing))
	if handle and grip>.001:
		var at=to_local(handle.global_position)+Vector3(-.01,.032,-.079)
		var toward=Vector3(-.341,.91,.164).lerp(at,grip)
		rig.reach("Right",-1.,toward,Vector3(.082,-.376,1.))

func gait():
	# Half a stride per footfall. Extend the knee to land and soften as the heel lifts.
	for side in ["Left","Right"]:
		var u=steps+(PI if side=="Right" else 0.)
		var swing=cos(u)
		var flex=pow(maxf(0.,sin(u)),1.65)
		var thigh=(swing*-.304-.188*flex)*stride
		var shin=(swing*-.281+.412*flex)*stride
		rig.orient(side+"UpLeg",Basis(Vector3.RIGHT,thigh))
		rig.orient(side+"Leg",Basis(Vector3.RIGHT,shin))
		rig.orient(side+"Foot",Basis(Vector3.RIGHT,(.33*flex-.047*swing)*stride))
	model.position.y=(-.017-.022*pow(cos(steps),2))*stride
