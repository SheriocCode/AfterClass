extends SceneTree
# Optional QA-only contact view of live bookmark cameras. Never packaged.
const Book=preload("res://scripts/chapters/timetable.gd")
const FRAME=Vector2i(448,252)
const COLS=5
const SHEET="res://.test/contact_preview.webp"
const Story=preload("res://scripts/main.gd")
func _initialize():
	call_deferred("shoot")

func shoot():
	if DisplayServer.get_name()=="headless" or not "--photos" in OS.get_cmdline_user_args():
		printerr("Requires Godot rendering and -- --photos")
		quit(1)
		return
	root.size=Vector2i(1280,720)
	var ids=Book.PAGES.keys()
	var size=FRAME*Vector2i(COLS,ceili(float(ids.size())/COLS))
	var sheet=Image.create(size.x,size.y,false,Image.FORMAT_RGB8)
	for id in ids:
		var g=Story.new()
		g.preview_save=true
		root.add_child(g)
		g.testing=true
		g.saves.preview(g,id)
		g.ui.hide()
		g.locked=true
		g.ui.fade=0.
		camera(g,id)
		for i in 12:await RenderingServer.frame_post_draw
		var pic=root.get_texture().get_image()
		pic.convert(Image.FORMAT_RGB8)
		var s=pic.get_size()
		var window=Vector2i(16,9)*floori(minf(s.x/16.,s.y/9.))
		if s!=window:pic=pic.get_region(Rect2i((s-window)/2,window))
		pic.resize(FRAME.x,FRAME.y,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(pic,Rect2i(Vector2i.ZERO,FRAME),Vector2i(ids.find(id)%COLS,floori(float(ids.find(id))/COLS))*FRAME)
		print("Exposed ",id)
		g.score.stop()
		g.queue_free()
		await process_frame
	if sheet.save_webp(SHEET,false,.94)!=OK:
		printerr("Cannot write ",SHEET)
		quit(1)
		return
	print("CONTACT_PASS ",ids.size()," ",sheet.get_size())
	quit()

func camera(g,id):
	match id:
		"newmate":
			g.place(Vector3(-.72,.02,-.45),Vector3(-2.11,1.087,.37))
			g.eye.fov=43.
		"blink":
			g.place(Vector3(-2.294,-.241,.505),Vector3(-2.695,.873,.116))
			g.room.sun.light_energy*=.79
			g.eye.fov=38.
		"proof":
			g.place(Vector3(-1.947,-.119,-.346),Vector3(-2.612,.859,.096))
			g.eye.fov=43.
		"rank":
			g.place(Vector3(-1.232,0,3.699),Vector3(.046,1.061,-1.891))
			g.eye.fov=58.
		"palace":
			g.place(Vector3(219.317,0,-18.656),Vector3(219.375,2.632,-25.343))
			g.eye.fov=47.
		"racks":
			g.place(Vector3(221.632,0,-21.965),Vector3(222.949,1.029,-24.335))
			g.eye.fov=45.
		"podium":
			g.place(Vector3(-1.15,0,-1.656),Vector3(-.078,1.379,-4.14))
			g.eye.fov=47.
		"return":
			g.place(g.player.position,g.spots["return"][0])
			g.eye.fov=44.
		"monday":
			g.place(Vector3(-1.154,0,2.36),Vector3(-2.219,.82,1.566))
			g.eye.fov=45.
		"swipe":
			g.place(g.night.HERE+Vector3(-.253,-.122,7.367),g.night.HERE+g.night.READ)
			g.eye.fov=58.
		"walkout":
			g.place(g.night.HERE+Vector3(.682,-.131,.12),g.night.HERE+Vector3(3.24,1.381,.73))
			g.eye.fov=52.
		"goodbye":
			g.place(Vector3(101.553,0,2.248),g.spots.goodbye[0]+Vector3(.62,-.08,0))
			g.eye.fov=38.
		"lastdesk":
			g.place(Vector3(150.462,-.148,1.669),Vector3(147.55,.991,.138))
			g.eye.fov=46.
		"ride":
			g.place(Vector3(100.87,0,1.95),Vector3(100.06,1.14,-1.32))
			g.eye.fov=48.
		"camera":
			g.place(Vector3(103.057,0,3.45),Vector3(104.069,1.411,2.206))
			g.eye.fov=39.
		"girl":
			g.place(Vector3(-1.396,0,-.428),Vector3(-2.125,1.091,.524))
			g.eye.fov=48.
		"roll":
			g.room.call_names(g.snd)
			g.place(Vector3(61.168,0,-1.013),Vector3(64.792,1.016,1.499))
			g.room.face_cards(g.player.position)
		"father":
			g.place(g.snow.START+Vector3(-.52,0,1.36),g.snow.START+Vector3.UP*1.5)
			g.eye.fov=41.
