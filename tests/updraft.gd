extends SceneTree
const Flow=preload("res://scripts/play/airflow.gd")
var g
var flight
var a
var photos=false
var b
func _initialize():call_deferred("run")
func button(code,down):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=down
	g._input(ev)
func key(code):
	button(code,true)
	button(code,false)
func snap(id,ticks=3):
	for i in ticks:await physics_frame
	if photos:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.test/"+id+".png")
		print("GLIDE_VIEW ",id)
func look_at_item(id,pos):
	g.place(a+pos,g.spots[id][0])
	for i in 2:await physics_frame
	assert(g.active==id)
func dismiss():
	for j in 17:
		if g.locked:
			await physics_frame
			continue
		if g.ui.caption=="":break
		key(KEY_E)
	assert(g.ui.caption=="")
func visit(id,pos):
	await look_at_item(id,pos)
	key(KEY_E)
	await dismiss()
func fold():
	await visit("folding",Vector3(.316,0,1.558))
	assert(g.ui.game==flight and flight.state=="desk" and flight.wing.visible)
func pass_mark(point):
	for i in 1396:
		if flight.state=="land":return
		if flight.state=="air" and -flight.model.p.z>=point:return
		await physics_frame
	push_error("plane did not reach "+str(point))
	quit(1)
func back():
	for i in 215:
		if not g.ui.game:break
		await physics_frame
	assert(not g.ui.game and not g.focusing and not flight.wing.visible)
	await dismiss()
	assert(g.phase=="stand")
func test_flights():
	var route={}
	for rate in [30,60,120]:
		for cmd in [[-1.,1.,false],[1.,1.,false],[0.,1.,false],[0.,.0,false],[.0,-1.,false],[0.,.0,true]]:
			var model=Flow.new()
			model.reset(0.)
			for frame in range(25*rate):
				model.advance(1./rate,cmd[0],cmd[1],cmd[2])
				if model.out!="":break
			assert(model.out!="" and model.path.size()<=38 and model.p.is_finite())
			if cmd[2]:assert(model.out=="north" and model.together)
			route[model.out]=true
			print("FLIGHT_MODEL ",rate," ",cmd," ",model.out," ",model.p)
	assert(route.size()==5)
	# Sweep both sides of the low-flight limit. An interrupted dive must
	# not come to an abrupt halt in midair or land in a tree.
	var fallen=0
	var above=0
	for tick in range(0,93):
		var plane=Flow.new()
		plane.reset(-.791 if tick%2==1 else .439)
		for i in 1580:
			var last=plane.p
			plane.advance(1./60.,sin(tick*.122),1. if i<tick*7 else -.346,false)
			assert(last.distance_to(plane.p)<.389 and plane.p.is_finite())
			if plane.out!="":break
		assert(not plane.out.is_empty() and plane.path.size()<=38)
		if plane.cleared:
			above+=1
			assert(-plane.p.z>=plane.FAR and plane.p.y>=16.798)
		elif plane.out=="grass":
			if -plane.p.z>63.:fallen+=1
			assert(is_equal_approx(plane.p.y,.072) and -plane.p.z<66.)
		else:assert(plane.out=="seat" and is_equal_approx(plane.p.y,.831))
	assert(fallen>0 and above>0)
	print("WALL_PASS ",fallen," ",above)
func run():
	photos=DisplayServer.get_name()!="headless"
	test_flights()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.preview(g,"stand")
	g.saves.prefix="user://afterclass06_test_air_"
	g.ui.side_trip=false
	g.saves.save(g)
	g.ui.hint_time=0.
	g.ui.dot=false
	flight=g.pe.game
	a=g.pe.P
	b=g.pe.field
	await snap("stand_open",21)
	g.ui.date_time=0.
	g.ui.dot=true
	await visit("oldbib",Vector3(7.169,0,1.67))
	assert(not b.pieces.OldNumber.visible)
	await visit("racquet",Vector3(-4.27,0,2.343))
	await look_at_item("shuttle",Vector3(-4.149,0,.779))
	g.eye.fov=37.
	await snap("stand_shuttle",2)
	key(KEY_E)
	await dismiss()
	await visit("signout",Vector3(-3.426,0,3.684))
	await visit("invite",Vector3(-.119,0,1.697))
	await fold()
	await snap("air_fold",25)
	key(KEY_F)
	await back()
	assert(not g.read.has("flight"))
	await fold()
	key(KEY_E)
	await pass_mark(7.)
	await snap("air_takeoff")
	key(KEY_ESCAPE)
	var frozen=flight.model.p
	assert(paused)
	await snap("air_pause",5)
	assert(flight.model.p==frozen and g.ui.pass_card.stamp=="高三（三）班")
	key(KEY_ESCAPE)
	await pass_mark(25.)
	await snap("air_desks")
	await pass_mark(39.)
	await snap("air_grid")
	await pass_mark(57.)
	await snap("air_title")
	await pass_mark(69.)
	await snap("air_leaves")
	await pass_mark(82.)
	await snap("air_train")
	await pass_mark(101.)
	await snap("air_reach")
	await back()
	var data=g.saves.read_page("stand")
	assert(data.read.flight=="north" and data.read.alongside and data.read.glide_line==g.read.glide_line)
	key(KEY_B)
	await snap("air_page",17)
	key(KEY_ESCAPE)
	key(KEY_M)
	g.ui.leaf=7
	g.ui.atlas.branch=3
	await snap("air_map",10)
	key(KEY_ESCAPE)
	assert(not g.ui.paused and not g.ui.album and not g.ui.journal.opened)
	key(KEY_X)
	assert(g.west.active and not b.root.visible)
	key(KEY_X)
	assert(not g.west.active and b.root.visible and g.pe.running)
	await fold()
	key(KEY_SPACE)
	await pass_mark(105.)
	await snap("air_land")
	await back()
	assert(g.read.flight=="seat" and g.read.sortie==2)
	await fold()
	button(KEY_SPACE,true)
	for tick in 1394:
		if flight.state=="land":break
		flight.steer=1.
		await physics_frame
	button(KEY_SPACE,false)
	await snap("air_train_right")
	await back()
	assert(g.read.flight=="train" and g.read.sortie==3)
	await fold()
	button(KEY_SPACE,true)
	for tick in 1394:
		if flight.state=="land":break
		flight.steer=-1.
		await physics_frame
	button(KEY_SPACE,false)
	await snap("air_home")
	await back()
	assert(g.read.flight=="water")
	await look_at_item("stand",Vector3(-1.44,0.,3.647))
	key(KEY_E)
	for tick in 103:
		if g.phase=="bags":break
		if not g.locked:key(KEY_E)
		await physics_frame
	assert(g.phase=="bags" and g.night.running and not b.root.visible and g.eye.far==98.)
	assert(g.saves.read_page("bags").read.flight=="water" and g.read.sortie==4)
	print("UPDRAFT_PASS ",g.read.sortie," ",g.read.flight)
	g.score.stop()
	quit()
