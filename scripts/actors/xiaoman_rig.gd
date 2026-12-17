extends "res://scripts/actors/actor_rig.gd"
var tin: Node3D
var receiver: Node3D
var eye_material := ShaderMaterial.new()
var walking=false
var waving_for=.0
var mitten:Node3D

func attach(actor, room) -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://assets/actors/Xiaoman06.glb",state) != OK:
		return false
	var model = doc.generate_scene(state)
	if not model: return false
	if not bind(actor, model, "Xiaoman"):
		return false
	var eye_surface = model.find_child("Eyes",true,false)
	if not eye_surface:
		model.free()
		return false
	eye_material.shader=preload("res://shaders/xiaoman_eyes.gdshader")
	eye_surface.material_override=eye_material
	eye_surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if room: tin = room.tin
	return true

func update(actor,dt: float):
	var t: float = actor.age
	feeling(actor.feeling,dt)
	var unsure=maxf(0.,-mood)
	var k = 1.-exp(-dt*5.)
	var turn = 0.
	var tilt = .12 if actor.seated else .06
	var camera = actor.get_viewport().get_camera_3d()
	if actor.following and camera:
		var at: Vector3 = actor.to_local(camera.global_position)
		var distance = Vector2(at.x,at.z).length()
		var attend = 1.-smoothstep(1.84,3.65,distance) if not actor.speaking else .925
		if at.z < -.05: attend = 0.
		if actor.hold_item == "tin": attend *= .24+.41*smoothstep(.226,.774,sin(t*1.266))
		attend*=1.-.17*unsure
		if not actor.speaking: attend *= 1.-.68*smoothstep(.57,.96,sin(t*.92))
		turn = clampf(atan2(at.x,maxf(.12,at.z)),-.91,.91)*attend
		var eyes_y=1.124 if actor.seated else 1.544
		var angle=-.148-atan2(at.y-eyes_y,maxf(distance,.35))+.065*unsure
		tilt = lerpf(tilt,clampf(angle,-.625,.105),attend)
	if actor.hold_item=="workbooks":
		turn=1.355*actor.turn_back
		tilt=lerpf(.156,-.145,actor.turn_back)
	yaw = lerpf(yaw,turn,k)
	pitch = lerpf(pitch,tilt,k)
	if is_instance_valid(mitten):
		waving_for+=dt
		pitch=lerpf(pitch,-.646,k)
	var breath = sin(t*2.24)
	var lean = (.124 if actor.seated else .025)+breath*.012+.039*unsure
	orient("Spine",Basis(Vector3.RIGHT,lean*.6))
	orient("Spine2",Basis.from_euler(Vector3(lean,yaw*(.29 if actor.hold_item=="workbooks" else .16),breath*.008)))
	var nod = .024*sin(t*4.3) if actor.speaking else .012*breath
	orient("Neck",Basis.from_euler(Vector3(pitch*.5,yaw*.55,-.02)))
	orient("Head",Basis.from_euler(Vector3(pitch+nod,yaw,-.04+.012*breath)))
	var syllable = .48+.32*sin(19.*t)+.20*sin(31.*t)
	speech = lerpf(speech,syllable if actor.speaking else 0.,1.-exp(-dt*21.))
	skin.set_blend_shape_value(jaw,speech)
	var blink = 1.-smoothstep(.018,.105,absf(fmod(t,3.71)-1.96))
	awake = lerpf(awake,(.42+.54*smoothstep(-.124,.232,-pitch))*(1.-.136*unsure),1.-exp(-dt*11.))
	skin.set_blend_shape_value(lids,blink)
	eye_material.set_shader_parameter("aperture",awake*(1.-blink))
	var apart=.073*sin(t*1.238)+.078*smoothstep(.61,.899,sin(t*.877))
	eye_material.set_shader_parameter("gaze",Vector2(yaw*.061+.021*sin(t*2.1)+apart*(.63+unsure),.005+.019*sin(t*1.66)+.046*(1.-awake)+.043*unsure))
	if not actor.seated:
		if actor.stride>.001 or walking:
			walking=actor.stride>.001
			var stride=actor.stride if walking else .0
			for side in ["Left","Right"]:
				var turn_at=actor.steps+(PI if side=="Right" else 0.)
				var swing=cos(turn_at)
				var flex=pow(maxf(0.,sin(turn_at)),1.61)
				orient(side+"UpLeg",Basis(Vector3.RIGHT,(-.341*swing-.215*flex)*stride))
				orient(side+"Leg",Basis(Vector3.RIGHT,(-.314*swing+.368*flex)*stride))
				orient(side+"Foot",Basis(Vector3.RIGHT,(.248*flex-.063*swing)*stride))
			actor.model.position.y=(-.016-.022*pow(cos(actor.steps),2))*stride
		if is_instance_valid(mitten):
			# Keep the right cuff on the wrist as she raises her arm from the yard.
			var f=smoothstep(.129,.824,waving_for)
			var sway_hand=sin(maxf(.0,waving_for-.603)*6.382)
			var goal=Vector3(-.336+f*.07*sway_hand,lerpf(1.106,1.716,f),.172+.168*sin(PI*f))
			var angle=Basis.from_euler(Vector3(.873*(1.-f)+.277,.0,.187-.381*sway_hand*f))
			reach("Right",-1.,goal,angle.y,angle.z)
			var at=skeleton.to_global(skeleton.get_bone_global_pose(ids.RightHand).origin)
			mitten.global_transform=Transform3D(actor.global_basis*angle*Basis.from_scale(Vector3(1.11,1.074,1.313)),at)
			mitten.show()
		elif is_instance_valid(receiver):
			var can=actor.to_local(receiver.to_global(Vector3.UP*.089))-actor.model.position
			reach("Left",1.,can+Vector3(.101,-.101,-.051),Vector3(-.25,.873,.454),Vector3.LEFT)
			reach("Right",-1.,can+Vector3(-.109,-.078,-.073),Vector3(.144,.552,.821),Vector3.RIGHT)
		elif actor.portfolio and actor.portfolio.visible:
			actor.portfolio.position.y=1.119+.004*breath
			actor.portfolio.position.z=.166+lean*.21
			reach("Left",1.,actor.portfolio.transform*Vector3(.152,-.048,.042),Vector3(-.92,.33,-.07),Vector3.FORWARD)
			reach("Right",-1.,actor.portfolio.transform*Vector3(-.149,-.139,.041),Vector3(.98,.31,-.05),Vector3.FORWARD)
		else:
			var ease=.025*sin(t*.81)+.231*cos(actor.steps)*actor.stride
			for side in ["Right","Left"]:
				var s = 1. if side=="Left" else -1.
				orient(side+"Arm",Basis.from_euler(Vector3(-.09+ease*s,.0,-s*.186)))
				orient(side+"ForeArm",Basis.from_euler(Vector3(-.22+ease*s,.0,-s*(.191+ease))))
		return
	# Keep wrists on the desk while shoulders shift with the breath.
	var target = Vector3(-.186,.86,.288)
	if actor.hold_item=="workbooks":
		target=Vector3(-.149,.858+actor.pen_lift,.29)
	elif actor.hold_item=="book":
		target = Vector3(-.117,.890,.312)
	elif actor.hold_item=="tin" and tin:
		target = actor.to_local(tin.global_position)+Vector3(-.044,.073,-.108)
	wrist = target if wrist==Vector3.ZERO else wrist.lerp(target,1.-exp(-dt*14.))
	var offset: Vector3 = actor.model.position
	reach("Right",-1.,wrist-offset,Vector3(.48,-.037 if actor.hold_item!="" else -.139,1.))
	reach("Left",1.,Vector3(.198,.865,.295)-offset,Vector3(-.32,-.145,1.))
