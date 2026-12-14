extends SceneTree
var g
func _initialize():call_deferred("run")
func snap(name,frames=13):
	for i in frames:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
	print("FRAME ",name)
func view(name,at,look,fov=60.):
	g.place(at+g.park.CENTER,look+g.park.CENTER)
	g.eye.fov=fov
	await snap(name)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.locked=true
	g.stage_scene("pavilion_day")
	g.ui.date_time=0.
	await snap("pavilion",41)
	await view("after_school",Vector3(-2.632,0,8.83),Vector3(.057,1.538,.42))
	await view("soda_stand",Vector3(1.945,0,2.504),Vector3(5.513,1.62,4.18))
	g.cue("counter")
	await snap("bottles")
	await view("long_bench",Vector3(.386,0,1.388),Vector3(-.418,1.344,-2.241),61.)
	g.cue("bench")
	await snap("shade",28)
	g.cue("lid_view")
	await snap("soda_pop")
	g.cue("flick")
	g.park.lids.lever=.55
	await snap("flick")
	g.ui.game=null
	g.park.lids.mode=""
	await view("track",Vector3(-4.692,0,.198),Vector3(-9.45,1.554,-9.817),66.)
	g.stage_scene("seek_day")
	g.ui.date_time=0.
	await snap("night_reading",39)
	g.cue("cassette")
	await snap("old_tape")
	g.park.swap(g,1,false)
	await view("child",Vector3(-2.38,0,-4.062),Vector3(-3.945,.954,-7.234))
	g.cue("child_bag")
	await snap("satchel")
	g.park.swap(g,0,false)
	await view("missing",Vector3(-2.38,0,-4.062),Vector3(-3.945,.954,-7.234))
	g.cue("listen_line")
	g.cue("reply")
	await snap("answer")
	g.ui.game=null
	print("PARK_PASS")
	await g.shutdown()
