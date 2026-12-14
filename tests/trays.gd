extends SceneTree
var g
var v
func _initialize():call_deferred("run")
func tap(code):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	g._input(ev)
func shoot(id,n=14):
	for i in n:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("FOOD ",id)
func flick(id,x,z):
	g.place(v.CENTER+Vector3(x,0,z),g.spots[id][0])
	g.update_target()
	assert(g.active==id)
	tap(KEY_E)
func next():
	for i in 19:
		if g.ui.caption=="":break
		tap(KEY_E)
	assert(not g.ui.game)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.preview(g,"breakfast")
	v=g.meal
	g.ui.hint_time=0.
	await shoot("lunchroom",31)
	g.ui.date_time=0.
	flick("washup",7.731,5.418)
	await shoot("foundcard")
	tap(KEY_E)
	await shoot("meal_tape",51)
	next()
	flick("lostlist",7.451,8.083)
	await shoot("wall_price")
	next()
	flick("twocents",-9.,-4.307)
	await shoot("weekend")
	next()
	for id in v.PLACES:
		var dest=v.SEATS[v.PLACES.find(id)]
		flick(id,dest.x,dest.z-1.259)
		await shoot("class_"+id)
		next()
	flick("griddle",-5.565,-4.024)
	await shoot("stall")
	for i in range(5):tap(KEY_E)
	await shoot("price")
	next()
	await shoot("walkfood")
	tap(KEY_H)
	await shoot("tray_guide")
	assert(v.tip_id=="hairpin")
	tap(KEY_H)
	assert(v.tip_id=="abacus")
	for n in 13:
		g.player.rotate_y(.309)
		await physics_frame
	assert(v.spill>.05 and v.nodes.Spilled.visible)
	await shoot("soup_spill")
	print("SPILL_PASS ",v.spill)
	g.ui.hint_time=0.
	g.place(v.CENTER+Vector3(-.403,0,-1.15),v.CENTER+Vector3(-5.86,.93,.528))
	await shoot("meal_turn")
	assert(v.carrying)
	flick("hairpin",-6.134,-.834)
	await shoot("splits")
	next()
	assert(v.place==0 and not v.carrying)
	await shoot("breakfast_done")
	tap(KEY_B)
	await shoot("tray_note")
	tap(KEY_B)
	print("SOUP_OK")
	await g.shutdown()
