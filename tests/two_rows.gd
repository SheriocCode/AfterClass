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
	for answer in [2,1,0]:
		g=preload("res://scripts/main.gd").new()
		g.preview_save=true
		root.add_child(g)
		current_scene=g
		g.testing=true
		g.set_process_input(false)
		g.saves.prefix="user://afterclass06_test_signal_%d_"%OS.get_process_id()
		var u=g.ui
		var rows=g.spring.rows
		g.bob=answer!=1
		u.large=answer==1
		g.saves.preview(g,"monday")
		g.place(Vector3(-1.23,0,-.42),g.spots.monday[0])
		u.hint_time=.0
		u.date_time=.0
		await wait_frames(16)
		assert(g.girl.visible and g.girl.position==rows.SEAT and rows.pile.visible)
		assert(g.active=="monday")
		var original=g.room.stub.transform
		tap(KEY_E)
		for i in 12:
			if u.exchange:break
			tap(KEY_E)
		assert(rows.waiting and u.exchange==rows and rows.count==0 and u.who==rows.HERS)
		await wait_frames(47)
		if answer==2:
			await snap("rows_still")
			tap(KEY_ESCAPE)
			var clock=rows.age
			await wait_frames(10)
			assert(rows.age==clock and paused and rows.count==0)
			var pause=u.pass_card
			assert(pause.voice==rows.HERS and pause.note=="隔了两排" and pause.scene_line=="高二三班   ·   选读")
			await snap("rows_pause")
			tap(KEY_ESCAPE)
		if answer:
			tap(KEY_R)
			await wait_frames(37)
			assert(rows.count==1 and u.who==rows.ME and g.girl.turn_back>.29)
			if answer==1:
				await snap("rows_once")
				tap(KEY_ESCAPE)
				assert(u.pass_card.voice==rows.ME and u.pass_card.echo=="「嗒。」")
				tap(KEY_ESCAPE)
		if answer==2:
			for down in [true,false]:
				var click=InputEventMouseButton.new()
				click.button_index=MOUSE_BUTTON_RIGHT
				click.pressed=down
				g._input(click)
			tap(KEY_R)
			await wait_frames(72)
			assert(rows.count==2 and g.girl.turn_back>.91)
			await snap("rows_back")
		tap(KEY_E)
		assert(not rows.waiting and not u.exchange and u.caption.contains("星期六"))
		assert(g.room.stub.transform.is_equal_approx(original) and not g.room.stub.visible)
		assert(g.read.get("front_reply",0)==answer)
		g.saves.preview(g,"exhibit")
		assert(not rows.pile.visible and g.girl.position==rows.SEAT and g.girl.hold_item!="workbooks")
		g.play_lines("exhibit")
		for i in 15:
			if u.caption=="":break
			tap(KEY_E)
		g.play_lines("stapler")
		var heard=false
		for i in 27:
			if u.options.size()>0:break
			if answer==1 and u.caption.length()>25 and u.who=="陈小满":
				tap(KEY_ESCAPE)
				assert(u.pass_card.echo=="「"+u.caption+"」" and u.pass_card.voice==u.who)
				await snap("rows_april_pause")
				tap(KEY_ESCAPE)
			if u.caption.contains("又没说非得"):
				assert(answer==1)
				heard=true
				await wait_frames(44)
				await snap("rows_april")
			if u.caption.contains("数了两遍"):
				assert(answer==2)
				heard=true
				await wait_frames(44)
				await snap("rows_twice")
			tap(KEY_E)
		assert(heard==(answer>0) and u.options.size()==2)
		g.queue_free()
		await process_frame
	print("TWO_ROWS_PASS quiet, one reply, two replies, same April question")
	quit()
