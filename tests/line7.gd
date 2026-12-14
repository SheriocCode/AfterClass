extends SceneTree
var g
func _initialize():
	call_deferred("run")
func shot(name):
	for i in 19: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
	print("FRAME ",name)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.locked=true
	g.last_bus.install(g)
	g.ui.resume_label=""
	await shot("first")
	g.ui.title=false
	g.ui.dot=false
	await shot("seats")
	g.place(Vector3(101.46,.554,3.761),g.spots.stop[0])
	g.eye.fov=48.
	await shot("stopbutton")
	g.place(Vector3(101.191,.554,3.912),Vector3(97.861,1.273,-1.14))
	await shot("moonglass")
	g.place(Vector3(99.43,0,.286),Vector3(100.69,1.48,3.44))
	await shot("outside7")
	g.place(Vector3(92.317,0,-.626),Vector3(98.411,1.139,3.65))
	await shot("last7")
	g.place(Vector3(100.61,.554,3.778),Vector3(103.51,1.513,3.88))
	await shot("rearseat")
	print("INTRO_OK")
	await g.shutdown()
