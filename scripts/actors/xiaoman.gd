extends "res://scripts/actors/person.gd"
# The Blender scene is editable. GLB is loaded directly so Play.cmd works
# before the first editor import and without a local installation of Blender.
var detailed=false
var turn_back=.0
var pen_lift=.0
var stride=0.
var steps=0.
var model
var hold_item = "book"
var rig
var portfolio
var contact

func carry(on):
	if portfolio: portfolio.visible=on

func update_contact():
	if contact:
		contact.position=global_position+Vector3.UP*.85
		contact.set_deferred("disabled",seated or not is_visible_in_tree())

func make(r,dad=false):
	contact=r.solid(0,.85,0,.391,1.7,.372)
	contact.disabled=true
	visibility_changed.connect(update_contact)
	var args=OS.get_cmdline_user_args()
	if not args.has("--classic") and not args.has("--legacy") and FileAccess.file_exists("res://assets/actors/Xiaoman06.glb"):
		rig=preload("res://scripts/actors/xiaoman_rig.gd").new()
		if rig.attach(self,r):
			detailed=true
			portfolio=r.module("Portfolio",Vector3(-.013,1.108,.181),self,Vector3(-.048,-.041,-.097))
			portfolio.hide()
			stand(false)
			print("XIAOMAN_RIG_OK bones=",rig.skeleton.get_bone_count())
			return
		rig=null
		push_warning("Xiaoman rig unavailable, loading legacy mesh")
	if not "--classic" in OS.get_cmdline_user_args() and load_model():
		detailed=true
		stand(false)
		print("XIAOMAN_GLTF_OK")
	else:
		super.make(r,dad)

func load_model():
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	if doc.append_from_file("res://assets/actors/Xiaoman.glb",state)!=OK: return false
	model=doc.generate_scene(state)
	if not model: return false
	add_child(model)
	finish_surfaces()
	chest=model.find_child("Breath",true,false)
	head=model.find_child("HeadAim",true,false)
	eyes=model.find_child("Blink",true,false)
	mouth=model.find_child("Speech",true,false)
	legs=model.find_child("Seated",true,false)
	standing=model.find_child("Standing",true,false)
	for part in [chest,head,eyes,mouth,legs,standing]:
		if part==null:
			model.queue_free()
			return false
	return true

func stand(on):
	seated=not on
	update_contact()
	if rig:
		seated=not on
		rig.set_stance(self)
		rig.update(self,0.)
		return
	if not detailed:
		super.stand(on)
		return
	seated=not on
	standing.visible=on
	legs.visible=not on
	chest.position.y=.417 if on else 0.

func _process(dt):
	if rig:
		if is_visible_in_tree():
			age+=dt
			rig.update(self,dt)
		return
	if not detailed:
		super._process(dt)
		return
	if not is_visible_in_tree():return
	age+=dt
	chest.position.y=(0. if seated else .417)+sin(age*2.4)*.0026
	var blink=fmod(age,3.91)
	eyes.scale.y=(1.0-.42*glance)*(.075+.925*smoothstep(.035,.103,absf(blink-2.19)))
	mouth.scale.y=1.+(abs(sin(age*12.))*.29 if speaking else 0.)
	var turn=.0
	var pitch=.225
	if following:
		var target=to_local(get_viewport().get_camera_3d().global_position)
		turn=clampf(atan2(target.x,maxf(.32,target.z)),-.9,.9)
		pitch=clampf(-atan2(target.y-(1.179 if seated else 1.60),Vector2(target.x,target.z).length()),-.255,.32)
		var down=smoothstep(.52,.95,sin(age*.87)) if not speaking else 0.
		glance=lerpf(glance,down,1.-exp(-dt*5.))
		turn=lerpf(turn,.03,glance)
		pitch=lerpf(pitch,.33,glance)
	else:
		glance=lerpf(glance,.83,1.-exp(-dt*5.))
	var k=1.-exp(-dt*5.)
	head.rotation.y=lerp_angle(head.rotation.y,turn,k)
	head.rotation.x=lerp_angle(head.rotation.x,pitch+.023*sin(age*2.23),k)
	head.rotation.z=.035*sin(age*1.24) if speaking else -.034


func finish_surfaces():
	var weave=preload("res://shaders/weave.gdshader")
	var cloth={}
	for part in model.find_children("*","MeshInstance3D",true,false):
		for slot in part.mesh.get_surface_count():
			var src=part.mesh.surface_get_material(slot)
			if not src is StandardMaterial3D:continue
			var code=src.resource_name
			if code=="ffffff":
				src.vertex_color_is_srgb=false
				src.roughness=.91
				src.diffuse_mode=BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
			if code not in ["873e40","75373a","303447","bcb7ab","373947","89433e"]:continue
			if not cloth.has(code):
				var mat=ShaderMaterial.new()
				mat.shader=weave
				mat.set_shader_parameter("dye",src.albedo_color)
				mat.set_shader_parameter("wool",code in ["873e40","75373a"])
				cloth[code]=mat
			part.set_surface_override_material(slot,cloth[code])
