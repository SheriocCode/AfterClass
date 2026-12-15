extends SceneTree
## Standalone asset check. Does not load or modify the story.
const PATH = "res://tools/xiaoman_v03/Xiaoman_Review.glb"
const OUT = "res://tools/xiaoman_v03/"
var subject: Node3D
var camera: Camera3D
var interactive := false

func _initialize():
	call_deferred("run")

func run():
	var state = GLTFState.new()
	var doc = GLTFDocument.new()
	if doc.append_from_file(PATH, state) != OK:
		quit(1)
		return
	var girl = doc.generate_scene(state)
	if not girl:
		quit(1)
		return
	var stage = Node3D.new()
	root.add_child(stage)
	stage.add_child(girl)
	var bounds = AABB()
	var count = 0
	for part in girl.find_children("*", "MeshInstance3D", true, false):
		var box = part.global_transform * part.get_aabb()
		bounds = box if count == 0 else bounds.merge(box)
		for slot in part.mesh.get_surface_count():
			var m = part.mesh.surface_get_material(slot)
			if not (m is StandardMaterial3D and m.albedo_texture):
				push_error("Missing base color")
				quit(1)
				return
			print("texture ", m.albedo_texture.get_size(), " normal ", m.normal_enabled)
			m.metallic = 0.0
			m.metallic_specular = 0.14
			m.roughness_texture = null
			m.roughness = .82
			m.normal_scale = .4
			m.albedo_color = Color("f4f7ff")
			m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		count += 1
	print("XIAOMAN_REVIEW ", bounds, " meshes ", count)
	if count == 0 or abs(bounds.position.y) > .005 or abs(bounds.size.y - 1.70) > .01:
		quit(1)
		return
	if DisplayServer.get_name() == "headless":
		quit()
		return
	var cam = Camera3D.new()
	stage.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 1.86
	cam.position = Vector3(0, .85, 4)
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("827973")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff8f3")
	env.ambient_light_energy = .47
	cam.environment = env
	cam.current = true
	for params in [[-42, -29, .41, "fff3e5"], [-28, 148, .24, "e3edff"]]:
		var light = DirectionalLight3D.new()
		stage.add_child(light)
		light.rotation_degrees = Vector3(params[0], params[1], 0)
		light.light_energy = params[2]
		light.light_color = Color(params[3])
		light.shadow_enabled = false
		light.directional_shadow_max_distance = 8.
	if "--inspect" in OS.get_cmdline_user_args():
		camera = cam
		subject = girl
		root.title = "AfterClass   ·   小满     |     左键旋转    右键平移    滚轮缩放    1 / 2 / 3 三视图    F 面部    R 复位    Esc 退出"
		interactive = true
		root.window_input.connect(_input_event)
		print("XIAOMAN_INSPECT_READY")
		return
	for i in [1, 2]:
		var copy = girl.duplicate()
		stage.add_child(copy)
		copy.position.x = (i - 1) * .91
		copy.rotation.y = -PI * .5 * i
	girl.position.x = -.91
	await shot("turn")
	cam.size = .47
	cam.position = Vector3(-.91, 1.49, 4)
	await shot("portrait")
	quit()

func shot(label):
	for frame in 6:
		await RenderingServer.frame_post_draw
	var err = root.get_texture().get_image().save_png(OUT + label + ".png")
	if err != OK:
		push_error("Could not save " + label)
		quit(1)

func _input_event(event):
	if not interactive:
		return
	if event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			subject.rotation.y += event.relative.x * .009
		if event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			var d = event.relative * camera.size / root.get_visible_rect().size.y
			camera.position += Vector3(-d.x, d.y, 0)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var factor = .85 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/.85
			var size = clampf(camera.size * factor, .19, 2.45)
			var delta = (event.position - root.get_visible_rect().size * .5) / root.get_visible_rect().size.y
			camera.position += Vector3(delta.x, -delta.y, 0) * (camera.size - size)
			camera.size = size
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_ESCAPE: quit()
			KEY_1: subject.rotation.y = 0
			KEY_2: subject.rotation.y = -PI/2
			KEY_3: subject.rotation.y = PI
			KEY_F:
				camera.position = Vector3(0, 1.488, 4)
				camera.size = .49
			KEY_R:
				camera.position = Vector3(0, .85, 4)
				camera.size = 1.86
				subject.rotation.y = 0
