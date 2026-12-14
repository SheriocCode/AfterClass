extends SceneTree
# A repeatable walkthrough for comparing GPU submissions and checking pose continuity.
var g
var tag="after"
var log_lines=[]
func _initialize():
	call_deferred("begin")

func begin():
	if "--before" in OS.get_cmdline_user_args(): tag="before"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.test"))
	var clock=Time.get_ticks_msec()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.locked=true
	print("START ms ",Time.get_ticks_msec()-clock)
	await inspect("station")
	g.term.scene(g,"ride")
	g.place(Vector3(100.87,0,1.95),Vector3(100.06,1.14,-1.32))
	await inspect("bike")
	g.term.scene(g,"camera")
	g.place(Vector3(102.05,0,1.07),Vector3(102.02,1.27,-.48))
	g.girl.speaking=true
	g.eye.fov=41.
	await inspect("portrait")
	g.term.scene(g,"girl")
	g.eye.fov=66.
	await inspect("room")
	g.place(Vector3(-1.396,0,-.428),Vector3(-2.125,1.091,.524))
	g.eye.fov=49.
	await inspect("desk")
	g.place(Vector3(-2.04,0,-.6),Vector3(-2.10,1.125,.58))
	g.eye.fov=34.
	await inspect("near")
	g.ui.lens.set_shader_parameter("memory",0.)
	g.place(Vector3(-2.02,0,-.23),Vector3(-2.115,1.111,.55))
	g.eye.fov=31.
	await inspect("face")
	g.ui.lens.set_shader_parameter("memory",1.)
	g.girl.speaking=false
	g.eye.fov=66.
	g.place(Vector3(-1.12,0,.95),Vector3(-3.91,1.65,1.75))
	await inspect("window")
	g.place(Vector3(1.32,0,-2.07),Vector3(-.54,1.36,-4.44))
	await inspect("front")
	g.dusk()
	g.room.book.hide()
	g.room.tin.show()
	g.room.tin.position=Vector3(-2.043,.836,.087)
	g.girl.hold_item="tin"
	g.place(Vector3(-1.50,0,-.57),Vector3(-2.07,.932,.277))
	g.eye.fov=43.
	await inspect("tin")
	g.eye.fov=66.
	g.girl.hide()
	g.stage_scene("yard")
	g.place(Vector3(60,0,-1.56),Vector3(60,1.5,4.17))
	g.room.call_names(g.snd)
	g.room.face_cards(g.player.position)
	g.room.tape_light.show()
	await inspect("yard")
	g.stage_scene("cut")
	g.stage_scene("outside")
	g.place(g.snow.START+Vector3(-.52,0,1.36),g.snow.START+Vector3.UP*1.5)
	g.eye.fov=41.
	await inspect("father")
	FileAccess.open("res://.test/bench_"+tag+".json",FileAccess.WRITE).store_string(JSON.stringify(log_lines,"  "))
	print("BENCH_OK ",tag)
	await g.shutdown()

func inspect(view):
	g.ui.date_time=0.
	for j in 32: await RenderingServer.frame_post_draw
	var frames=[]
	for j in 12:
		var start=Time.get_ticks_usec()
		await RenderingServer.frame_post_draw
		frames.append(Time.get_ticks_usec()-start)
	frames.sort()
	var row={"view":view,"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		"calls":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		"objects":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
		"tex_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED),"us":frames[6]}
	print(row)
	log_lines.append(row)
	root.get_texture().get_image().save_png("res://.test/"+tag+"_"+view+".png")
