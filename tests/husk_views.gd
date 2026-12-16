extends SceneTree
const Land=preload("res://scripts/world/village.gd")
var g
var track
func _initialize():call_deferred("run")
func shot(label,p,look,fov=57.,age=.08):
	track.daylight(g,age)
	g.place(track.P+p-Vector3.UP*1.58,track.P+look)
	g.eye.fov=fov
	for i in 6:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/husk_"+label+".png")
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.hide()
	g.ui.title=false
	g.locked=true
	track=g.north.land
	track.enter(g,"homebus")
	g.girl.hide()
	var s=track.supper
	await shot("low",Vector3(-.209,1.244,-5.168),Vector3(-3.978,1.827,13.334),17.,.84)
	await shot("over",Vector3(-5.712,1.501,-6.866),Vector3(-3.338,.957,-7.721),55.,.838)
	await shot("seed",Vector3(-3.571,1.542,-7.309),s.CENTRE+Vector3(.0,.0,.08),53.,.838)
	await shot("tin",Vector3(-3.961,1.282,-8.335),s.HEARTH,47.,.838)
	await shot("bus",Vector3(-.023,1.528,11.745),Vector3(-2.722,1.112,14.541),59.,.838)
	await shot("front",Vector3(-5.862,1.482,-4.713),Vector3(-7.406,1.241,-9.341),66.,.838)
	await shot("bridge",Vector3(.079,1.63,2.631),Vector3(-.083,1.227,9.852),57.,.88)
	track.leave(g)
	print("HUSK_VIEWS_OK")
	await g.shutdown()
