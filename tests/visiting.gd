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

func speak():
	for k in 50:
		if g.locked:
			await process_frame
		elif g.ui.caption!="":
			tap(KEY_E)
			await process_frame
		else:return
	assert(false)

func visit(key):
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.preview(g,"roll")
	g.saves.prefix="user://afterclass06_test_guest_"
	g.ui.side_trip=false
	g.saves.save(g)
	g.place(Vector3(60,0,-1.56),g.spots.roll[0])
	await wait_frames(4)
	assert(g.active=="roll")
	tap(KEY_E)
	await speak()
	await wait_frames(3)
	var a=g.visitor
	assert(a.active and g.ui.tape_choice and not a.carrying)
	var start=a.chair.position
	g.place(g.player.position,g.spots.receipt[0])
	await wait_frames(32)
	tap(KEY_ESCAPE)
	var paused_at=a.chair.position
	await wait_frames(42)
	assert(paused_at==a.chair.position and g.ui.paused)
	tap(KEY_ESCAPE)
	await wait_frames(147)
	var reached=a.chair.position
	assert(start.distance_to(reached)>3.6 and a.moves>=3)
	assert(reached.distance_to(g.player.position)<2.2 and not a.body.disabled)
	g.place(g.player.position,reached+Vector3.UP*.63)
	await wait_frames(46)
	assert(a.visible_to(g) and reached==a.chair.position and a.prompt)
	if key=="row":await snap("visitor_chase")
	tap(KEY_E)
	await wait_frames(25)
	assert(a.carrying and a.body.disabled)
	tap(KEY_X)
	await wait_frames(12)
	assert(g.west.active and not a.frame.is_visible_in_tree())
	tap(KEY_X)
	await wait_frames(12)
	assert(not g.west.active and a.frame.is_visible_in_tree() and a.carrying)
	tap(KEY_F)
	await wait_frames(4)
	assert(not a.carrying and not a.body.disabled and not g.read.has("seat_for"))
	tap(KEY_F)
	await wait_frames(46)
	assert(a.carrying and a.body.disabled)
	if key=="row":
		g.place(Vector3(59.872,0,-1.106),Vector3(58.56,.676,-2.1))
	else:
		g.place(Vector3(60.86,0,-6.978),Vector3(61.82,1.78,-12.36))
		await wait_frames(42)
		await snap("visitor_hands")
		g.place(Vector3(61.173,0,-11.928),Vector3(61.768,.521,-13.604))
	await wait_frames(33)
	assert(a.destination(g)==key)
	await snap("visitor_offer_"+key)
	tap(KEY_E if key=="row" else KEY_F)
	assert(g.locked)
	await wait_frames(86)
	assert(not g.locked and a.placed==key and not a.carrying and a.current==(7 if key=="row" else 8))
	assert(g.saves.read_page("roll").read.seat_for==key)
	assert(g.ui.caption!="")
	await snap("visitor_seven" if key=="row" else "visitor_door")
	tap(KEY_E)
	await wait_frames(88)
	assert(a.current==8)
	tap(KEY_E)
	tap(KEY_E)
	await wait_frames(84)
	if key=="row":
		assert(a.folded.visible and g.focusing)
		for x in [-1.3,1.3]:
			for y in [1.75,2.351]:
				var to=a.board.to_global(Vector3(x,y,.317))
				assert(g.eye.is_position_in_frustum(to))
				var query=PhysicsRayQueryParameters3D.create(g.eye.global_position,to)
				query.exclude=[g.player.get_rid()]
				assert(g.room.get_world_3d().direct_space_state.intersect_ray(query).is_empty())
		await snap("visitor_call")
	else:
		tap(KEY_E)
		await wait_frames(66)
		await snap("visitor_shoes")
	assert(a.current==(9 if key=="row" else 8))
	assert(g.room.last_listener==a.chair.position)
	g.place(Vector3(60.46,0,-8.8),Vector3(62.8,1.556,-12.93))
	await snap("visitor_count"+str(40+a.current))
	await speak()
	tap(KEY_B)
	await wait_frames(29)
	assert(g.ui.journal.opened)
	assert(g.ui.journal.entries[-1][5]==("seated" if key=="row" else "porch"))
	await snap("visitor_stamp_"+key)
	tap(KEY_B)
	if key=="row":
		g.place(Vector3(60.,0,3.23),g.spots.rewind[0])
		await wait_frames(12)
		assert(g.active=="rewind")
		tap(KEY_E)
		assert(g.touch.mode=="tape")
		tap(KEY_E)
		for j in 300:
			await process_frame
			if g.touch.mode=="":break
		await speak()
		assert(g.heard and a.placed==key)
	g.place(Vector3(60,0,-8.93),g.spots.receipt[0])
	await wait_frames(12)
	assert(g.active=="receipt")
	tap(KEY_E)
	if not g.heard:
		assert(g.ui.caption.contains("原带"))
		tap(KEY_E)
	await wait_frames(2)
	assert(not a.active and a.body.disabled and not a.frame.visible and g.ui.form)
	for rail in a.rails:assert(rail[0].disabled)
	g.play_lines("father")
	var line="父亲|想答，给人抢了。" if key=="row" else "父亲|那道题我都听懂了。"
	assert(line in g.timeline)
	print("SITTING ",key," steps=",a.moves," count=",a.current," original tape=",g.heard)
	if key=="row":
		g.score.stop()
		g.queue_free()
		await process_frame

func run():
	photos="--photos" in OS.get_cmdline_user_args()
	await visit("row")
	await visit("door")
	if g.visitor.placed=="door":print("CHAIR_PASS")
	await g.shutdown()
