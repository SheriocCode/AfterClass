extends RefCounted
# Navigate by key presses and yaw, including real collision resolution.
var g
var tree
var second
var choices=0
var first_marks=0

func key(code,on=true):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code):
	key(code)
	key(code,false)

func fail(s):
	push_error(str("ROUTE FAILED ",s," at ",g.player.position," phase ",g.phase))
	tree.quit(2)

func walk(x,z):
	var target=Vector3(x,0,z)
	var frames=0
	key(KEY_W)
	while g.player.position.distance_to(target)>.144:
		var v=target-g.player.position
		g.player.rotation.y=atan2(-v.x,-v.z)
		await tree.physics_frame
		frames+=1
		if frames>620:
			fail(target)
			return
	key(KEY_W,false)
	for i in 11: await tree.physics_frame
	if g.player.position.distance_to(target)>.2: fail(["Overshoot",target])

func interact(id):
	var diff=g.spots[id][0]-g.eye.global_position
	g.player.rotation.y=atan2(-diff.x,-diff.z)
	g.eye.rotation.x=atan2(diff.y,Vector2(diff.x,diff.z).length())
	for i in 3: await tree.physics_frame
	if g.active!=id:
		fail([id,g.active])
		return
	print("INTERACT ",id," at ",g.player.position)
	tap(KEY_E)
	for count in 60:
		await tree.physics_frame
		while g.locked: await tree.physics_frame
		if id=="tin" and count==0:
			assert(g.ui.offering and g.room.tin.visible and g.room.tin.position.z < .1)
			tap(KEY_ESCAPE)
			assert(tree.paused)
			tap(KEY_E)
			assert(g.ui.offering and g.room.tin.visible)
			tap(KEY_ESCAPE)
		if id=="tin" and count==1:
			assert(not g.ui.offering and not g.room.tin.visible and g.girl.hold_item=="")
		if g.mist.open:
			var button=InputEventMouseButton.new()
			button.button_index=MOUSE_BUTTON_LEFT
			button.button_mask=MOUSE_BUTTON_MASK_LEFT
			button.pressed=true
			button.position=g.get_viewport().get_visible_rect().size*.5
			if g.mist.late_visit:
				assert(first_marks==hash(g.mist.marks.get_data()))
			else:
				var original=hash(g.mist.marks.get_data())
				g._input(button)
				assert(g.mist.strokes>0)
				first_marks=hash(g.mist.marks.get_data())
				assert(first_marks!=original)
			tap(KEY_E)
			continue
		if g.ui.final or g.ui.caption=="": return
		if g.ui.options.size()>0:
			assert(g.ui.options.size()==2)
			if choices==1:
				var mouse=InputEventMouseButton.new()
				mouse.pressed=true
				mouse.button_index=MOUSE_BUTTON_LEFT
				mouse.position=g.ui.choice_rect(1 if second else 0).get_center()
				g._input(mouse)
			else: tap(KEY_2 if second else KEY_1)
			choices+=1
		else: tap(KEY_E)
	fail("dialogue too long")

func run(game):
	g=game
	tree=g.get_tree()
	second="--second" in OS.get_cmdline_user_args()
	await tree.process_frame
	tap(KEY_E)
	tap(KEY_ESCAPE)
	assert(g.ui.paused)
	tap(KEY_ESCAPE)
	assert(not g.ui.paused)
	tap(KEY_F6)
	tap(KEY_F7)
	assert(not g.ui.film and not g.ui.bob)
	tap(KEY_F6)
	tap(KEY_F7)
	tap(KEY_H)
	await walk(97.53,.37)
	await interact("bus")
	await walk(104.2,.37)
	await walk(104.2,-3.48)
	await interact("notice")
	await walk(-1.22,-.42)
	await interact("newmate")
	await walk(1.23,3.91)
	await interact("duty")
	await walk(-1.22,-3.28)
	await interact("rank")
	assert(g.term.desks.visible and g.phase=="findname")
	await walk(-1.22,-.42)
	await interact("findname")
	await walk(99.49,-.17)
	await interact("ride")
	await walk(103,.18)
	await interact("snack")
	assert(g.read.has("fish")==second)
	await walk(1.2,-.42)
	await walk(-1.22,-.42)
	await interact("girl")
	tap(KEY_TAB)
	assert(g.ui.log_open and g.ui.history.size()>0 and tree.paused)
	tap(KEY_TAB)
	assert(not tree.paused)
	await interact("book")
	assert(g.girl.hold_item=="")
	await interact("drawer")
	await walk(-1.22,.97)
	await walk(-3.18,.97)
	await interact("orange")
	await walk(-1.22,.97)
	await walk(-1.22,-3.73)
	await interact("podium")
	await walk(1.19,-3.15)
	await walk(1.22,-3.98)
	await walk(3.21,-4.)
	await interact("door")
	await walk(5.15,.25)
	await interact("window")
	await walk(5.2,9.26)
	await interact("four")
	await walk(5.2,17.15)
	await interact("five")
	await walk(5.37,19.5)
	await interact("home")
	await walk(60,-1.56)
	await interact("roll")
	assert(g.ui.tape_choice and g.room.tape_light.visible)
	assert(g.room.called and not g.room.stub.visible)
	tap(KEY_H)
	assert(g.ui.hint.contains("录音机") and g.ui.hint_time>0.)
	var go_back=(not second) != ("--reverse-tape" in OS.get_cmdline_user_args())
	if go_back:
		await walk(60,3.23)
		await interact("rewind")
		assert(not g.ui.tape_choice and not g.room.tape_light.visible)
	assert(g.heard==go_back)
	await walk(60,-8.93)
	await interact("receipt")
	assert(g.wish==(2 if second else 1))
	await walk(5.41,-3.6)
	await interact("return")
	await walk(1.25,-3.67)
	await walk(1.25,-.42)
	await walk(-1.23,-.42)
	await interact("tin")
	await walk(-1.23,.97)
	await walk(-3.18,.97)
	await interact("peel")
	await walk(-1.22,.97)
	await walk(-1.22,-.42)
	await walk(1.22,-.42)
	await walk(1.22,-3.77)
	await walk(3.26,-4.)
	await interact("exit")
	await walk(30.5,-2.51)
	await interact("father")
	await walk(30,-5.5)
	await interact("gate")
	assert(g.phase=="monday" and not g.ui.final and g.room.stub.is_visible_in_tree())
	assert(g.room.stub.global_position.is_equal_approx(g.spots["monday"][0]))
	assert(not g.dad.visible and not g.girl.visible and not g.room.flakes.visible)
	await walk(-1.23,-.42)
	await interact("monday")
	await walk(103.47,3.43)
	await interact("camera")
	await walk(102.09,3.39)
	await walk(102.09,.71)
	await interact("goodbye")
	await walk(147.54,-1.08)
	await interact("lastdesk")
	await walk(146.47,-1.08)
	await walk(146.47,1.79)
	await interact("lastglass")
	assert(g.ui.epilogue==(("正好" if not second else "上坡") if go_back else ("挂历纸" if not second else "后座")))
	assert(g.ui.history.any(func(row):return row[1].contains("李佳抱着书包")))
	assert(g.ui.history.any(func(row):return row[1].contains("第二张，我在修笔"))==go_back)
	assert(g.ui.history.any(func(row):return row[1].contains("放学后常与异性"))==(not second))
	assert(g.ui.history.any(func(row):return row[1].contains("进我屋，先敲" if second else "让我把话说完")))
	if not g.ui.final or g.truth==second or choices!=5 or not g.ui.history.any(func(row):return row[1].contains("两条鱼旁边" if second else "有个很小的")):
		fail("ending mismatch")
		return
	print("ROUTE_PASS choices=",choices," truth=",g.truth," heard=",g.heard," epilogue=",g.ui.epilogue)
	await g.shutdown()
