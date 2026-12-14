extends SceneTree
# Render the runtime mesh from three orthographic angles, independently of story lighting.
func _initialize():
	call_deferred("run")

func run():
	var world=preload("res://scripts/world/winter.gd").new()
	world.kit("Classroom06")
	root.add_child(world)
	var cam=Camera3D.new()
	world.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect=Camera3D.KEEP_HEIGHT
	cam.size=1.92
	cam.position=Vector3(0,.858,4)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("978c84")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f7eeef")
	env.ambient_light_energy=.55
	cam.environment=env
	cam.current=true
	var sun=world.sun
	world.add_child(sun)
	sun.rotation_degrees=Vector3(-38,-29,0)
	sun.light_energy=.57
	sun.light_color=Color("fff2e4")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=9.
	var fill=DirectionalLight3D.new()
	world.add_child(fill)
	fill.rotation_degrees=Vector3(-32,157,0)
	fill.light_color=Color("dce4ff")
	fill.light_energy=.42
	for i in 3:
		var girl=preload("res://scripts/actors/xiaoman.gd").new()
		world.add_child(girl)
		girl.make(world)
		girl.following=false
		girl.hold_item=""
		girl.stand(true)
		girl.position.x=(i-1)*.91
		girl.rotation.y=[0.,-PI*.5,PI][i]
		if girl.rig:girl.rig.update(girl,1.)
		girl.set_process(false)
		if not girl.rig:
			girl.head.rotation.x=.16
			girl.eyes.scale.y=.91
	for frame in 14: await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.test"))
	root.get_texture().get_image().save_png("res://.test/turn.png")
	cam.size=.63
	cam.position=Vector3(-.91,1.475,4)
	for frame in 4: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/face.png")
	quit()
