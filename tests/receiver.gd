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
	g.saves.preview(g,"duty")
	g.saves.prefix="user://afterclass06_test_radio_"
	g.ui.side_trip=false
	g.read.underline=["李佳","我也没喝过三百碗啊。"]
	g.saves.save(g)
	var u=g.ui
	var card=u.pass_card
	var t=card.tuner
	var s=g.score
	assert(not s.can_write)
	for i in 6:
		var w=s.wave(i)
		assert(w and w.get_length()>37. and w.stereo)
		print("CUE_OK ",i," ",w.get_length())
	assert(s.wave_cache.size()==3)
	await wait_frames(22)
	assert(s.program(g)=="soda1")
	if s.allowed:assert(s.deck[s.slot].playing)
	tap(KEY_ESCAPE)
	assert(u.paused)
	await snap("listen_pass")
	assert(card.shown(u).has(7))
	click(card.zone(u,7).get_center())
	assert(card.reverse and card.shown(u).has(8))
	click(card.zone(u,8).get_center())
	assert(t.active)
	await wait_frames(31)
	assert(t.playing==2 and t.quality>.95)
	if DisplayServer.get_name()!="headless":
		assert(t.box.parts.size()>=8 and t.box.parts.EyeLight.visible)
		assert(absf(t.box.parts.Needle.position.x-(t.frequency-920.)*.0005)<.0003)
	for j in t.REQUESTS.size():
		assert(t.region(g,u.size*.5+t.request_box(j).get_center())==t.REQUESTS[j])
	assert(t.region(g,u.size*.5+Vector2(0,294))=="")
	await snap("hearing")
	tap(KEY_SPACE)
	assert(t.playing==3)
	tap(KEY_ENTER)
	assert(t.lines()[2].contains("三百碗"))
	assert(t.sentence==1)
	await snap("hearing_b")
	tap(KEY_E)
	var path=g.saves.prefix+"duty.dat"
	assert(g.saves.read_page("duty").read.frequency==3)
	click(t.page(u)*Vector2(26,-107+49*4))
	assert(t.playing==4)
	tap(KEY_E)
	assert(g.saves.read_page("duty").read.frequency==4)
	g.ui.side_trip=true
	var digest=FileAccess.get_sha256(path)
	tap(KEY_SPACE)
	tap(KEY_E)
	assert(g.read.frequency==5 and digest==FileAccess.get_sha256(path))
	g.ui.side_trip=false
	tap(KEY_E)
	assert(not g.read.has("frequency") and not g.saves.read_page("duty").read.has("frequency"))
	click(t.body(u)*Vector2(-318,-76))
	assert(t.quality<.1 and t.playing==-1)
	tap(KEY_E)
	assert(not g.read.has("frequency"))
	await snap("hearing_noise")
	click(t.body(u)*Vector2(-268,-82))
	assert(t.playing==0)
	tap(KEY_SPACE)
	tap(KEY_E)
	assert(g.read.frequency==1)
	for i in 11:tap(KEY_S)
	assert(s.volume==0 and AudioServer.is_bus_mute(0))
	tap(KEY_W)
	assert(s.volume==1 and not AudioServer.is_bus_mute(0))
	click(t.body(u)*(t.GAIN+Vector2.UP*34))
	assert(s.volume==5)
	click(t.body(u)*Vector2(65,34))
	assert(not s.score_on)
	tap(KEY_M)
	assert(s.score_on)
	for i in 4:tap(KEY_W)
	await snap("hearing_chosen")
	tap(KEY_ESCAPE)
	assert(u.paused and not t.active and not s.noise.playing and not s.listener.playing)
	tap(KEY_ESCAPE)
	assert(not u.paused)
	tap(KEY_F8)
	assert(t.active and t.playing==1 and u.paused)
	click(u.size*.5+Vector2(580,-370))
	assert(not t.active)
	tap(KEY_ESCAPE)
	tap(KEY_B)
	assert(u.journal.opened)
	var found=false
	for j in u.journal.entries.size():
		if u.journal.entries[j][5]=="fm":
			found=true
			u.journal.cursor=j
			await snap("listen_kept")
	assert(found)
	tap(KEY_B)
	assert(not u.journal.opened)
	u.final=true
	assert(s.program(g)=="credits1")
	await wait_frames(9)
	if s.allowed:assert(s.track==1 and s.deck[s.slot].playing)
	print("RADIO_PASS ",s.program(g)," ",s.allowed)
	await g.shutdown()
