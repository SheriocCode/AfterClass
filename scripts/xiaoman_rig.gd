extends "res://scripts/actor_rig.gd"
var tin: Node3D
var eye_material := ShaderMaterial.new()

func attach(actor, room) -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://assets/Xiaoman_Actor.glb",state) != OK:
		return false
	var model = doc.generate_scene(state)
	if not model: return false
	if not bind(actor, model, "Xiaoman"):
		return false
	var eye_surface = model.find_child("Eyes",true,false)
	if not eye_surface:
		model.free()
		return false
	eye_material.shader=preload("res://scripts/xiaoman_eyes.gdshader")
	eye_surface.material_override=eye_material
	if room: tin = room.tin
	return true

func update(actor,dt: float):
	var t: float = actor.age
	var k = 1.-exp(-dt*5.)
	var turn = 0.
	var tilt = .12 if actor.seated else .06
	var camera = actor.get_viewport().get_camera_3d()
	if actor.following and camera:
		var at: Vector3 = actor.to_local(camera.global_position)
		var distance = Vector2(at.x,at.z).length()
		var attend = 1.-smoothstep(1.85,3.2,distance) if not actor.speaking else 1.
		if at.z < -.05: attend = 0.
		if actor.hold_item == "tin": attend *= .15
		if not actor.speaking: attend *= 1.-.68*smoothstep(.57,.96,sin(t*.92))
		turn = clampf(atan2(at.x,maxf(.12,at.z)),-.91,.91)*attend
		tilt = lerpf(tilt,clampf(-.29-atan2(at.y-1.16,distance),-.67,.02),attend)
	yaw = lerpf(yaw,turn,k)
	pitch = lerpf(pitch,tilt,k)
	var breath = sin(t*2.24)
	var lean = (.124 if actor.seated else .025)+breath*.012
	orient("Spine",Basis(Vector3.RIGHT,lean*.6))
	orient("Spine2",Basis.from_euler(Vector3(lean,yaw*.16,breath*.008)))
	var nod = .024*sin(t*4.3) if actor.speaking else .012*breath
	orient("Neck",Basis.from_euler(Vector3(pitch*.5,yaw*.55,-.02)))
	orient("Head",Basis.from_euler(Vector3(pitch+nod,yaw,-.04+.012*breath)))
	var syllable = .48+.32*sin(19.*t)+.20*sin(31.*t)
	speech = lerpf(speech,syllable if actor.speaking else 0.,1.-exp(-dt*21.))
	skin.set_blend_shape_value(jaw,speech)
	var blink = 1.-smoothstep(.018,.105,absf(fmod(t,3.71)-1.96))
	awake = lerpf(awake,smoothstep(.02,.49,-pitch),1.-exp(-dt*11.))
	skin.set_blend_shape_value(lids,blink)
	eye_material.set_shader_parameter("aperture",awake*(1.-blink))
	eye_material.set_shader_parameter("gaze",Vector2(yaw*.111,-.018+.034*sin(t*2.1)))
	if not actor.seated:
		for side in ["Right","Left"]:
			var s = 1. if side=="Left" else -1.
			orient(side+"Arm",Basis.from_euler(Vector3(-.12,.0,-s*.216)))
			orient(side+"ForeArm",Basis.from_euler(Vector3(-.19,.0,-s*.26)))
		return
	# Keep wrists on the desk while shoulders shift with the breath.
	var target = Vector3(-.186,.86,.288)
	if actor.hold_item=="book":
		target = Vector3(-.117,.890,.312)
	elif actor.hold_item=="tin" and tin:
		target = actor.to_local(tin.global_position)+Vector3(-.036,.093,-.113)
	wrist = target if wrist==Vector3.ZERO else wrist.lerp(target,1.-exp(-dt*14.))
	var offset: Vector3 = actor.model.position
	reach("Right",-1.,wrist-offset,Vector3(.48,-.037 if actor.hold_item!="" else -.139,1.))
	reach("Left",1.,Vector3(.198,.865,.295)-offset,Vector3(-.32,-.145,1.))
