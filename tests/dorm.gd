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
	g.saves.preview(g,"dorm")
	g.saves.prefix="user://afterclass06_test_ferry_"
	g.ui.side_trip=false
	g.saves.save(g)
	var d=g.dorm
	var a=d.HERE
	var f=d.ferry
	assert(d.running)
	await wait_frames(21)
	await snap("dorm")
	g.ui.hint_time=0.
	g.ui.date_time=0.
	g.place(a+Vector3(.244,0,-.751),a+Vector3(-1.661,1.048,1.546))
	await snap("pillow")
	g.place(a+Vector3(-.967,0,1.421),a+Vector3(1.967,1.223,-.894))
	await snap("mugs")
	g.place(a+Vector3(.34,0,.001),a+Vector3(-.149,1.461,3.62))
	await snap("nightdoor")
	g.place(a+Vector3(.948,0,.304),a+Vector3(.262,1.276,-2.58))
	await snap("theatre")
	g.place(a+Vector3(.174,0,-.851),a+Vector3(.334,1.384,-2.682))
	g.update_target()
	assert(g.active=="theatre")
	tap(KEY_E)
	for j in 10:
		if g.ui.game:break
		tap(KEY_E)
	assert(g.ui.game==f)
	await wait_frames(15)
	await snap("cutfish")
	tap(KEY_C)
	assert(not g.ui.game and not g.read.has("ferry_port"))
	while g.ui.caption!="":tap(KEY_E)
	g.update_target()
	assert(g.active=="theatre")
	tap(KEY_E)
	tap(KEY_E)
	assert(g.ui.game==f)
	tap(KEY_SPACE)
	await wait_frames(31)
	assert(f.boat.x>320.)
	var step=InputEventMouseMotion.new()
	step.relative=Vector2(169.,-18.)
	g._input(step)
	await wait_frames(14)
	assert(f.fish.x>306.)
	click(Vector2(10,0))
	await wait_frames(26)
	tap(KEY_1)
	for j in 188:
		if f.act==1:break
		await process_frame
	assert(f.act==1)
	await wait_frames(178)
	await snap("nightcheck")
	tap(KEY_ESCAPE)
	assert(g.ui.paused)
	var elapsed=f.curtain
	await wait_frames(17)
	tap(KEY_ESCAPE)
	assert(elapsed==f.curtain)
	var mask=InputEventMouseButton.new()
	mask.button_index=MOUSE_BUTTON_RIGHT
	mask.pressed=true
	g._input(mask)
	await wait_frames(24)
	await snap("luminous")
	for j in 300:
		if f.act==2:break
		await process_frame
	mask.pressed=false
	g._input(mask)
	assert(f.act==2 and not f.uncovered)
	await wait_frames(96)
	await snap("second_fish")
	tap(KEY_1)
	for j in 270:
		if f.arrived:break
		await process_frame
	assert(f.arrived and f.port=="home")
	await wait_frames(33)
	await snap("shore")
	tap(KEY_E)
	for j in 12:
		if g.ui.caption=="":break
		tap(KEY_E)
	assert(g.read.ferry_hidden and not g.focusing and not f.on)
	assert(g.saves.read_page("dorm").read.ferry_port=="home")
	tap(KEY_B)
	assert(g.ui.journal.opened and g.ui.journal.entries[-1][5]=="lantern")
	await wait_frames(17)
	await snap("stub306")
	tap(KEY_B)
	print("FERRY_PASS ",g.read.ferry_port," ",g.read.ferry_hidden)
	g.read.erase("ferry_port")
	f.begin(g)
	tap(KEY_2)
	for j in 840:
		if f.act==2:break
		await process_frame
	assert(f.act==2 and f.uncovered)
	tap(KEY_2)
	for j in 340:
		if f.arrived:break
		await process_frame
	assert(f.arrived and f.port=="bridge")
	await wait_frames(45)
	tap(KEY_E)
	assert(not g.read.ferry_hidden and g.read.ferry_port=="bridge")
	print("DORM_PASS ",g.read.ferry_port," ",g.read.ferry_hidden)
	await g.shutdown()
