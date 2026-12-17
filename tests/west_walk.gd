extends SceneTree
var g
var failed=false
var photo=false
var w

func _initialize():call_deferred("run")

func check(ok,reason):
	if failed or ok:return
	failed=true
	push_error("WEST_TEST_FAILED  "+reason)
	quit(2)

func frame(n=2):
	for i in n: await physics_frame

func snap(id):
	if not photo:return
	for i in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("FRAME ",id)

func key(code,on):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code):
	key(code,true)
	key(code,false)

func pointer(x,down=-1):
	var e=InputEventMouseMotion.new() if down<0 else InputEventMouseButton.new()
	if down>=0:
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down==1
	e.position=x
	g._input(e)

func click(x):
	pointer(x,1)
	pointer(x,0)

func speak():
	for i in 26:
		if g.ui.caption=="":break
		tap(KEY_E)
	check(g.ui.caption=="","unfinished dialogue "+g.ui.caption)

func at(id,point):
	g.place(point+w.CENTER,w.OBJECTS[id][0]+w.CENTER)
	w.around(g,.02)
	check(w.station==id,str("cannot reach ",id," got ",w.station))
	tap(KEY_E)
	speak()
	if id in ["rally","proof","mix","card"]:check(g.ui.game and w.book.mode==id,"did not begin "+id)

func check_pause():
	var passbook=g.ui.pass_card
	tap(KEY_ESCAPE)
	check(paused and g.ui.paused,"pause missing")
	tap(KEY_F)
	await frame(21)
	check(passbook.reverse and passbook.position==1.,"no reverse side")
	var film=passbook.hinge(g.ui)*passbook.setting_zone(0).get_center()
	click(film)
	check(not g.memory_mode,"film button")
	click(film)
	var down=passbook.hinge(g.ui)*passbook.setting_zone(3).get_center()
	click(down)
	check(is_equal_approx(g.sens,.9),"sensitivity button")
	tap(KEY_EQUAL)
	var flash=passbook.setting_zone(5)
	click(passbook.hinge(g.ui)*Vector2(flash.position.x+43.,flash.get_center().y))
	check(not g.ui.dim_flash and passbook.reverse,"flash reduction label")
	click(passbook.hinge(g.ui)*passbook.choice(5,1))
	check(not g.ui.dim_flash and passbook.reverse,"click off twice")
	click(passbook.hinge(g.ui)*passbook.choice(5,0))
	check(g.ui.dim_flash and passbook.reverse,"restore reduced flash")
	click(passbook.hinge(g.ui)*passbook.choice(5,0))
	check(g.ui.dim_flash and passbook.reverse,"do not toggle the selected setting")
	click(passbook.hinge(g.ui)*Vector2(0,-248))
	check(passbook.reverse,"pressing the type sample must not dismiss settings")
	click(passbook.zone(g.ui,7).get_center())
	check(not passbook.reverse,"click turn")
	tap(KEY_ESCAPE)
	check(not paused,"resume missing")

func verify_flow():
	var game=preload("res://scripts/main.gd").new()
	game.preview_save=true
	root.add_child(game)
	game.testing=true
	game.last_bus.install(game)
	var on_bus=game.player.transform
	var before_pages=game.saves.pages.size()
	tap(KEY_X)
	check(game.west.title_walk and game.west.active and game.ui.side_trip and not game.ui.title,"walk from title")
	await frame(2)
	tap(KEY_X)
	check(game.ui.title and not game.west.active and not game.ui.side_trip and game.ui.rain_note and game.player.transform.is_equal_approx(on_bus),"did not restore bus title")
	check(game.saves.pages.size()==before_pages and game.saves.last_page=="","west preview made a save")
	tap(KEY_E)
	check(game.phase=="stop" and not game.ui.title and not game.ui.side_trip and game.read.has("west_visit"),"starting with annotations")
	print("TITLE_WEST_OK")
	game.saves.preview(game,"newmate")
	await frame(2)
	game.ui.side_trip=false
	var at0=game.player.transform
	var node_id=game.get_instance_id()
	game.revisit_chapter(3)
	await frame(4)
	var alt=root.get_child(root.get_child_count()-1)
	print("PREVIEW_SWAP ",alt)
	check(alt!=game and alt.origin==game and alt.phase=="proof","chapter overlay")
	tap(KEY_BACKSPACE)
	await frame(4)
	check(game.is_inside_tree() and game.get_instance_id()==node_id and game.player.transform.origin.distance_to(at0.origin)<.05,"lost story position")
	for p in game.snd.get_children():p.stop()
	game.queue_free()
	await frame(12)
	print("REVISIT_OK")

func run():
	photo=DisplayServer.get_name()!="headless" and "--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	w=g.west
	g.saves.preview(g,"duty")
	await frame(5)
	var start=g.player.transform
	var previous=g.room.env.fog_density
	await check_pause()
	tap(KEY_ESCAPE)
	click(g.ui.pass_card.center(g.ui,1))
	check(g.ui.album and paused,"pause to atlas")
	tap(KEY_X)
	await frame(6)
	check(w.active and not paused and g.ui.west,"west enter")
	g.ui.hint_time=0.
	g.ui.date_time=0.
	await snap("west_start")
	tap(KEY_M)
	tap(KEY_F)
	tap(KEY_F)
	tap(KEY_ESCAPE)
	check(w.active and not g.ui.album,"west atlas")
	at("permit",Vector3(-5.39,0,-.215))
	at("card",Vector3(-10.6,0,-5.63))
	await frame(2)
	tap(KEY_DOWN)
	await snap("borrow")
	tap(KEY_E)
	await frame(14)
	await snap("stamp")
	await frame(45)
	speak()
	check(g.read.get("west_card")==2 and not g.ui.game,"loan stamp result")
	at("card",Vector3(-10.7,0,-5.63))
	var book=w.book.instrument
	if photo:
		var screen=g.eye.unproject_position(w.CENTER+book.ORIGIN+Vector3(.095,.01,.059))
		var top=g.eye.unproject_position(w.CENTER+book.REST+Vector3(0,.094,0))
		pointer(top,1)
		pointer(screen)
		await frame(10)
		pointer(screen,0)
	else:
		tap(KEY_3)
		tap(KEY_E)
	await frame(59)
	speak()
	check(g.read.get("west_card")==3,"direct stamp")
	print("WEST_STAMP_OK")
	at("mix",Vector3(-.112,0,-5.496))
	var mix=w.book.instrument
	tap(KEY_2)
	tap(KEY_W)
	tap(KEY_W)
	tap(KEY_W)
	check(mix.version()=="blend","no mixed channel")
	await frame(12)
	await snap("mix")
	tap(KEY_3)
	tap(KEY_W)
	tap(KEY_E)
	await snap("relay")
	check(mix.relay,"no consent question")
	tap(KEY_1)
	await frame(134)
	speak()
	check(g.read.get("west_mix")=="blend" and g.read.get("west_cut")==true,"phone was not cut")
	for kind in ["live","quiet","phone","empty"]:
		at("mix",Vector3(0.,0.,-5.496))
		for i in 3:
			tap(KEY_1+i)
			tap(KEY_0)
		if kind!="empty":
			var i=["quiet","live","phone"].find(kind)
			tap(KEY_1+i)
			var screen=g.eye.unproject_position(w.CENTER+Vector3((i-1)*.287,.986,-6.817))
			if photo:click(screen)
			else:tap(KEY_HOME)
			check(mix.version()==kind,"wrong level "+kind)
		tap(KEY_E)
		if kind=="phone":tap(KEY_2)
		await frame(142)
		speak()
		check(g.read.get("west_mix")==kind,"mix result "+kind)
	print("WEST_MIX_OK")
	at("proof",Vector3(10.8,0,-5.473))
	key(KEY_SPACE,true)
	await frame(62)
	key(KEY_SPACE,false)
	await check_pause()
	check(w.book.instrument.seconds<1.4,"advanced while paused")
	key(KEY_SPACE,true)
	await frame(93)
	key(KEY_SPACE,false)
	await frame(29)
	check(not w.book.instrument.doubled,"first exposure")
	await snap("negative_clean")
	tap(KEY_2)
	speak()
	check(g.read.get("west_proof")=="clear" and g.read.get("west_pin"),"clear negative result")
	at("proof",Vector3(10.8,0,-5.526))
	key(KEY_SPACE,true)
	await frame(244)
	await snap("negative_wet")
	await frame(72)
	key(KEY_SPACE,false)
	await frame(28)
	await snap("negative")
	tap(KEY_1)
	speak()
	check(g.read.get("west_proof")=="double" and not g.read.get("west_pin"),"second negative result")
	if photo:check(g.read.has("west_negative") and g.read.west_negative.size()>500,"no negative saved")
	tap(KEY_B)
	var j=g.ui.journal
	check(j.opened and j.entries.any(func(entry):return entry[5]=="negative"),"no entry for contact print")
	if photo:check(j.negative!=null,"no picture in correction book")
	await snap("west_album")
	tap(KEY_B)
	print("WEST_PHOTO_OK")
	at("rally",Vector3(10.72,0.,8.388))
	await frame(102)
	await snap("table")
	tap(KEY_SPACE)
	await frame(27)
	check(w.book.instrument.returns>0,"missed legal first hit")
	tap(KEY_E)
	for i in range(990):
		if not g.ui.game:break
		if i==222:await snap("table2")
		await physics_frame
	speak()
	check(g.read.get("west_rally")==7,"rally did not finish")
	print("WEST_TABLE_OK")
	for pair in [["complaint",5.428,-.194],["rack",-6.926,-5.83],["score",-14.647,-3.914],
			["request",3.828,-3.985],["reel",-1.339,-5.794],["print",13.82,-4.858],
			["tap",-12.82,5.573],["slate",-8.057,9.145],["classified",8.672,9.065],["umbrella",-8.24,7.192]]:
		at(pair[0],Vector3(pair[1],0.,pair[2]))
		check(g.read.has("west_"+pair[0]),"reading "+pair[0])
	g.place(w.CENTER+Vector3(-1.389,0,8.29),w.CENTER+Vector3(-1.,-.674,1.412))
	w.around(g,.031)
	check(w.station=="face","cannot see parent")
	await snap("wet_seats")
	tap(KEY_E)
	speak()
	check(w.ghost_count==0 and g.read.has("west_face"),"father stayed in water")
	tap(KEY_X)
	check(not w.active and is_equal_approx(previous,g.room.env.fog_density),"leaking fog")
	check(g.player.transform.is_equal_approx(start),"west walk changed origin")
	check(not g.ui.west and not g.focusing and g.phase=="duty","no return")
	g.ui.side_trip=false
	g.saves.prefix="user://afterclass06_test_field_"
	g.saves.save(g)
	g.saves.remember_walk(g)
	var data=g.saves.read_page(g.phase)
	check(data.read==g.read and data.read.has("west_face") and data.read.has("west_negative"),"lost side notes")
	if photo:check(data.read.west_negative.size()==702*468,"wrong negative size")
	print("WEST_SAVE_OK")
	g.ui.side_trip=true
	print("WEST_RETURN_OK")
	tap(KEY_X)
	at("rally",Vector3(10.72,0.,8.388))
	tap(KEY_C)
	tap(KEY_X)
	check(not w.active and not g.ui.game,"cannot cancel")
	for p in g.snd.get_children():p.stop()
	g.queue_free()
	await frame(12)
	await verify_flow()
	if not failed: print("WEST_ALL_OK")
	quit(2 if failed else 0)
