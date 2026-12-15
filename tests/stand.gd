extends SceneTree
const Grounds=preload("res://scripts/world/sports_day.gd")
var g
var track
func _initialize():call_deferred("run")
func shot(label,p,look,fov=57.,age=0.):
	track.time_of_day(g,age)
	g.place(track.HERE+p-Vector3.UP*1.58,track.HERE+look)
	g.eye.fov=fov
	for i in 12:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+label+".png")
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.hide()
	g.ui.title=false
	g.locked=true
	track=Grounds.new()
	track.enter(g)
	await shot("pe_landing",Vector3(2.685,6.184,3.417),Vector3(-.401,5.915,.19),66.)
	await shot("pe_exit",Vector3(-.356,6.18,1.537),Vector3(-2.124,6.18,4.883),64.)
	await shot("pe_rail",Vector3(.2,6.18,1.636),Vector3(-.84,5.7,.373),58.)
	await shot("pe_kit",Vector3(-4.226,6.018,2.164),Vector3(-4.276,5.091,1.466),47.)
	await shot("pe_tree",Vector3(-4.736,6.18,.563),Vector3(-5.151,7.155,-.882),38.)
	await shot("pe_field",Vector3(0,6.31,.522),Vector3(0.,4.16,-39.),64.)
	await shot("pe_lanes",Vector3(0.,9.21,-19.),Vector3(-6.28,3.,-38.),65.,.15)
	await shot("pe_past",Vector3(15.,8.939,-32.),Vector3(11.,3.,-48.),61.,.452)
	await shot("pe_rails",Vector3(24.,16.584,-78.),Vector3(14.,7.,-102.),66.,.195)
	await shot("pe_works",Vector3(-19.,18.91,-66.),Vector3(-43.,7.,-91.),64.,.418)
	await shot("pe_six",Vector3(-8.,6.34,-52.),Vector3(0.,3.21,-76.),64.,.893)
	print("SPORTS_VIEWS_OK")
	g.score.stop()
	quit()
