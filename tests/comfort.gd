extends SceneTree
var g
func _initialize():call_deferred("run")
func tap(k):
	for state in [true,false]:
		var key=InputEventKey.new()
		key.pressed=state
		key.keycode=k
		g._input(key)

func click(pt):
	for state in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=state
		event.position=pt
		g._input(event)

func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.preview(g,"duty")
	var u=g.ui
	var c=u.pass_card
	assert(u.dim_flash and not u.large and not g.score.can_write)
	tap(KEY_ESCAPE)
	tap(KEY_F)
	for j in 46:await process_frame
	assert(u.paused and c.position>.98)
	tap(KEY_RIGHT)
	assert(c.focus_line==0)
	tap(KEY_ENTER)
	assert(u.large)
	tap(KEY_ENTER)
	assert(not u.large)
	tap(KEY_LEFT)
	assert(c.focus_line==-1 and c.reverse)
	click(c.hinge(u)*c.setting_zone(6).get_center())
	assert(u.large and c.reverse and u.paused)
	click(c.hinge(u)*c.choice(6,0))
	assert(u.large and c.reverse)
	tap(KEY_F10)
	assert(not u.large)
	tap(KEY_F10)
	click(c.hinge(u)*c.setting_zone(5).get_center())
	assert(not u.dim_flash and c.reverse and u.paused)
	u.flash=.74
	assert(u.burst()>.73)
	tap(KEY_F9)
	assert(u.dim_flash and c.reverse and u.paused and u.burst()<.09)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.test/comfortable.png")
	click(c.hinge(u)*c.setting_zone(0).get_center())
	click(c.hinge(u)*c.setting_zone(1).get_center())
	click(c.hinge(u)*c.setting_zone(3).get_center())
	assert(not u.bob and not u.film and u.sensitivity<1.)
	for n in 2:
		for half in [1,0,0,1]:
			click(c.hinge(u)*c.choice(n,half))
			assert([u.film,u.bob][n]==(half==0))
	tap(KEY_F9)
	tap(KEY_ESCAPE)
	assert(not u.paused and not u.dim_flash)
	var temp=g.get_script().new()
	temp.preview_save=true
	root.add_child(temp)
	temp.score.copy_preferences(g,temp)
	assert(not temp.ui.dim_flash and not temp.bob and not temp.ui.film and temp.ui.sensitivity==u.sensitivity and temp.ui.large)
	temp.queue_free()
	await process_frame
	tap(KEY_F9)
	assert(u.dim_flash)
	var words="……我妈每回就这么往这儿一坐。两只手攥着包带，勒得指头都白了。"
	var pair=u.press.wrap_line(words,u.press.hand,43,1189.)
	assert(pair.size()==2 and "".join(pair)==words and pair[1][0] not in "，。！")
	if DisplayServer.get_name()!="headless":
		u.who="陈小满"
		u.caption=words
		for j in 11:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.test/large_type.png")
	print("COMFORT_PASS ",u.burst()," ",u.sensitivity)
	await g.shutdown()
