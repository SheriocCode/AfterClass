extends SceneTree
var g
func _initialize():call_deferred("run")
func shot(name,n=23):
	g.ui.date_time=0.
	g.ui.hint_time=0.
	for i in n: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
	print("SHOT ",name)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.ui.title=false
	g.ui.dot=false
	g.testing=true
	g.report.enter(g)
	g.locked=true
	await shot("staff")
	g.place(Vector3(260.23,0,.42),Vector3(258.721,.995,-1.46))
	g.eye.fov=53.
	await shot("reportdesk")
	g.report.event(g,"show_slip")
	await shot("slip0")
	g.report.event(g,"name_missing")
	await shot("noname")
	g.report.event(g,"pocket")
	await shot("call")
	g.report.dial(g)
	g.report.controls(g,null,KEY_0,false)
	g.report.controls(g,null,KEY_3,false)
	await shot("dial")
	g.ui.dial=false
	g.report.event(g,"hang_up")
	g.report.event(g,"signed")
	g.report.event(g,"rewrite")
	g.ui.caption="这儿得签您自己的名。您把孩子名字写上了。"
	g.ui.who="班主任"
	await shot("signed")
	print("SLIP_OK")
	await g.shutdown()
