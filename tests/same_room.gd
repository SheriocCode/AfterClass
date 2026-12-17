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
	g.saves.preview(g,"newmate")
	var s=g.term.summer
	var u=g.ui
	var corner=Vector3(2.97,0,3.445)
	var spot=Vector3(-2.566,0,-3.638)
	var first=g.eye.global_transform
	await snap("desk_first")
	g.place(corner,Vector3(-2.,1.64,-.189))
	await wait_frames(30)
	assert(s.setting==3 and not s.present)
	await snap("both_september")
	g.place(spot,s.HERE)
	await wait_frames(8)
	assert(g.active=="fall_switch" and s.screws[0].global_position.is_equal_approx(s.HERE))
	await snap("switch_fall")
	var near_action=u.action
	tap(KEY_H)
	await wait_frames(4)
	assert(u.clue_visible() and u.hint==g.current_clue() and u.guide!=Vector2.ZERO)
	assert(near_action!="" and near_action==u.action)
	await snap("switch_ask")
	tap(KEY_E)
	assert(not u.clue_visible())
	assert(g.phase=="newmate" and g.read.fan_tip and s.setting==2 and u.bike_speaker=="王杰")
	await wait_frames(66)
	await snap("switch_heard")
	g.saves.preview(g,"lastdesk")
	u.bike_talk=0.
	assert(g.eye.global_position.is_equal_approx(first.origin+s.THEN))
	assert(g.eye.global_basis.x.distance_to(first.basis.x)<.0001)
	await snap("desk_return")
	g.place(s.THEN+corner,s.THEN+Vector3(-2.,1.64,-.189))
	await wait_frames(30)
	assert(s.setting==0 and s.present)
	for i in s.rotors.size():
		assert(s.rotors[i].global_position.is_equal_approx(s.THEN+g.room.fans[i].global_position))
	await snap("both_june")
	g.place(s.THEN+Vector3(-3.,0,1.62),s.THEN+Vector3(-7.,1.66,1.111))
	await snap("empty_poplars")
	g.place(s.THEN+spot,s.THEN+s.HERE)
	await wait_frames(9)
	assert(g.phase=="lastdesk" and g.active=="last_switch")
	assert(not g.read.has("fan_quiet") and s.screws[1].global_position.is_equal_approx(s.THEN+s.HERE))
	await snap("switch_june")
	tap(KEY_E)
	await wait_frames(60)
	assert(g.read.fan_june==3 and not g.read.has("fan_quiet") and s.speed>0.)
	var fixed=s.rotors[0].rotation.y
	tap(KEY_ESCAPE)
	await wait_frames(9)
	assert(paused and is_equal_approx(s.rotors[0].rotation.y,fixed))
	tap(KEY_ESCAPE)
	tap(KEY_E)
	await wait_frames(80)
	assert(g.phase=="lastdesk" and g.read.fan_quiet and s.setting==2 and is_equal_approx(s.speed,2.71))
	g.place(s.THEN+Vector3(.0,0,-3.512),s.THEN+s.MOTORS[0])
	await wait_frames(12)
	tap(KEY_F)
	await wait_frames(23)
	assert(g.ui.game==g.afterphoto and g.afterphoto.subject(g)=="fan")
	if photos:
		await snap("fan_then")
		tap(KEY_R)
		await snap("fan_now")
	tap(KEY_F)
	await wait_frames(10)
	assert(not u.game and not g.read.has("recent_to"))
	for send in ["","me","class"]:
		if send!="":g.read.recent_to=send
		var lines=g.afterphoto.echo(g)
		assert("远然|听了三圈。二挡不磕。" in lines)
	g.read.erase("recent_to")
	g.read.erase("fan_tip")
	assert("远然|听了三圈。二挡不磕。" not in g.afterphoto.echo(g))
	print("ROOM_REPRISE_PASS silent 2, rattle 3, fan marks 2")
	await g.shutdown()
