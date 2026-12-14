extends RefCounted
# Joint targets use metres, +Z forward, relative to the chair / actor.
var skeleton: Skeleton3D
var skin: MeshInstance3D
var ids := {}
var rest := {}
var jaw: int
var lids: int
var yaw := 0.
var pitch := 0.
var speech := 0.
var wrist := Vector3.ZERO
var awake := 0.

func bind(actor,model,body_name: String) -> bool:
	skeleton = model.find_child("Skeleton3D",true,false)
	skin = model.find_child(body_name,true,false)
	if not skeleton or not skin:
		model.free()
		return false
	for i in skeleton.get_bone_count():
		var key = skeleton.get_bone_name(i)
		ids[key] = i
		rest[key] = skeleton.get_bone_global_rest(i)
	jaw = skin.find_blend_shape_by_name("Speech")
	lids = skin.find_blend_shape_by_name("Lids")
	var required = ["Neck","Head","Spine","Spine2"]
	for side in ["Left","Right"]:
		for joint in ["UpLeg","Leg","Foot","Arm","ForeArm","Hand","HandMiddle1"]:
			required.append(side+joint)
	if not ids.has_all(required) or jaw < 0 or (body_name=="Xiaoman" and lids<0):
		model.free()
		return false
	var mat = skin.mesh.surface_get_material(0)
	mat.metallic = 0.
	mat.metallic_specular = .13
	mat.roughness_texture = null
	mat.roughness = .83
	mat.normal_scale = .43
	mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	skin.custom_aabb = AABB(Vector3(-.55,-.15,-.3),Vector3(1.1,2.45,1.25))
	actor.add_child(model)
	actor.model = model
	return true

# Convert the target orientation from character space to the animated parent's space.
func orient(key: String, delta: Basis):
	var i: int = ids[key]
	var parent = skeleton.get_bone_parent(i)
	var base = skeleton.get_bone_global_pose(parent).basis
	var rotation = base.inverse() * delta * rest[key].basis
	skeleton.set_bone_pose_rotation(i,rotation.orthonormalized().get_rotation_quaternion())

func set_stance(actor):
	skeleton.reset_bone_poses()
	actor.model.position = Vector3(0,-.4114,.016) if actor.seated else Vector3.ZERO
	yaw = 0.
	pitch = .06
	wrist = Vector3.ZERO
	awake = 0.
	if actor.seated:
		for s in ["Left","Right"]:
			orient(s+"UpLeg",Basis(Vector3.RIGHT,-1.57))
			orient(s+"Leg",Basis.IDENTITY)
			orient(s+"Foot",Basis.IDENTITY)

func aim(start: String, end: String, direction: Vector3):
	var axis: Vector3 = rest[end].origin-rest[start].origin
	orient(start,Basis(Quaternion(axis.normalized(),direction.normalized())))

func palm_space(axis: Vector3, normal: Vector3) -> Basis:
	var z = axis.normalized()
	var x = normal.cross(z).normalized()
	return Basis(x,z.cross(x),z)

func reach(side: String, sign_x: float, target: Vector3, fingers: Vector3, facing := Vector3.DOWN):
	var upper = side+"Arm"
	var lower = side+"ForeArm"
	var hand = side+"Hand"
	var shoulder: Vector3 = skeleton.get_bone_global_pose(ids[upper]).origin
	var a: float = rest[upper].origin.distance_to(rest[lower].origin)
	var b: float = rest[lower].origin.distance_to(rest[hand].origin)
	var dir = (target-shoulder).normalized()
	var length = clampf(target.distance_to(shoulder),absf(a-b)+.001,a+b-.002)
	var d = (a*a-b*b+length*length)/(2.*length)
	var pole = Vector3(sign_x,-.51,-.22).slide(dir).normalized()
	var elbow = dir*d + pole*sqrt(maxf(0.,a*a-d*d))
	aim(upper,lower,elbow)
	aim(lower,hand,dir*length-elbow)
	var middle: Vector3 = rest[side+"HandMiddle1"].origin - rest[hand].origin
	var palm = palm_space(middle,Vector3(-sign_x,-.4,0))
	orient(hand,palm_space(fingers,facing)*palm.inverse())
