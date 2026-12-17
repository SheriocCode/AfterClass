extends SceneTree
# Exercise the packaged entry scene too. Direct instantiation of main.gd misses
# both the first frame and the return-from-pause loading transition.
func _initialize():call_deferred("run")

func tap(g,k):
	var p=InputEventKey.new()
	p.keycode=k
	p.pressed=true
	g._input(p)

func capture(id):
	assert(root.get_texture().get_image().save_png("res://.test/"+id+".png")==OK)

func run():
	assert("--photos" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless")
	var first=load("res://scenes/main.tscn").instantiate()
	root.add_child(first)
	current_scene=first
	await RenderingServer.frame_post_draw
	assert(first.lettering.text.contains("县中"))
	capture("first_stop")
	for i in 75:await RenderingServer.frame_post_draw
	var g=current_scene
	assert(not is_instance_valid(first) and g.name=="AfterClass" and g.ui.title)
	g.testing=true
	capture("county_title")
	var parked=g.term.street.position
	var seat=g.eye.global_transform
	assert(parked.x<100.)
	tap(g,KEY_E)
	assert(parked.is_equal_approx(g.term.street.position) and seat.is_equal_approx(g.eye.global_transform))
	for i in 63:await RenderingServer.frame_post_draw
	assert(not g.ui.title and g.phase=="stop")
	assert(is_equal_approx(g.term.street.position.x,100.))
	capture("county_arrival")
	g.testing=false
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(paused and g.ui.paused)
	g.testing=true
	tap(g,KEY_ESCAPE)
	assert(not paused and not g.ui.paused)
	tap(g,KEY_ESCAPE)
	for i in 24:await RenderingServer.frame_post_draw
	assert(g.ui.paused)
	capture("county_pause")
	tap(g,KEY_R)
	for i in 90:await RenderingServer.frame_post_draw
	assert(not is_instance_valid(g) and current_scene.name=="AfterClass" and current_scene.ui.title and not paused)
	assert(root.get_child_count()==1)
	print("ARRIVAL_PASS 2")
	await current_scene.shutdown()
