extends "res://tests/town.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.prefix="user://afterclass06_test_wagon_%d_"%OS.get_process_id()
	var pair="--second" in OS.get_cmdline_user_args()
	var still="--still" in OS.get_cmdline_user_args()
	g.read["town_cake"]=1
	g.read["town_turn"]=2
	g.saves.preview(g,"longstreet")
	u.side_trip=false
	await skip(14)
	await play("longstreet")
	tap(KEY_1)
	await talk()
	var game=day.ride
	var road=game.road
	assert(u.game==game and road.on_road and not lane.root.visible)
	assert(road.parts.WarmPacket.visible and road.parts.Pink.visible)
	assert(g.snd.bank.putput.loop_end>50000)
	assert(not game.valid({"town_breeze":"other"}))
	assert(not game.valid({"town_breeze":2}))
	await snap("gate")
	if still:
		tap(KEY_F7)
		assert(not g.bob)
	else:
		key(KEY_E)
		await skip(82)
		assert(game.made>0 and game.kind=="canopy")
		await snap("canopy")
		tap(KEY_ESCAPE)
		var at=road.z
		var frame=game.t
		key(KEY_E,false)
		mouse(u.size*.45)
		await skip(8)
		assert(road.z==at and game.t==frame and paused and not game.press and not game.mouse)
		tap(KEY_ESCAPE)
		mouse(u.size*Vector2(.87,.45))
		await skip(96)
		assert(game.kind=="wake" and game.steer>.9 and road.bubbles.any(func(b):return b.sphere.visible))
		if pair:tap(KEY_F)
		if pair:assert(game.kind=="pair")
	while game.t<5.:await physics_frame
	assert(road.dog.visible)
	await snap("yellow")
	await skip(88)
	await snap("dust")
	while game.t<8.6:await physics_frame
	await snap("turn")
	if not still:
		mouse(u.size*.5,false)
		key(KEY_E)
		if not pair:key(KEY_A)
	while game.t<13.6:await physics_frame
	assert(not road.dog.visible)
	await snap("bridge")
	key(KEY_E,false)
	key(KEY_A,false)
	while game.t<18.8:await physics_frame
	await snap("bank")
	assert(road.joined and road.dog.visible)
	assert(road.saw_shadow!=still and u.history.any(func(h):return h[1].contains("玉米地")))
	if not still:
		if not pair:key(KEY_D)
		key(KEY_E)
	await skip(86)
	await snap("dog")
	while u.game:await physics_frame
	assert(game.t>=road.LENGTH and g.read.town_breeze==("quiet" if still else "pair" if pair else "wake"))
	assert(not road.audio.playing and u.caption!="" and road.bubbles.all(func(b):return not b.sphere.visible))
	await snap("stop")
	await talk()
	assert(not road.on_road and not road.root.visible and g.phase=="backhill" and g.field.land.running)
	assert(g.saves.read_page("backhill").read.town_breeze==game.kind)
	print("TAILBOARD_PASS ",game.kind," loops ",game.made," s=",game.t," return=",g.phase)
	await g.shutdown()
