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
	tap(g,KEY_E)
	for i in 63:await RenderingServer.frame_post_draw
	assert(not g.ui.title and g.phase=="stop")
	capture("county_arrival")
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
