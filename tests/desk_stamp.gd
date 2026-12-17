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

func run():
	photos="--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix="user://afterclass06_test_seal_%d_"%OS.get_process_id()
	var u=g.ui
	var p=u.pocket
	var ink=g.term.stamp
	g.saves.preview(g,"newmate")
	g.place(Vector3(-2.37,0,1.227),g.spots.seat[0])
	u.hint_time=.0
	u.date_time=.0
	await wait_frames(25)
	assert(p.hot=="borrow" and not ink.marks[0].visible and p.mode==2)
	await snap("stamp_begin")
	var cam=g.eye.transform
	var facing=g.player.transform
	tap(KEY_R)
	assert(p.talking and ink.showing and not ink.pressed and g.focusing)
	await wait_frames(6)
	tap(KEY_ESCAPE)
	var now=ink.age
	await wait_frames(14)
	assert(ink.age==now and paused)
	tap(KEY_ESCAPE)
	await wait_frames(5)
	await snap("stamp_touch")
	await wait_frames(55)
	assert(ink.pressed and not ink.showing and ink.marks[0].is_visible_in_tree())
	assert(not ink.answers[0].visible)
	tap(KEY_E)
	await snap("stamp_new")
	var desk_view=g.eye.global_transform
	tap(KEY_E)
	assert(g.eye.global_transform.is_equal_approx(desk_view))
	tap(KEY_E)
	assert(g.girl.speaking and u.caption.contains("少算了") and not g.eye.global_transform.is_equal_approx(desk_view))
	assert(g.eye.is_position_in_frustum(g.girl.global_position+Vector3.UP*1.124))
	await wait_frames(27)
	await snap("stamp_listen")
	for i in 8:
		if not p.talking:break
		tap(KEY_E)
	assert(not p.talking and g.read.pouch_borrow and not g.focusing)
	assert(cam.is_equal_approx(g.eye.transform) and facing.is_equal_approx(g.player.transform))
	g.saves.preview(g,"monday")
	g.place(Vector3(-1.818,0,1.21),g.spots.monday[0])
	await wait_frames(6)
	tap(KEY_R)
	assert(p.talking and g.focusing and not ink.showing and ink.answers[0].is_visible_in_tree())
	tap(KEY_E)
	assert(u.caption==ink.ANSWER)
	await snap("stamp_reply")
	tap(KEY_E)
	tap(KEY_E)
	assert(not p.talking and not g.focusing and g.read.pouch_lend)
	g.saves.preview(g,"lastdesk")
	assert(not ink.answers[0].visible and ink.answers[1].is_visible_in_tree())
	var rel=ink.marks[1].global_position-ink.marks[0].global_position
	assert(rel.is_equal_approx(Vector3(150,.005,0.)))
	g.place(Vector3(147.55,0,1.282),g.spots.lastdesk[0])
	await wait_frames(15)
	tap(KEY_R)
	assert(p.talking and g.focusing and not ink.showing)
	await snap("stamp_now")
	for i in 10:
		if not p.talking:break
		tap(KEY_E)
	assert(g.phase=="lastdesk" and not g.focusing)
	for id in ["pouch_borrow","pouch_lend","pouch_desk"]:g.read.erase(id)
	ink.sync(g)
	assert(not ink.marks[1].visible)
	g.saves.preview(g,"monday")
	g.place(Vector3(-1.818,0,1.21),g.spots.monday[0])
	g.bob=false
	await wait_frames(7)
	tap(KEY_R)
	assert(ink.showing and p.talking and not ink.answers[0].visible)
	for i in 6:
		if not p.talking:break
		tap(KEY_E)
	assert(g.read.pouch_lend and not ink.showing and not ink.hand.visible and not ink.shade.visible)
	g.saves.preview(g,"lastdesk")
	assert(ink.marks[1].visible and not ink.answers[1].visible and not ink.marks[0].visible)
	print("DESK_PRESS_PASS September eraser, Monday reply, June desk")
	await g.shutdown()
