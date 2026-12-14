extends SceneTree
var g
var q
func _initialize():call_deferred("run")
func snap(id,n=12):
	for i in n:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("NIGHT_VIEW ",id)
func shot(id,at,look,fov=61.):
	g.place(q.HERE+at,q.HERE+look)
	g.eye.fov=fov
	g.focusing=true
	for i in 18:q.walk(g,.017)
	g.ui.date_time=0.
	g.ui.dot=false
	g.ui.bike_talk=0.
	q.reflect(g,true)
	await snap(id)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.locked=true
	q=preload("res://scripts/chapters/night_study.gd").new()
	q.enter(g,"bags")
	g.phase="bags"
	await snap("evening",30)
	await shot("senior_view",Vector3(-.126,0,6.917),Vector3(.0,1.219,-10.224),66.)
	await shot("senior_desk",Vector3(-.327,-.121,-7.34),Vector3(.09,1.623,-10.436),64.)
	await shot("senior_pack",Vector3(-.033,-.163,-9.922),q.TABLE,40.)
	await shot("thermos",Vector3(.432,-.243,3.597),Vector3(-1.541,1.123,2.46),57.)
	await shot("reader",Vector3(-.253,-.122,7.367),q.READ,63.)
	await shot("home",Vector3(-.081,-.042,1.358),Vector3(-11.71,1.374,-6.811),62.)
	q.enter(g,"walkout")
	g.phase="walkout"
	await shot("repeat",Vector3(.04,0,-8.21),Vector3(-.031,1.34,9.628),67.)
	await shot("three",Vector3(-1.365,0,1.768),Vector3(2.06,1.663,-.213),63.)
	await shot("visitors",Vector3(.682,-.131,.12),Vector3(3.24,1.381,.73),66.)
	await shot("quiet",Vector3(-.14,0,.261),Vector3(-.233,1.481,8.942),64.)
	print("EVENING_OK")
	await g.shutdown()
