extends "res://tests/byway.gd"
const Cold=preload("res://scripts/play/cold_pipe.gd")
const O=preload("res://scripts/world/blue_room.gd").ORIGIN
const STOOL=O+Vector3(3.309,.0,-1.218)

func try_bad_data():
	assert(Cold.valid({}) and Cold.valid({"tile_elbow":true}))
	var page={"tile_elbow":true,"pipe_kept":"wind","pipe_taps":[]}
	assert(Cold.valid(page))
	for bad in [{},{"pipe_pose":Vector2(INF,.0)},{"pipe_kept":"roof"},{"pipe_kept":1},{"pipe_later":null},{"pipe_later":"loft_roof","loft_roof":true},{"pipe_later":"loft_meter"},{"tile_elbow":2},{"pipe_print":PackedByteArray([1])},{"pipe_print":0},{"tile_elbow":false}]:
		if bad.is_empty():continue
		assert(not Cold.valid(page.merged(bad,true)))
	for bad in [1,"",["a"],[[0,1]],[[9,0]],[[.0,0]],[[0,0],[2,0]],[[1,0],[1,2300]]]:
		assert(not Cold.valid(page.merged({"pipe_taps":bad},true)))
	assert(not Cold.valid({"pipe_pose":Vector2(62.,0.),"pipe_taps":[]}))
	assert(Cold.valid({"pipe_pose":Vector2.ZERO,"pipe_taps":[[2,0],[1,411]]}))

func stand():
	g.place(STOOL,g.spots.tile_elbow[0])
	await skip(7)
	assert("tile_elbow" in g.offered() and g.active=="tile_elbow",g.active)

func start():
	tap(KEY_E)
	await talk()
	assert(g.focusing and u.game==g.pantry.spring and not u.dot)
	await skip(7)

const WINTER={
	"cuff":Vector3(6.278,5.96,.238),"basin":Vector3(1.04,4.47,-2.482),
	"cat":Vector3(-1.05,1.49,-2.54),"kite":Vector3(-1.052,4.47,-2.48),
	"wheel":Vector3(5.312,.0,9.532),"bird":Vector3(-.433,.0,3.257),
	"wind":Vector3(-1.184,5.96,3.128)}

func shed():
	await jump(9)
	var here=g.north.P+Vector3(-4.485,.0,-7.358)
	g.place(here,g.spots.husk_pipe[0])
	await skip(6)
	assert("husk_pipe" in g.offered())
	aim("husk_pipe",g.player.position)
	tap(KEY_E)
	await talk()
	assert(g.read.husk_pipe)

func visit_landing(kept):
	var id=Cold.Reply.WHERE[kept][0]
	assert(id in g.offered(),"Not offered at "+str(id))
	var start=g.loft.P+WINTER[kept]
	g.place(start,g.spots[id][0])
	await skip(6)
	aim(id,g.player.position)
	tap(KEY_E)
	await talk()
	await skip(4)
	assert(g.read.get(id) and not g.focusing)
	if not g.read.has("pipe_kept"):return
	assert(g.read.pipe_later==id and Cold.valid(g.read))
	assert(Cold.Reply.waiting(g.read)=="")
	var spoken=Cold.Reply.LINES[kept].filter(func(row):return not row.begins_with("!"))
	assert(u.history.any(func(row):return row[1]==spoken[-1].get_slice("|",1)),"No reply for "+str(kept))
	assert(g.saves.read_page("halfstorey").read.pipe_later==id)
	assert(u.pocket.pin.is_empty())

func invitation(kept):
	assert(family.invitation()=="halfstorey")
	if other:
		mouse(family.sketch.fit(u)*family.NEXT_VISIT.get_center())
	else:tap(KEY_ENTER)
	await after("halfstorey")
	await talk()
	assert(g.read.pipe_kept==kept and not g.read.has("pipe_later"))
	assert(u.pocket.pin.get("tag")==Cold.Reply.WHERE[kept][0])
	await visit_landing(kept)
	tap(KEY_J)
	tap(KEY_F)
	assert(family.sketch.current_leaf()=="tube" and family.invitation()=="")
	assert(family.sketch.leaves[family.sketch.page].rows[-1]==Cold.Reply.WHERE[kept][3])
	await snap("pipe_later_"+kept)
	tap(KEY_J)
	tap(KEY_J)
	assert(not paused)

func reverse_order():
	await jump(10)
	await talk()
	await visit_landing("wind")
	await shed()
	await jump(4)
	await stand()
	await start()
	tap(KEY_TAB)
	await skip(20)
	tap(KEY_X)
	await talk()
	assert(g.read.has("pipe_pose") and g.read.pipe_taps.is_empty())
	await start()
	var movement=InputEventMouseMotion.new()
	movement.relative=Vector2(6702,-4034)
	g._input(movement)
	tap(KEY_SPACE)
	await skip(10)
	tap(KEY_E)
	await skip(30)
	await talk()
	assert(g.read.pipe_kept=="wind" and g.read.has("loft_meter"))
	assert(u.history.any(func(row):return row[1].contains("敲早了")))
	tap(KEY_J)
	tap(KEY_F)
	await invitation("wind")
	print("SPRING_REVERSE_PASS unplayed knock, early winter, daylight moon")
	await g.shutdown()

func visit_all():
	# Every other route checks a real point and the persisted record. Even
	# if we visited it on January 1 before making the summer photograph.
	for kept in WINTER:
		if kept=="cat":continue
		var id=Cold.Reply.WHERE[kept][0]
		g.read.erase("pipe_later")
		g.read["pipe_kept"]=kept
		g.read.erase("pipe_print")
		g.read[id]=true
		await visit_landing(kept)
	print("SPRING_LINKS_PASS 7")

func test():
	try_bad_data()
	root.size=Vector2i(1280,720)
	spawn()
	g.last_bus.install(g)
	await frames()
	if other:
		await reverse_order()
		return
	await jump(4)
	var home=g.player.transform
	var tube=g.pantry.spring
	var v=g.north.land
	var afternoon=v.dusk
	await stand()
	await start()
	assert(g.player.position.distance_to(STOOL)<.05)
	tap(KEY_F)
	await skip(25)
	await snap("pipe_yard")
	assert(tube.open==1.)
	tap(KEY_F)
	await skip(20)
	await snap("pipe_mittens")
	key(KEY_UP)
	await skip(7)
	key(KEY_UP,false)
	assert(tube.aim_at.y>6.)
	tap(KEY_SPACE)
	await skip(9)
	tap(KEY_SPACE)
	var turn=tube.aim_at
	key(KEY_RIGHT)
	tap(KEY_ESCAPE)
	await frames()
	assert(paused and tube.keys.is_empty() and tube.aim_at==turn)
	key(KEY_RIGHT,false)
	tap(KEY_ESCAPE)
	tap(KEY_X)
	await talk()
	assert(not g.focusing and not u.game and not tube.land.root.visible)
	assert(g.read.pipe_pose==turn and g.read.pipe_taps.size()==2 and not g.read.has("tile_elbow"))
	assert(g.saves.read_page("apricot").read.pipe_pose==turn)
	assert(absf(afternoon-v.dusk)<.015)
	await jump(7)
	tap(KEY_J)
	tap(KEY_H)
	assert(family.where()=="apricot" and family.corners[family.fold].id=="coldtube")
	await snap("pipe_fold")
	tap(KEY_E)
	await after("apricot")
	assert(g.player.transform.origin.distance_to(home.origin)<.15 and u.pocket.pin.tag=="tile_elbow")
	await stand()
	var eyes=g.eye.transform
	var foot=g.player.transform
	var fov=g.eye.fov
	await start()
	tube=u.game
	assert(tube.aim_at==turn and tube.hits==g.read.pipe_taps)
	# A resumed activity has both a draft and a provisional trigger.
	# Tuning the end credits must not promote the trigger to a completed scene.
	tap(KEY_F8)
	await frames(37)
	var radio=u.pass_card.tuner
	assert(paused and radio.active)
	tap(KEY_SPACE)
	tap(KEY_E)
	var saved=g.saves.read_page("apricot")
	assert(not g.saves.recovered and saved.read.frequency==radio.mark and radio.mark>=0)
	assert(saved.read.pipe_pose==turn and not saved.read.has("tile_elbow") and Cold.valid(saved.read))
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	assert(not paused and u.game==tube and g.read.tile_elbow)
	print("PANE_RADIO_PASS ",saved.read.frequency)
	var seen=[]
	for j in 6:
		tap(KEY_TAB)
		await skip(62)
		assert(tube.land.nearest(tube.aim_at)==j)
		if j%2==0:
			mouse(Vector2(602,390))
			mouse(Vector2(602,390),false)
		else:tap(KEY_SPACE)
		assert(tube.heard==j)
		await skip(14)
		seen.append(tube.hits[-1][0])
		await snap("pipe_"+tube.Story.THINGS[j])
	var movement=InputEventMouseMotion.new()
	movement.relative=Vector2(-5080,-5681)
	g._input(movement)
	assert(tube.aim_at==Vector2(-54.,42.))
	tap(KEY_SPACE)
	assert(tube.hits.back()[0]==6)
	await skip(12)
	tap(KEY_R)
	assert(tube.hits.is_empty())
	for j in 14:
		if j in [0,7,13]:
			tap(KEY_TAB)
			await skip(60)
		tap(KEY_SPACE)
		await skip(8 if j%2==0 else 13)
	assert(tube.hits.size()==12 and Cold.Knock.valid(tube.hits))
	var final=tube.Story.THINGS[tube.land.nearest(tube.aim_at)]
	assert(final=="cat")
	tap(KEY_F)
	await skip(22)
	tap(KEY_E)
	tap(KEY_ESCAPE)
	await frames()
	assert(paused and u.game and not g.read.has("pipe_kept"))
	tap(KEY_ESCAPE)
	await skip(55)
	await talk()
	assert(g.read.pipe_kept==final and not g.read.has("pipe_pose") and g.read.pipe_taps==tube.hits)
	assert(Cold.valid(g.read) and g.saves.read_page("apricot").read.pipe_kept==final)
	assert(g.eye.transform.is_equal_approx(eyes) and g.player.transform.is_equal_approx(foot) and is_equal_approx(g.eye.fov,fov))
	if hardware:
		assert(g.read.pipe_print.size()==Cold.SIZE*Cold.SIZE*3)
		assert(g.saves.read_page("apricot").read.pipe_print==g.read.pipe_print)
	tap(KEY_J)
	assert(family.corners.is_empty())
	tap(KEY_F)
	var album=family.sketch
	assert(album.current_leaf()=="tube")
	await snap("pipe_kept")
	tap(KEY_Z)
	await frames()
	tap(KEY_X)
	await frames()
	if hardware:
		assert(album.remembered.get_width()==Cold.SIZE)
		tap(KEY_P)
		await frames()
		assert(album.last_print!="" and FileAccess.file_exists(album.last_print))
	tap(KEY_C)
	assert(album.current_leaf()=="empty" and not album.remembered)
	tap(KEY_C)
	assert(album.current_leaf()=="tube" and album.source.pipe_taps==tube.hits)
	if hardware:assert(album.remembered.get_width()==Cold.SIZE)
	await invitation(final)
	await shed()
	assert(g.read.pipe_kept==final and g.read.pipe_later=="loft_roof")
	assert(u.history.any(func(row):return row[1].contains("膝盖上点")))
	await jump(10)
	await talk()
	await visit_all()
	print("SPRING_PASS ",seen," ",final," folded and answered ",g.read.pipe_taps.size())
	await g.shutdown()
