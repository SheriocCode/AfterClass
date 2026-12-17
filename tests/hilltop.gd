extends SceneTree
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_hilltop_"
var g
var u
var day
var table
var lane
var hardware=DisplayServer.get_name()!="headless"

func _initialize():call_deferred("test")

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	day=g.field
	table=day.game
	lane=day.land

func key(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	g._input(e)

func mouse(point,down=true):
	var e=InputEventMouseButton.new()
	e.position=point
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	g._input(e)

func frames(n=7):
	for k in n:await process_frame

func snap(tag):
	if not hardware:return
	for i in 7:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/hilltop_"+tag+".png")==OK)

func aim(id,pos):
	g.place(pos,g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Aim "+id+": "+str(g.active))

func tap(k):
	key(k)
	key(k,false)

func talk():
	for j in 74:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		tap(KEY_E)
	assert(false,"Unending dialogue")

func skip(n):
	for j in n:await physics_frame


const POS={
	"field_furrow":[-3.36,3.076],"field_bag":[-6.997,2.118],"field_berry":[4.346,-1.788],
	"field_cycle":[-1.951,-7.281],"field_paper":[-8.899,-3.342],"field_dad":[-6.268,-5.486],
	"field_corn":[4.292,3.338],"field_cup":[-5.743,-5.381],"field_shoe":[7.481,2.618],
	"field_coals":[-7.718,-3.235],"field_hamlet":[7.123,-8.169],"backhill":[.886,-6.439]}

func play(id):
	print("FIELD LOOK ",id)
	assert(id in g.offered(),"Missing "+id)
	var obj=g.spots[id][0]
	var pt=day.P+Vector3(POS[id][0],.0,POS[id][1])
	g.place(pt,obj+Vector3.UP*(1.58-lane.HEIGHT))
	g.eye.position.y=lane.HEIGHT
	await skip(4)
	g.update_target()
	assert(g.active==id,"Aim "+id+" found "+g.active)
	tap(KEY_E)
	await talk()

func dig():
	await play("field_furrow")
	assert(u.game==table and table.mode=="dig")
	await skip(21)
	await snap("roots")
	tap(KEY_E)
	await skip(4)
	tap(KEY_ESCAPE)
	var held=lane.marks[1].position
	await frames(6)
	assert(lane.marks[1].position==held and paused)
	tap(KEY_ESCAPE)
	mouse(table.nibs[2])
	mouse(table.nibs[2],false)
	await skip(41)
	await snap("marble")
	tap(KEY_F)
	await talk()
	assert(not u.game and not g.focusing)
	var saved=g.saves.read_page("backhill")
	assert(saved.read.field_loam==6 and lane.marks[0].visible and not lane.marks[1].visible)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[saved]
	g.saves.resume(g)
	assert(not lane.marks[2].visible and g.phase=="backhill")
	await play("field_furrow")
	for k in 10:
		tap(KEY_E)
		await skip(4)
	await skip(49)
	assert(table.stage=="found")
	await snap("all")
	tap(KEY_E)
	await talk()
	assert(g.read.field_loam==4095 and not "field_furrow" in g.offered())
	assert(not table.valid({"field_loam":4096}) and not table.valid({"field_loam":-1}))

func bake():
	await play("field_coals")
	tap(KEY_RIGHT)
	assert(table.aim==2)
	tap(KEY_E)
	await skip(34)
	tap(KEY_X)
	await talk()
	assert(not u.game and not g.read.has("field_coals") and not g.read.has("field_hot"))
	await play("field_coals")
	mouse(table.nibs[0])
	mouse(table.nibs[0],false)
	assert(table.aim==0)
	await skip(72)
	await snap("smoke")
	assert(table.heat[0]==1.)
	tap(KEY_ESCAPE)
	tap(KEY_RIGHT)
	tap(KEY_ESCAPE)
	assert(table.turn==0)
	for k in 3:
		tap(KEY_RIGHT)
		await skip(96)
	assert(table.stage=="crack")
	mouse(Vector2(552,374))
	var e=InputEventMouseMotion.new()
	e.position=Vector2(739,376)
	g._input(e)
	await skip(46)
	mouse(e.position,false)
	await skip(51)
	assert(table.stage=="split" and lane.parts.HalfRight.visible)
	await snap("break")
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2)
	await talk()
	assert(g.read.field_hot==0 and g.read.field_half=="her")
	var saved=g.saves.read_page("backhill")
	assert(saved.read.field_half=="her" and not lane.parts.Baked0.visible and not "field_coals" in g.offered())
	assert(not table.valid({"field_hot":-1}) and not table.valid({"field_hot":2}) and not table.valid({"field_hot":2,"field_half":"xxx"}))

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"backhill")
	u.side_trip=false
	await skip(26)
	assert(lane.running and g.phase=="backhill" and absf(g.eye.position.y-lane.HEIGHT)<.05)
	await snap("child")
	tap(KEY_N)
	await frames()
	assert(u.album and u.atlas.near.active and u.atlas.near.slots.size()>=POS.size())
	await snap("hillmap")
	tap(KEY_ESCAPE)
	await dig()
	await play("field_corn")
	g.place(day.P+Vector3(7.152,0.,2.456),day.P+lane.WATER+Vector3.UP*.981)
	await skip(79)
	assert(g.read.field_goose and lane.body.position.distance_to(lane.WATER)>.4)
	await snap("chase")
	for id in ["field_shoe","field_berry","field_hamlet","field_bag","field_paper","field_dad","field_cycle","field_cup"]:await play(id)
	await bake()
	await play("backhill")
	assert(g.phase=="homebus" and g.north.running and g.north.land.supper.root.visible)
	aim("homebus",g.supper.P+Vector3(-1.041,.0,14.69))
	tap(KEY_E)
	await talk()
	assert(u.game==g.supper.window)
	tap(KEY_X)
	await skip(141)
	assert(g.read.husk_wave=="shut")
	await talk()
	await skip(227)
	await talk()
	assert(g.phase=="studio" and not lane.running)
	aim("studio",g.studio.P+Vector3(-1.96,.0,2.897))
	tap(KEY_E)
	await talk()
	assert(g.phase=="peachyard")
	aim("peachyard",g.peach.P+Vector3(-.466,.0,3.232))
	tap(KEY_E)
	await talk()
	assert(g.phase=="dorm" and g.dorm.running and not lane.running and not g.town.lane.entered)
	for k in day.TARGETS:assert(g.read.has(k))
	assert(g.ui.history.any(func(row):return row[1].begins_with("你兜漏了。")))
	assert(g.ui.history.any(func(row):return row[1]=="嗯。甜的。"))
	assert(not lane.stream.playing and not lane.rustle.playing and not lane.glow.playing)
	print("HILLTOP_PASS ",POS.size()," places, a marble, 12 clods, 4 turns, goose, partial restore, home")
	await g.shutdown()
