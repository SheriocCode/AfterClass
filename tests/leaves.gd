extends SceneTree
var g
func _initialize(): call_deferred("run")
func capture(label,frames=8):
	for n in frames: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+label+".png")
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.term.scene(g,"newmate")
	g.ui.date_time=0.
	g.phase="newmate"
	g.pending="looseleaf"
	g.term.autumn.event(g,"drop")
	await capture("bagtug",8)
	while g.locked:await physics_frame
	g.pending="duty"
	g.play_lines("looseleaf")
	while g.locked:await physics_frame
	await capture("firstpaper",29)
	for k in 7:g.use()
	await capture("revised")
	g.term.autumn.event(g,"pass_back")
	g.ui.caption=""
	g.focusing=false
	g.term.scene(g,"girl")
	g.ui.date_time=0.
	g.phase="book"
	g.pending="drawer"
	g.play_lines("book")
	for k in 7:
		if k==1:await capture("turnpage",18)
		while g.locked:await physics_frame
		if k in [0,1,4]:await capture("study"+str(g.notebook.current),19)
		g.use()
	print("LEAVES_OK")
	await g.shutdown()
