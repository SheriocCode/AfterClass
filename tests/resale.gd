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

func press_key(key,down):
	var e=InputEventKey.new()
	e.keycode=key
	e.pressed=down
	g._input(e)

func drag(p,q):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=p
	e.pressed=true
	g._input(e)
	var m=InputEventMouseMotion.new()
	m.position=q
	m.relative=q-p
	g._input(m)
	e.position=q
	e.pressed=false
	g._input(e)

func interact():
	g.update_target()
	assert(g.active=="books")
	tap(KEY_E)
	for j in 5:
		if g.ui.game:break
		tap(KEY_SPACE)
	assert(g.ui.game==g.resale.scales)

func chatter():
	for j in 16:
		if g.ui.caption=="":break
		tap(KEY_E)

func run():
	photos="--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.read.ferry_port="bridge"
	g.read.ferry_hidden=true
	g.read.fish=true
	g.saves.preview(g,"camera")
	g.saves.prefix="user://afterclass06_test_balance_"
	g.ui.side_trip=false
	g.saves.save(g)
	var s=g.resale.scales
	var b=g.resale.stand
	g.ui.date_time=0.
	g.ui.hint_time=0.
	await wait_frames(20)
	await snap("june_gate")
	g.place(Vector3(100.567,0,1.764),b.HOME+Vector3(0,1.083,.066))
	await snap("book_stall")
	for i in ["borrower","hemp"]:
		g.place(g.spots[i][0]*Vector3(1,0,1)+Vector3(0,0,.89),g.spots[i][0])
		await wait_frames(4)
		assert(g.active==i)
		tap(KEY_E)
		chatter()
	g.place(Vector3(99.643,0,.314),g.spots.books[0])
	await wait_frames(4)
	var where=g.player.transform
	interact()
	await wait_frames(29)
	await snap("book_physics")
	tap(KEY_SPACE)
	await wait_frames(32)
	await snap("bike_problem")
	tap(KEY_E)
	await wait_frames(83)
	assert(s.grams()==625 and absf(b.gauge-.3125)<.006)
	await snap("scales")
	tap(KEY_D)
	tap(KEY_SPACE)
	await wait_frames(86)
	assert(s.ghost() and b.dark and absf(b.gauge-37./48.)<.006)
	await snap("weighing37")
	press_key(KEY_F,true)
	await wait_frames(31)
	await snap("name_peels")
	press_key(KEY_F,false)
	await wait_frames(28)
	assert(not s.torn)
	tap(KEY_ESCAPE)
	assert(paused)
	var needle=b.gauge
	await wait_frames(13)
	assert(b.gauge==needle)
	tap(KEY_ESCAPE)
	assert(not paused)
	# An unfinished visit must restore the room, date, read state and origin.
	tap(KEY_C)
	chatter()
	assert(g.player.transform.is_equal_approx(where) and not g.ui.game and not b.dark)
	assert(g.phase=="camera" and g.read.paper_wait and not g.read.has("paper_bill"))
	interact()
	click(s.tab(g.ui,1).get_center())
	tap(KEY_SPACE)
	await wait_frames(43)
	drag(g.ui.size*Vector2(.757,.29),g.ui.size*Vector2(.763,.678))
	await wait_frames(83)
	assert(s.torn and not b.dark and absf(b.gauge)<.01)
	await snap("weigh_names")
	tap(KEY_E)
	await wait_frames(69)
	assert(s.grams()==495 and absf(b.gauge-.2475)<.009)
	tap(KEY_3)
	tap(KEY_SPACE)
	await wait_frames(36)
	await snap("listening_d")
	tap(KEY_ENTER)
	assert(s.bill)
	tap(KEY_C)
	assert(not s.bill)
	tap(KEY_E)
	assert(s.grams()==870)
	tap(KEY_1)
	tap(KEY_E)
	await wait_frames(79)
	assert(s.grams()==1495 and s.cents(s.grams())==240)
	tap(KEY_ENTER)
	await wait_frames(24)
	await snap("trader")
	click(s.answer(g.ui,true).get_center())
	chatter()
	var data=g.saves.read_page("camera")
	assert(data.read.paper_sold==[1,2,0] and data.read.paper_torn and data.read.paper_grams==1495)
	assert(g.phase=="camera" and g.ui.game==null)
	g.update_target()
	assert(g.active!="books")
	tap(KEY_B)
	assert(g.ui.journal.opened and g.ui.journal.entries.back()[5]=="balance")
	await snap("old_receipt")
	tap(KEY_B)
	var fresh=g.get_script().new()
	fresh.preview_save=true
	root.add_child(fresh)
	fresh.saves.prefix=g.saves.prefix
	fresh.saves.pages=[{"id":"camera"}]
	fresh.saves.resume(fresh)
	assert(fresh.phase=="camera" and fresh.read.paper_torn)
	assert(fresh.resale.stand.volumes[2].visible)
	assert(absf(fresh.resale.stand.gauge-.7475)<.006)
	fresh.queue_free()
	g.timeline=g.story.goodbye.duplicate()
	g.resale.recall(g,"goodbye")
	assert(g.timeline.has("赵小满|行。欠我三毛。"))
	g.timeline=g.story.lastdesk.duplicate()
	g.resale.recall(g,"lastdesk")
	assert(g.timeline.has("周远|我用那一条窄纸当了四年书签。"))
	g.term.scene(g,"lastdesk")
	await wait_frames(4)
	assert(not b.root.visible and b.shapes[0].disabled)
	print("RECEIPT_BOOKMARK_OK")
	# Cost and callbacks on the other side. Keep all three and use a key.
	g.read.clear()
	g.saves.preview(g,"goodbye")
	assert(g.ui.side_trip and g.phase=="goodbye")
	g.place(Vector3(99.643,0,.312),g.spots.books[0])
	interact()
	tap(KEY_2)
	tap(KEY_SPACE)
	await wait_frames(48)
	press_key(KEY_F,true)
	await wait_frames(67)
	press_key(KEY_F,false)
	assert(s.torn)
	tap(KEY_ENTER)
	tap(KEY_E)
	chatter()
	assert(g.phase=="goodbye" and g.read.paper_sold.is_empty() and g.read.paper_grams==0)
	assert(g.saves.read_page("camera").read.paper_grams==1495)
	print("RESALE_PASS")
	await g.shutdown()
