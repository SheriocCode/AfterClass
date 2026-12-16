extends "res://tests/byway.gd"

const POS={
	"fair_rope":[-.114,8.409],"fair_hang":[.338,7.527],"fair_sugar":[.575,6.889],
	"fair_buns":[-4.312,7.692],"fair_red":[-1.244,3.364],"fair_shoes":[-4.83,3.049],
	"fair_cane":[-3.652,1.471],"fair_kite":[1.082,1.678],"fair_pole":[3.212,6.819],
	"fair_gate":[.081,-10.61],"fair_sand":[-1.732,-16.092],"fair_tree":[2.652,-15.738],
	"fair_light":[2.105,-14.763],"fair_millet":[-.736,-19.927],"fair_seat":[-1.347,-19.582],"oldfair":[.621,-19.592]}
var day
var table
var land

func face(id):
	print("LOOK ",id)
	assert(id in g.offered(),"Missing "+id)
	var p=POS[id]
	var at=day.P+Vector3(p[0],land.height(p[1]),p[1])
	g.place(at,g.spots[id][0]+Vector3.UP*(1.58-land.EYE))
	g.eye.position.y=land.EYE
	await skip(5)
	g.update_target()
	assert(g.active==id,"Aim "+id+" got "+g.active)

func play(id):
	await face(id)
	tap(KEY_E)
	await talk()

func drag(point):
	var e=InputEventMouseMotion.new()
	e.position=point
	g._input(e)

func snap(tag):
	if not hardware:return
	for j in 6:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/fair_"+tag+".png")==OK)

func balance():
	await play("fair_pole")
	assert(table.mode=="hangup" and u.game==table and land.held)
	tap(KEY_E)
	assert(table.ttl>1. and u.game==table)
	tap(KEY_D)
	tap(KEY_ESCAPE)
	var clock=table.t
	tap(KEY_D)
	await skip(13)
	assert(paused and table.t==clock and table.grooves==[7,8])
	tap(KEY_ESCAPE)
	tap(KEY_X)
	assert(not u.game and not land.held and "fair_pole" in g.offered())
	await play("fair_pole")
	await skip(36)
	await snap("hang")
	if other:
		tap(KEY_F)
	else:
		mouse(table.knots[4])
		drag(table.knots[2])
		mouse(table.knots[2],false)
		mouse(table.knots[11])
		mouse(table.knots[11],false)
		assert(table.grooves==[6,9])
		await skip(83)
		assert(absf(table.tilt)<.004)
		await snap("level")
		tap(KEY_E)
	await talk()
	assert(g.read.fair_load==("two" if other else "even"))
	assert(land.parts.BlueLoad.visible!=other)
	assert(not land.held and not u.game and table.valid(g.read))
	assert(table.imbalance([4,6])==0 and table.imbalance([6,9])==0)
	assert(not table.valid({"fair_load":"even","fair_left":8,"fair_right":6}))
	assert(not table.valid({"fair_load":"two","fair_left":5.2,"fair_right":9}))

func glints():
	await play("fair_light")
	assert(table.mode=="catch" and u.game==table)
	key(KEY_A)
	await skip(24)
	tap(KEY_ESCAPE)
	key(KEY_A,false)
	var clamped=table.centre
	await skip(15)
	assert(paused and table.centre==clamped)
	tap(KEY_ESCAPE)
	await skip(12)
	assert(table.centre==clamped and table.held.is_empty())
	tap(KEY_X)
	assert("fair_light" in g.offered() and not land.skirt.visible)
	await play("fair_light")
	await skip(12)
	await snap("shine")
	for i in (1 if other else 3):
		if other:
			for j in 4:tap(KEY_W)
			for j in 2:tap(KEY_D)
			tap(KEY_E)
		else:
			var point=g.eye.unproject_position(land.P+land.lights[i].position)
			assert(Rect2(Vector2.ZERO,u.size).has_point(point),"glint "+str(i)+" at "+str(point)+" in "+str(u.size))
			drag(point)
			await skip(2)
			assert(i==table.chosen)
			mouse(point)
			mouse(point,false)
		assert(table.caught.size()==i+1)
		await skip(11)
		if i==1:await snap("tin")
	if other:tap(KEY_F)
	await skip(78)
	await talk()
	assert(not land.held and not u.game and u.options.size()==2)
	assert(not g.read.has("fair_light") and table.valid(g.read))
	g.saves.remember_walk(g)
	var prior=g.saves.read_page("oldfair")
	assert(prior and not prior.read.has("fair_spots") and not prior.read.has("fair_light"))
	await snap("gift")
	tap(KEY_2 if other else KEY_1)
	await talk()
	assert(g.read.fair_keep==("nap" if other else "sis"))
	assert(g.read.fair_spots==(1 if other else 3))
	assert(land.mounts.filter(func(n):return n.visible).size()==g.read.fair_spots)
	assert(table.valid(g.read) and not table.valid({"fair_spots":4,"fair_keep":"sis"}))
	assert(not table.valid({"fair_spots":2}) and not table.valid({"fair_keep":"nap"}))
	var page=g.saves.read_page("oldfair")
	assert(page and page.read.fair_keep==g.read.fair_keep and page.read.fair_load==g.read.fair_load)
	var restored=Game.new()
	restored.preview_save=true
	root.add_child(restored)
	restored.testing=true
	restored.saves.prefix=PREFIX
	restored.saves.restore_data(restored,page)
	assert(restored.fair.land.running and restored.read.fair_keep==g.read.fair_keep)
	assert(restored.fair.land.parts.BlueLoad.visible!=other)
	assert("fair_light" not in restored.offered() and "fair_pole" not in restored.offered())
	restored.queue_free()
	await frames()

func test():
	spawn()
	g.set_process_input(false)
	g.saves.preview(g,"oldfair")
	u.side_trip=false
	g.saves.save(g)
	day=g.fair
	land=day.land
	table=day.game
	await skip(16)
	assert(land.running and absf(g.eye.position.y-land.EYE)<.02)
	await snap("start")
	tap(KEY_N)
	await frames(17)
	assert(u.album and u.atlas.near.active and u.atlas.near.slots.size()>=POS.size())
	await snap("map")
	tap(KEY_ESCAPE)
	var start=g.player.position
	tap(KEY_X)
	assert(g.west.active and not land.root.visible)
	tap(KEY_X)
	assert(not g.west.active and land.root.visible and g.player.position.distance_to(start)<.004)
	for id in ["fair_rope","fair_hang","fair_sugar","fair_buns","fair_red","fair_shoes","fair_cane","fair_kite"]:await play(id)
	assert(not land.parts.CaneFound.visible)
	await balance()
	for id in ["fair_gate","fair_sand","fair_tree"]:await play(id)
	await glints()
	for id in ["fair_millet","fair_seat","oldfair"]:await play(id)
	assert(g.town.lane.entered and g.phase=="longstreet" and not land.running)
	for id in day.TARGETS:assert(g.read.has(id))
	for track in land.streams:assert(not track.playing)
	assert(u.history.any(func(h):return h[1].contains("大拇指按出来")))
	print("FAIR_PASS ",POS.size()," places, ",g.read.fair_load," ",g.read.fair_keep," ",g.read.fair_spots)
	await g.shutdown()
