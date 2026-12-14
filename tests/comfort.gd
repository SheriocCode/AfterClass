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
	assert(u.dim_flash and not g.score.can_write)
	tap(KEY_ESCAPE)
	tap(KEY_F)
	for j in 46:await process_frame
	assert(u.paused and c.position>.98)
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
		for dx in [24,-25,-25,24]:
			click(c.hinge(u)*(c.setting_zone(n).get_center()+Vector2(dx,18)))
			assert([u.film,u.bob][n]==(dx<0))
	tap(KEY_F9)
	tap(KEY_ESCAPE)
	assert(not paused and not u.dim_flash)
	var temp=g.get_script().new()
	temp.preview_save=true
	root.add_child(temp)
	temp.score.copy_preferences(g,temp)
	assert(not temp.ui.dim_flash and not temp.bob and not temp.ui.film and temp.ui.sensitivity==u.sensitivity)
	temp.queue_free()
	await process_frame
	tap(KEY_F9)
	assert(u.dim_flash)
	print("COMFORT_PASS ",u.burst()," ",u.sensitivity)
	await g.shutdown()
