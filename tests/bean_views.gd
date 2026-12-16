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
	track=g.north.land
	track.enter(g,"village")
	g.girl.hide()
	await shot("holly",Vector3(-5.943,1.522,-3.393),Vector3(-6.597,1.207,-.32),63.,.283)
	await shot("through",Vector3(-6.296,1.536,-.036),Vector3(-10.974,1.178,1.046),57.,.311)
	await shot("canes",Vector3(-11.044,1.428,.043),Vector3(-4.964,.991,.82),62.,.36)
	for j in 3:
		track.beds.focus(g,j)
		for i in 6:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.test/north_bed"+str(j)+".png")
	await shot("crate",Vector3(-3.894,.889,-3.271),track.beds.BOX,51.,.347)
	await shot("day",Vector3(-8.671,1.421,-2.154),track.beds.BELL,42.,.153)
	track.leave(g)
	print("BEAN_VIEWS_OK")
	g.score.stop()
	quit()
