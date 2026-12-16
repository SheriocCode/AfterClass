extends SceneTree
const Hill=preload("res://scripts/world/terrace.gd")
var land=Hill.new()
var g

func _initialize():call_deferred("test")
func shot(name,at,focus,deg):
	g.place(Hill.P+at-Vector3.UP*1.58,Hill.P+focus)
	g.eye.fov=deg
	for j in 9:
		land.tick(g,.016)
		await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/october_"+name+".png")==OK)

func test():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.ui.hide()
	g.ui.title=false
	g.locked=true
	land.enter(g)
	g.focusing=true
	await shot("wide",Vector3(.537,Hill.HEIGHT,7.522),Vector3(-3.918,.574,-.224),66.)
	await shot("path",Vector3(.092,1.213,.583),Vector3(-6.319,.564,-1.776),68.)
	await shot("shoots",Vector3(-2.577,1.143,3.263),Vector3(-3.637,.147,1.746),61.)
	await shot("dig",Hill.ROW+Vector3(0.,1.032,.721),Hill.ROW+Vector3(0.,.113,.062),54.)
	land.update_objects({"field_loam":4095})
	await shot("lift",Hill.ROW+Vector3(0.,1.032,.721),Hill.ROW+Vector3(0.,.113,.062),54.)
	await shot("dad",Vector3(-5.363,1.225,-2.391),Vector3(-7.341,.859,-5.519),57.)
	await shot("fire",Hill.ASH+Vector3(.0,.934,.837),Hill.ASH+Vector3(.0,.233,.0),49.)
	await shot("berries",Vector3(4.619,1.113,-1.731),Vector3(4.43,.912,-3.183),52.)
	await shot("goose",Vector3(6.633,.912,1.433),Vector3(7.609,.512,.225),54.)
	await shot("road",Vector3(2.004,1.183,-5.118),Vector3(1.396,.978,-8.315),64.)
	await shot("stalks",Vector3(7.563,1.138,1.699),Vector3(4.753,.966,5.468),64.)
	land.leave(g)
	print("TERRACE_OK ",land.parts.size()," meshes")
	await g.shutdown()
