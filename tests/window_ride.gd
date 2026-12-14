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

func press(code,on):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=on
	g._input(e)

func enter():
	tap(KEY_F)
	assert(g.ui.game==g.last_bus.race and g.focusing)
	await wait_frames(16)

func run():
	photos="--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.last_bus.install(g)
	await wait_frames(24)
	await snap("moving_cover")
	tap(KEY_E)
	assert(g.phase=="stop")
	await wait_frames(8)
	assert(g.term.street.position.x<100.)
	await snap("on_road")
	var save=g.player.transform
	await enter()
	var r=g.last_bus.race
	await snap("roadside")
	tap(KEY_SPACE)
	await wait_frames(27)
	tap(KEY_C)
	assert(not g.read.has("rail_wait") and g.ui.game==null and g.player.transform==save)
	await enter()
	tap(KEY_E)
	assert(r.moving and r.assisted)
	var keys=[false,false,false,false,false,false]
	for j in 1932:
		await process_frame
		if r.distance>3.44 and not keys[0]:
			keys[0]=true
			await snap("over_post")
		if r.distance>17.1 and not keys[1]:
			keys[1]=true
			await snap("well_lit")
		if r.distance>23.76 and not keys[2]:
			keys[2]=true
			await snap("paired")
		if r.distance>34.49 and not keys[3]:
			keys[3]=true
			await snap("late_one")
			tap(KEY_ESCAPE)
			assert(paused)
			var d=r.distance
			await wait_frames(19)
			assert(r.distance==d)
			tap(KEY_ESCAPE)
			press(KEY_S,true)
		if r.waited and not keys[4]:
			press(KEY_S,false)
			keys[4]=true
			await wait_frames(17)
			await snap("joined")
		if r.distance>49.01 and not keys[5]:
			keys[5]=true
			await snap("on_the_way")
		if r.at_end:break
	assert(r.at_end and r.waited)
	print("CLEAR_COUNT ",r.num," ",r.marks)
	assert(r.num>=7)
	await snap("first_bus")
	tap(KEY_E)
	while g.ui.caption!="":tap(KEY_E)
	assert(g.read.rail_wait==true and g.phase=="stop" and g.term.street.position.x==100.)
	g.place(Vector3(103.338,.554,3.67),g.spots.seatglass[0])
	await wait_frames(3)
	assert(g.active=="seatglass")
	tap(KEY_E)
	assert(g.ui.game==r)
	tap(KEY_SPACE)
	await wait_frames(74)
	tap(KEY_SPACE)
	await wait_frames(27)
	assert(r.jump>.36)
	for j in 1667:
		await process_frame
		if r.at_end:break
	assert(r.gone and not r.waited and r.num<6)
	tap(KEY_SPACE)
	while g.ui.caption!="":tap(KEY_E)
	assert(g.read.rail_wait==false)
	tap(KEY_B)
	await snap("kid_save")
	tap(KEY_B)
	g.place(Vector3(101.231,.554,3.736),g.spots.stop[0])
	await wait_frames(5)
	assert(g.active=="stop")
	tap(KEY_E)
	for j in 15:
		while g.locked:await process_frame
		if g.phase=="alight":break
		tap(KEY_E)
	assert(g.phase=="alight")
	await snap("step_down")
	g.term.scene(g,"camera")
	g.place(Vector3(99.795,0,.31),Vector3(103.226,1.56,10.942))
	await snap("facing_back")
	print("WINDOW_RACE_PASS")
	await g.shutdown()
