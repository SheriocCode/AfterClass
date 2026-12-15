extends SceneTree
const Game=preload("res://scripts/main.gd")
const Shop=preload("res://scripts/world/watch_shop.gd")
var g
var scene=Shop.new()
func _initialize():call_deferred("test")

func shot(label,at,look,fov):
	g.place(Shop.HERE+at,Shop.HERE+look)
	g.eye.fov=fov
	await process_frame
	for k in 5:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	assert(pic.save_png("res://.test/clock_"+label+".png")==OK)

func test():
	root.size=Vector2i(1280,720)
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.room.hide()
	g.term.street.hide()
	g.dad.hide()
	g.girl.hide()
	g.ui.hide()
	g.locked=true
	scene.enter(g)
	await shot("room",Shop.START,Shop.DECK,66.)
	await shot("pair",Vector3(.0,-.208,.146),Vector3(.0,1.316,-1.102),46.)
	await shot("dial",Vector3(.303,-.037,-.124),Shop.DIAL,36.)
	await shot("door",Vector3(.157,.0,.321),Vector3(.435,1.689,2.672),67.)
	await shot("wall",Vector3(1.881,.0,-.386),Vector3(1.16,1.844,-2.506),64.)
	await shot("rack",Vector3(-.553,.0,.246),Vector3(-2.884,1.362,-.141),64.)
	await shot("market",Vector3(-1.215,.0,1.615),Vector3(3.424,1.778,11.467),45.)
	scene.leave(g)
	print("CLOCK_PICS_PASS")
	quit()
