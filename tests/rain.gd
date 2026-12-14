extends SceneTree
var g
func _initialize():call_deferred("run")
func shot(id,frames=12):
	for i in frames:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("WEST_FRAME ",id)
func view(id,at,look,angle=62.):
	g.place(at+g.west.CENTER,look+g.west.CENTER)
	g.eye.fov=angle
	g.west.local_light(g)
	g.west.reflect(g,true)
	await shot(id)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.go_west(0)
	g.ui.date_time=0.
	g.ui.journal_tip=0.
	g.ui.hint_time=0.
	g.ui.dot=false
	g.locked=true
	await shot("west",45)
	await view("rain",Vector3(-3.489,-.412,8.082),Vector3(-.22,1.14,-2.049),66.)
	await view("return_gate",Vector3(1.228,0,1.457),Vector3(-.333,1.4,10.23))
	await view("hall",Vector3(-12.629,0,.946),Vector3(7.,1.93,-.933))
	await view("water",Vector3(-6.022,0,9.328),Vector3(-11.527,1.18,4.771))
	await view("rally",Vector3(9.348,0,9.676),Vector3(10.772,1.128,6.1))
	await view("stacks",Vector3(-10.67,0,-2.753),Vector3(-11.776,1.19,-6.922),69.)
	await view("loan",Vector3(-10.862,0,-5.927),Vector3(-10.876,.88,-6.771),45.)
	await view("radio",Vector3(-.688,0,-2.912),Vector3(-.031,1.163,-6.731),67.)
	await view("board_mix",Vector3(.09,0,-6.093),Vector3(-.056,.906,-6.847),43.)
	await view("lab",Vector3(10.793,0,-2.773),Vector3(10.8,1.282,-6.816))
	await view("enlarger",Vector3(11.874,0,-5.12),Vector3(10.83,1.063,-6.909),53.)
	g.read.west_mix="empty"
	g.west.paint(g)
	g.west.held_for=5.
	g.west.whisper=true
	await view("reflection",Vector3(-1.389,0,8.29),Vector3(-1.,-.68,1.489),59.)
	print("WEST_CAMERA_OK")
	await g.shutdown()
