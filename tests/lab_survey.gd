extends SceneTree
const Game=preload("res://scripts/main.gd")
const Lab=preload("res://scripts/world/terminal_room.gd")
const Way=preload("res://scripts/play/two_doors.gd")
var g
var scene=Lab.new()
func _initialize():call_deferred("test")

func shot(label,at,look,fov):
	g.place(Lab.HERE+at,Lab.HERE+look)
	g.eye.fov=fov
	await process_frame
	for k in 5:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	assert(pic.save_png("res://.test/lab_"+label+".png")==OK)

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
	scene.enter(g,false)
	await shot("room",Lab.FRONT,Vector3(.78,1.33,-2.662),66.)
	await shot("window",Vector3(.203,.0,4.155),Vector3(-4.21,1.376,.376),62.)
	await shot("pair",Vector3(1.561,.0,2.313),Lab.SPOT+Lab.GLASS,47.)
	await shot("master",Vector3(.315,.0,-3.241),Lab.DECK,48.)
	await shot("rack",Vector3(.1,.0,3.908),Vector3(1.114,1.422,5.221),65.)
	var p=Lab.SPOT+Lab.GLASS
	var at=p+Vector3(0.,-1.58,.551)
	var to=p-Vector3.UP*.016
	scene.picture.reset("game")
	scene.picture.compose(0,Way.start(0),Way.start(0),0)
	await shot("crt",at,to,35.7)
	scene.picture.compose(1,Way.start(1),Way.start(1),0)
	await shot("morning",at,to,35.7)
	scene.switch(g,"form")
	for i in 53:scene.tick(g,.016667)
	await shot("form",Lab.FRONT,Vector3(-1.01,1.185,-1.146),66.)
	scene.leave(g)
	print("LAB_PICS_PASS")
	quit()
