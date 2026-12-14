extends SceneTree
var g
func _initialize():
	call_deferred("run")
func shot(name):
	g.ui.dot=false
	g.ui.date_time=0.
	g.ui.hint_time=0.
	for i in 18: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
	print("FRAME ",name," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.locked=true
	g.term.scene(g,"ride")
	g.place(Vector3(103.08,0,.689),Vector3(103.,1.31,-1.56))
	await shot("cart")
	g.stage_scene("downhill_day")
	var sat=g.saturday
	g.ui.bike_help=0.
	sat.pace=3.76
	sat.travelled=6.2
	sat.position_rider(g,1.)
	await shot("downhill")
	sat.travelled=29.
	sat.position_rider(g,1.)
	await shot("leaves")
	sat.travelled=39.45
	sat.pitch=-.09
	sat.position_rider(g,1.)
	await shot("tower")
	sat.exit_road(g)
	g.stage_scene("palace_day")
	g.place(Vector3(220.114,0,-18.609),Vector3(220,2.903,-26.663))
	await shot("palace")
	g.place(Vector3(217.314,0,-23.945),g.spots["palace"][0])
	g.eye.fov=47.
	await shot("noticeboard")
	g.stage_scene("enter_lesson_day")
	g.place(Vector3(220.47,0,-27.913),Vector3(219.192,1.496,-32.447))
	await shot("lesson")
	g.place(Vector3(222.376,0,-28.694),Vector3(224.322,1.422,-30.63))
	await shot("newspaper")
	g.place(Vector3(218.049,0,-31.34),Vector3(219.224,1.18,-32.347))
	g.eye.fov=48.
	await shot("studio")
	g.read["drawing_pose"]=true
	sat.sketch.begin(g)
	sat.sketch.suggest(true)
	sat.sketch.sign_page(g)
	g.ui.sketching=false
	await shot("drawing")
	sat.sketch.pixels.fill(Color.TRANSPARENT)
	sat.sketch.suggest(false)
	sat.sketch.sign_page(g)
	await shot("cycle_art")
	g.stage_scene("back_foyer_day")
	g.place(Vector3(221.813,0,-22.716),Vector3(222.628,1.053,-25.03))
	await shot("racks")
	g.stage_scene("uphill_day")
	sat.travelled=21.
	sat.pace=3.4
	sat.position_rider(g,1.)
	g.ui.bike_help=0.
	sat.line(g,"赵小满","这都过了两个理发店了。")
	await shot("uphill")
	print("SATURDAY_PHOTOS_OK")
	await g.shutdown()
