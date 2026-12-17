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

func run():
	photos="--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.prefix="user://afterclass06_test_walnut_"
	g.saves.preview(g,"camera")
	await wait_frames(31)
	g.pending="goodbye"
	g.graduation.begin(g)
	await wait_frames(32)
	tap(KEY_E)
	await wait_frames(19)
	assert(not g.graduation.aiming and g.phase=="goodbye")
	if photos:assert(g.read.class_print.size()==583200)
	g.saves.restore(g,"lastdesk")
	var p=Vector3(151.06,0,2.65)
	g.place(p,Vector3(147.55,.875,.138))
	await wait_frames(25)
	tap(KEY_F)
	assert(g.ui.game==g.afterphoto)
	tap(KEY_R)
	await wait_frames(26)
	tap(KEY_E)
	await wait_frames(26)
	tap(KEY_2)
	assert(not g.ui.game and g.read.recent_to=="me")
	if photos:assert(g.read.recent_pixels.size()==529200)
	var pencil=preload("res://scripts/play/charcoal.gd").new()
	pencil.build(g)
	pencil.suggest(false)
	pencil.sign_page(g)
	g.read["rail_wait"]=true
	g.read["rail_marks"]=[5.,31.,47.,57.]
	g.read["byline"]=true
	g.read["frequency"]=3
	g.read["west_mix"]="quiet"
	g.read["west_pin"]=true
	var sample=PackedByteArray()
	sample.resize(702*468)
	g.read["west_negative"]=sample
	g.ui.replay.picked=["父亲","……行。你说完，我再说。"]
	g.read.underline=g.ui.replay.picked
	g.heard=false
	g.truth=true
	var u=g.ui
	var stack=u.stack
	g.transition("end")
	await wait_frames(64)
	assert(u.final and u.epilogue=="挂历纸" and stack.mix==3)
	assert(stack.pages.all(func(p0):return p0.key!="west"))
	var expected=["recent","graduation","sketch","rail","quote","ticket"] if photos else ["sketch","rail","quote","ticket"]
	assert(stack.pages.map(func(q):return q.key)==expected)
	for i in stack.pages.size():
		var page=stack.pages[i]
		assert(i==stack.focus and stack.front)
		await snap("last_"+page.key)
		click(stack.card_pose(u)*Vector2(24,-61))
		assert(not stack.front)
		await wait_frames(30)
		if i==0:await snap("last_back")
		click(stack.command(u,5).get_center())
		await wait_frames(26)
	assert(stack.focus==0)
	click(stack.command(u,4).get_center())
	assert(stack.focus==stack.pages.size()-1)
	tap(KEY_F)
	assert(not stack.front)
	tap(KEY_RIGHT)
	tap(KEY_F)
	tap(KEY_F)
	assert(stack.focus==0 and stack.front)
	click(stack.command(u,9).get_center())
	await wait_frames(32)
	assert(stack.close_up and stack.zoom==1.)
	await snap("hand_held")
	tap(KEY_F)
	await wait_frames(30)
	await snap("post_mark")
	assert(not stack.front)
	tap(KEY_LEFT)
	await wait_frames(26)
	assert(stack.front and stack.pages[stack.focus].key=="ticket")
	tap(KEY_RIGHT)
	await wait_frames(26)
	assert(stack.front and stack.focus==0)
	stack.idle=6.
	await snap("keep_quiet")
	tap(KEY_ESCAPE)
	await wait_frames(24)
	assert(not stack.close_up and stack.zoom==.0 and stack.idle<1.)
	if photos:
		await wait_frames(29)
		tap(KEY_P)
		await wait_frames(17)
		var file=stack.last_path
		assert(not stack.printing and file.begins_with("res://.test/放学以后_") and FileAccess.file_exists(file))
		assert(Image.load_from_file(file).get_size()==root.get_texture().get_image().get_size())
		print("PRINT_PNG ",file)
		await snap("saved_scene")
	assert(not stack.command(u,3).has_area())
	assert(stack.command(u,7).has_area()==(stack.close_up or not stack.front))
	click(stack.command(u,1).get_center())
	assert(u.journal.opened)
	tap(KEY_ESCAPE)
	assert(u.final and not u.journal.opened and not paused)
	tap(KEY_X)
	assert(g.west.active and not u.final)
	g.read["west_pin"]=false
	g.read["west_mix"]="live"
	tap(KEY_X)
	assert(not g.west.active and u.final and u.postscript.contains("球声"))
	assert(stack.pages.any(func(q):return q.key=="west"))
	# A returnable chapter opened from the last desk must not take over the
	# world or drop the photographs on the way back.
	g.ui.side_trip=false
	click(stack.command(u,0).get_center())
	assert(g.ui.album)
	tap(KEY_1)
	tap(KEY_E)
	await wait_frames(6)
	var d=current_scene
	assert(d!=g and d.origin==g and d.ui.side_trip and d.phase=="newmate")
	var key=InputEventKey.new()
	key.keycode=KEY_BACKSPACE
	key.pressed=true
	d._input(key)
	await wait_frames(4)
	assert(current_scene==g and u.final and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)
	await snap("last_return")
	print("STILL_LIFE_PASS ",expected)
	await g.shutdown()
