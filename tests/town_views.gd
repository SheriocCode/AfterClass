extends SceneTree
var lane=preload("res://scripts/world/town_lane.gd").new()
var g

func _initialize():call_deferred("run")

func shot(label,at,look,fov=57.):
	g.place(lane.P+at-Vector3.UP*1.58,lane.P+look)
	g.eye.fov=fov
	for i in 7:
		lane.tick(g,.016)
		await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/town_"+label+".png")==OK)

func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.hide()
	g.ui.title=false
	g.locked=true
	lane.enter(g)
	g.focusing=true
	await shot("lane",Vector3(-13.826,1.58,4.708),Vector3(-6.447,1.611,.274),66.)
	g.girl.hide()
	await shot("front",Vector3(-8.7,1.38,4.119),Vector3(-9.484,1.952,-1.67),67.)
	await shot("press",Vector3(-9.678,1.55,-.541),Vector3(-10.288,1.401,-2.741),56.)
	await shot("bowl",Vector3(-10.37,1.206,-1.638),Vector3(-10.37,1.16,-2.785),61.)
	await shot("tofu",Vector3(-7.709,1.43,-3.423),Vector3(-6.53,.993,-2.692),59.)
	await shot("bun",Vector3(-2.483,1.561,-.481),Vector3(-2.233,1.126,-3.238),64.)
	await shot("rolling",Vector3(-2.553,1.631,-2.248),Vector3(-2.554,.91,-2.808),52.)
	await shot("arch",Vector3(3.346,1.612,5.232),Vector3(7.183,1.553,.141),55.)
	await shot("court",Vector3(6.844,1.55,-.289),Vector3(7.46,1.27,-4.123),66.)
	await shot("cactus",Vector3(8.737,1.521,-1.019),Vector3(9.061,1.164,-2.607),51.)
	await shot("hall",Vector3(6.73,1.535,-4.031),Vector3(6.67,1.443,-6.678),68.)
	await shot("road",Vector3(13.7,1.511,5.12),Vector3(3.862,1.117,1.236),56.)
	lane.leave(g)
	g.score.stop()
	print("TOWN_VIEWS_OK")
	quit()
