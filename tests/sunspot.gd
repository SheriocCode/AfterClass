extends SceneTree
var g
var photos=false

func _initialize():call_deferred("run")

func wait_frames(n):
	for i in n:await process_frame

func snap(id):
	if not photos:return
	await wait_frames(12)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("SHOT ",id)

func tap(code):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=code
		e.pressed=down
		g._input(e)

func click(point):
	for down in [true,false]:
		var e=InputEventMouseButton.new()
		e.position=point
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=down
		g._input(e)

func hold(k,on):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=on
	g._input(e)

func finish_talk():
	for i in 80:
		if g.locked:
			await process_frame
			continue
		if g.ui.game or g.ui.caption=="":return
		tap(KEY_E)
		await process_frame
	assert(false)

func visit(desk):
	g.place(Vector3(-1.213,0,-.408) if desk else Vector3(-.632,0,-3.176),g.spots.ray[0] if desk else g.spots.blink[0])
	await wait_frames(4)
	assert(g.active==("ray" if desk else "blink"))
	tap(KEY_E)
	await finish_talk()
	await wait_frames(12)

func run():
	photos="--photos" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.prefix="user://afterclass06_test_chalk_"
	g.saves.preview(g,"blink")
	g.ui.side_trip=false
	g.saves.save(g)
	var f=g.sunny.scene
	var v=g.sunny.mirror
	await wait_frames(25)
	assert(g.sunny.running and f.strap.is_visible_in_tree() and not f.board.visible)
	await snap("noon_in")
	await visit(true)
	assert(v.mode=="light" and g.ui.game==v and f.strap.get_parent()==g.eye)
	await snap("noon_sun")
	tap(KEY_ESCAPE)
	var then=v.elapsed
	tap(KEY_E)
	await wait_frames(8)
	assert(then==v.elapsed and not v.easy and g.ui.paused)
	tap(KEY_ESCAPE)
	tap(KEY_C)
	assert(not g.ui.game and not g.read.has("sunspot") and f.strap.get_parent()==f.root)
	await visit(true)
	for j in 3:
		if j==1:tap(KEY_F)
		else:hold(KEY_SPACE,true)
		await wait_frames(21)
		assert(v.squeeze>.95 and v.seen)
		if j==0:await snap("noon_lids")
		if j==1:tap(KEY_F)
		else:hold(KEY_SPACE,false)
		await wait_frames(10)
		var mouse=InputEventMouseMotion.new()
		mouse.relative=(v.anchors[j]-v.pointer)/.00422/g.sens
		g._input(mouse)
		await wait_frames(76)
		assert(v.spots==j+1 and v.squeeze<.01)
		if j==1:await snap("noon_two")
	await wait_frames(109)
	assert(v.spots==3 and g.read.has("sunspot") and g.saves.read_page("blink").read.has("sunspot"))
	await snap("noon_out")
	await wait_frames(48)
	await snap("noon_swift")
	tap(KEY_E)
	await finish_talk()
	assert(g.ui.game==null and is_zero_approx(g.ui.lens.get_shader_parameter("blink")))
	assert(g.phase=="blink" and f.notes[0].visible)
	if f.yard:assert(f.yard.render_target_update_mode==SubViewport.UPDATE_DISABLED)
	tap(KEY_X)
	await wait_frames(13)
	assert(g.west.active and not f.root.is_visible_in_tree())
	tap(KEY_X)
	await wait_frames(12)
	assert(f.root.is_visible_in_tree())
	await visit(false)
	assert(g.ui.game==v and v.mode=="sheet")
	await snap("noon_sheet")
	hold(KEY_SPACE,true)
	await wait_frames(38)
	hold(KEY_SPACE,false)
	await snap("noon_mark")
	tap(KEY_C)
	await wait_frames(11)
	assert(g.ui.game==null and f.notes[0].visible and not g.read.has("rubbed"))
	await visit(false)
	hold(KEY_SPACE,true)
	await wait_frames(184)
	hold(KEY_SPACE,false)
	assert(g.ui.game==v and v.paste and f.unseen.visible)
	await snap("noon_print")
	await wait_frames(72)
	await finish_talk()
	assert(g.phase=="duty" and not g.sunny.running and not f.root.visible and g.read.rubbed)
	assert(g.saves.read_page("duty").read.rubbed)
	tap(KEY_B)
	await wait_frames(19)
	assert(g.ui.journal.entries.any(func(e):return e[5]=="watch"))
	await snap("noon_kept")
	tap(KEY_B)
	g.play_lines("monday")
	assert(g.timeline.any(func(l):return str(l).contains("最底下")))
	print("SWALLOWS_PASS ",v.spots," sheet=",g.read.rubbed)
	await g.shutdown()
