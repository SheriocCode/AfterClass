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
	root.get_texture().get_image().save_png("res://.test/north_"+label+".png")
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.hide()
	g.ui.title=false
	g.locked=true
	track=Land.new()
	track.enter(g,"village")
	await shot("here",Vector3(.738,1.58,14.871),Vector3(-1.46,1.227,7.243),66.)
	g.girl.hide()
	await shot("shop",Vector3(.78,1.58,9.114),Vector3(7.781,1.46,12.423),63.)
	await shot("bridge",Vector3(-.489,1.68,8.871),Vector3(.035,1.67,1.165),52.)
	await shot("river",Vector3(-.183,1.58,5.381),Vector3(6.848,.047,4.38),58.)
	await shot("fish",Vector3(4.91,1.16,6.816),track.FISH,46.)
	await shot("lane",Vector3(.77,1.58,1.202),Vector3(-.768,1.318,-4.856),64.)
	await shot("door",Vector3(1.435,1.58,-4.496),Vector3(-2.216,1.423,-5.496),57.)
	track.hinge(1.)
	await shot("open",Vector3(-.48,1.54,-5.367),Vector3(-6.463,1.284,-5.412),57.)
	await shot("huang",Vector3(-4.217,.919,-4.984),track.dog.position+Vector3.UP*.53,44.)
	await shot("house",Vector3(-5.134,1.58,-1.568),Vector3(-8.386,1.773,-9.937),63.,.252)
	await shot("garden",Vector3(-5.43,1.39,-5.704),Vector3(-11.,1.211,-5.328),63.,.225)
	await shot("flowers",Vector3(-7.828,1.381,-6.097),Vector3(-11.74,1.127,-5.385),58.,.252)
	await shot("track",Vector3(-.333,1.58,-11.641),Vector3(.133,3.166,-18.709),65.,.531)
	await shot("top",Vector3(.332,11.413,-39.668),Vector3(-1.,12.184,-48.109),59.,.723)
	await shot("summer",Vector3(5.837,11.47,-41.96),Vector3(-2.674,2.86,-2.744),64.,.736)
	await shot("hill",Vector3(-1.379,11.513,-40.899),Vector3(.31,3.796,9.71),47.,.952)
	track.leave(g)
	print("VILLAGE_VIEWS_OK")
	g.score.stop()
	quit()
