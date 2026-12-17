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
	g.testing=true
	g.saves.preview(g,"lastdesk")
	g.saves.prefix="user://afterclass06_test_picture_"
	g.ui.side_trip=false
	g.saves.save(g)
	var path=g.saves.prefix+"lastdesk.dat"
	var u=g.ui
	var f=g.afterphoto
	var show_earlier=g.room.visible
	var p=Vector3(151.06,0,2.65)
	g.place(p,Vector3(147.55,.875,.138))
	await wait_frames(30)
	assert(f.allowed(g))
	tap(KEY_F)
	await wait_frames(38)
	assert(u.game==f and f.old and g.room.visible)
	await snap("phone_old")
	var a
	if photos:a=f.feed.get_texture().get_image().get_data()
	tap(KEY_R)
	await wait_frames(27)
	await snap("phone_now")
	if photos:assert(a!=f.feed.get_texture().get_image().get_data())
	assert(not f.old)
	tap(KEY_E)
	if photos:
		# Interrupt before RenderingServer publishes the new picture.
		assert(f.pushing and not f.frozen)
		tap(KEY_ESCAPE)
		g.activity_cursor=Input.MOUSE_MODE_CAPTURED
		await RenderingServer.frame_post_draw
		await wait_frames(2)
		assert(u.paused and f.frozen and g.activity_cursor==Input.MOUSE_MODE_VISIBLE)
		tap(KEY_ESCAPE)
	await wait_frames(33)
	assert(f.frozen and f.place=="desk")
	await snap("phone_save")
	tap(KEY_ESCAPE)
	assert(u.paused)
	tap(KEY_ESCAPE)
	assert(not u.paused and u.game==f and f.frozen)
	tap(KEY_R)
	assert(not f.old and not f.frozen)
	tap(KEY_F)
	assert(g.room.visible==show_earlier and not u.game and not g.read.has("recent_to"))
	var prev=FileAccess.get_sha256(path)
	g.ui.side_trip=true
	tap(KEY_F)
	tap(KEY_R)
	tap(KEY_E)
	await wait_frames(17)
	tap(KEY_2)
	assert(g.read.recent_to=="me" and g.read.recent_era==2006)
	assert(f.echo(g)[-1].contains("收藏") and FileAccess.get_sha256(path)==prev)
	for k in ["recent_to","recent_era","recent_pixels","recent_frame"]:g.read.erase(k)
	g.ui.side_trip=false
	tap(KEY_F)
	for target in f.MARKS:
		g.place(p,f.OLD+f.MARKS[target])
		assert(f.subject(g)==target)
	g.place(p,f.OLD+f.MARKS.board)
	await wait_frames(32)
	await snap("phone_board")
	tap(KEY_E)
	await wait_frames(32)
	click(u.size*.5+f.FIRST.get_center())
	assert(not g.focusing and not u.game and g.room.visible==show_earlier)
	assert(not f.allowed(g) and g.read.recent_frame=="board" and g.read.recent_to=="class" and g.read.recent_era==2000)
	assert(f.echo(g)[-2].contains("左下"))
	var check=g.saves.read_page("lastdesk")
	assert(check.read.recent_frame=="board" and check.read.recent_to=="class")
	if photos:
		assert(g.read.recent_pixels.size()==529200 and check.read.recent_pixels==g.read.recent_pixels)
		tap(KEY_B)
		assert(u.journal.opened and u.journal.entries[-1][5]=="recent" and u.journal.empty_room)
		await wait_frames(27)
		await snap("phone_kept")
		tap(KEY_B)
		assert(not u.journal.opened)
	print("LAST_PHOTO_PASS ",check.read.recent_frame," ",check.read.recent_to," ",check.read.recent_era," ",check.read.get("recent_pixels",[]).size())
	await g.shutdown()
