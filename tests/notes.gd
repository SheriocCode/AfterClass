extends SceneTree
# Exercise prop interactions without mutating a real save.
var g
func _initialize():call_deferred("run")
func snap(id,n=13):
	for i in n:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("FIELD_VIEW ",id)
func tap(code):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	g._input(ev)
func click(pos):
	var ev=InputEventMouseButton.new()
	ev.position=pos
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	g._input(ev)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.preview(g,"duty")
	var u=g.ui
	u.hint_time=0.
	u.journal_tip=0.
	u.date_time=0.
	g.place(Vector3(1.24,0,3.715),g.spots.westdoor[0])
	await snap("blue_pass",36)
	assert(g.active=="westdoor")
	for id in ["pinhole","relay","lanyard"]:
		g.place(Vector3(-1.233 if id!="relay" else 1.21,0,3.711),g.spots[id][0])
		g.update_target()
		assert(g.active==id)
		tap(KEY_E)
		await snap("poster_"+id)
		for i in 9:
			if u.caption=="":break
			tap(KEY_E)
		assert(g.phase=="duty" and not g.focusing)
	for row in g.report.LINES.rush:
		if row is String and row.contains("|"):
			var split=row.split("|")
			u.remember(split[0],split[1])
	tap(KEY_TAB)
	await snap("rewound",30)
	var logbook=u.replay
	click(u.size*.5+logbook.buttons[0])
	assert(logbook.first<g.ui.history.size()-8)
	click(u.size*.5+logbook.buttons[2])
	click(u.size*.5+logbook.group_at(1).get_center())
	assert(logbook.group==1)
	click(u.size*.5+logbook.Leaf+logbook.line_at(2).get_center())
	assert(g.read.underline==logbook.picked)
	await snap("her_line",40)
	click(u.size*.5+logbook.buttons[3])
	assert(not paused and not u.log_open)
	g.night.enter(g,"walkout")
	g.set_phase("walkout",false)
	u.date_time=0.
	g.place(g.night.HERE+Vector3(.216,0,.076),g.night.HERE+g.night.PANE)
	await snap("their_side",92)
	tap(KEY_ESCAPE)
	await snap("night_pass",21)
	tap(KEY_ESCAPE)
	tap(KEY_E)
	assert(u.game==g.night)
	await snap("signal_window",48)
	click(u.size*.5)
	await snap("one_knock",24)
	click(u.size*.5)
	await snap("answer_knock",51)
	await snap("reunion",65)
	assert(g.read.has("returned_signal"))
	for i in 30:
		if u.caption=="":break
		tap(KEY_E)
	assert(g.phase=="walkout")
	tap(KEY_B)
	await snap("quoted_line",22)
	tap(KEY_A)
	await snap("their_pass",20)
	tap(KEY_B)
	u.final=true
	u.epilogue="上坡"
	u.postscript="一盒空白带。盒脊上，工工整整写着每个人的名字。"
	await snap("takehome")
	print("FIELD_PASS")
	await g.shutdown()
