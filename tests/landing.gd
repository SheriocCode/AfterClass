extends SceneTree
var g
var v
var photo=false

func _initialize():call_deferred("run")

func frames(n):
	for i in range(n):await physics_frame

func snap(id,n=11):
	await frames(n)
	if not photo:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("EYELET ",id)

func key(code,down):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=down
	g._input(ev)

func tap(code):
	key(code,true)
	key(code,false)

func complete():
	for i in 15:
		if g.ui.caption=="":break
		tap(KEY_E)

func run():
	photo="--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	v=g.room.landing
	g.saves.preview(g,"window")
	g.ui.hint_time=0.
	g.place(Vector3(5.25,0,-.61),g.spots.window[0])
	g.update_target()
	assert(g.active=="window")
	await snap("outsideclass")
	tap(KEY_E)
	complete()
	assert(g.phase=="four")
	g.place(Vector3(5.37,0,5.2),Vector3(5.53,1.445,20.77))
	await snap("peekhall")
	for i in range(51):
		g.player.position.z+=.037
		v.record(g,.037,.016)
		await physics_frame
	for j in 19:v.record(g,.0,.12)
	await snap("hallmarks",87)
	assert(v.done and v.level<.2)
	g.place(Vector3(5.33,0,7.71),Vector3(5.36,.057,9.673))
	await snap("wetshoe")
	g.place(Vector3(5.34,0,9.12),g.spots.four[0])
	g.update_target()
	assert(g.active=="four")
	tap(KEY_E)
	complete()
	assert(g.phase=="five")
	g.place(Vector3(5.33,0,17.23),g.spots.five[0])
	g.update_target()
	tap(KEY_E)
	complete()
	assert(g.phase=="home")
	g.place(Vector3(5.327,0,17.827),v.DOOR+Vector3.UP*1.393)
	v.idle=0.
	await snap("company",35)
	g.place(Vector3(5.34,0,19.083),g.spots.home[0])
	v.idle=0.
	g.update_target()
	await snap("flat402",21)
	assert(g.active=="home")
	var old=g.player.transform
	var cam=g.eye.transform
	tap(KEY_F)
	assert(v.active and g.ui.game==v)
	await snap("fish0")
	tap(KEY_C)
	assert(not v.active and not g.read.has("doorstep") and g.player.transform.is_equal_approx(old) and g.eye.transform.is_equal_approx(cam))
	tap(KEY_F)
	key(KEY_SPACE,true)
	await frames(16)
	tap(KEY_ESCAPE)
	assert(g.ui.paused and not v.pull)
	key(KEY_SPACE,false)
	tap(KEY_ESCAPE)
	await frames(10)
	assert(v.stage==0)
	key(KEY_SPACE,true)
	await snap("closedeye",38)
	await frames(49)
	assert(v.stage==1)
	key(KEY_SPACE,false)
	await snap("fish1",31)
	tap(KEY_E)
	await snap("fish2",98)
	assert(v.stage==2)
	key(KEY_SPACE,true)
	await frames(66)
	key(KEY_SPACE,false)
	await snap("fish3",38)
	assert(v.stage==3)
	tap(KEY_E)
	assert(g.read.doorstep and not g.ui.game)
	await snap("inside402",28)
	await snap("doorcrack",57)
	assert(v.panel.rotation.y>.1)
	complete()
	assert(g.phase=="home")
	tap(KEY_B)
	var input=InputEventKey.new()
	input.keycode=KEY_END
	input.pressed=true
	g._input(input)
	for i in range(g.ui.journal.entries.size()):
		if g.ui.journal.entries[i][5]=="keyhole":g.ui.journal.cursor=i
	await snap("keyhole_note",26)
	tap(KEY_B)
	g.update_target()
	assert(g.active=="home")
	tap(KEY_E)
	assert(g.ui.caption=="先让他进来。")
	complete()
	await frames(15)
	complete()
	assert(g.phase=="player")
	assert(g.park.ground.visible and not g.room.visible)
	print("EYELET_PASS ",g.phase)
	await g.shutdown()
