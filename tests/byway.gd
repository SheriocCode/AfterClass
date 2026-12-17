extends SceneTree
const Game=preload("res://scripts/main.gd")
var PREFIX="user://afterclass06_test_byway_%s_%s_"%[OS.get_process_id(),Time.get_ticks_usec()]
var g
var u
var family
var driver=preload("res://tests/route.gd").new()
var other="--second" in OS.get_cmdline_user_args()
var hardware=DisplayServer.get_name()!="headless"

func _initialize():call_deferred("test")

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(true)
	g.saves.prefix=PREFIX
	g.locked=false
	bind_scene()

func bind_scene():
	g=current_scene
	g.set_process_input(true)
	u=g.ui
	family=u.home
	driver.g=g
	driver.tree=self
	driver.second=other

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
	assert(root.get_texture().get_image().save_png("res://.test/byway_"+tag+".png")==OK)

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



func after(page):
	await frames(6)
	bind_scene()
	assert(not paused and family.active and not family.opened and g.phase==page,"Expected "+page+", got "+g.phase)
	assert(g.saves.prefix==PREFIX+"bei_" and not u.side_trip)
	assert(g.read.lane_visits.has(page))
	print("BYWAY ",page)

func jump(n):
	if not family.opened:tap(KEY_J)
	assert(paused and family.opened and not family.letters)
	tap(KEY_G if n==14 else KEY_T if n==13 else KEY_K if n==12 else KEY_L if n==10 else (KEY_Y if n==11 else (KEY_0 if n==9 else KEY_1+n)))
	assert(family.idx==n)
	var page=family.DAYS[n]
	tap(KEY_E)
	await after(page)

func title():
	spawn()
	g.last_bus.install(g)
	await frames()
	assert(u.title and not family.opened)
	u.press.cursor=0
	tap(KEY_DOWN)
	assert(u.press.cursor==2)
	await snap("title")
	mouse(u.press.row(u,2).get_center())
	assert(paused and u.album)
	mouse(u.atlas.takeoff(u)*u.atlas.BYWAY.get_center())
	assert(paused and family.opened and family.idx==0 and not family.active)
	assert(family.memory.is_empty() and family.last=="")
	await snap("map")
	var reset=root.size
	var sizes=[Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)] if hardware else [reset]
	for v in sizes:
		if hardware:root.size=v
		await frames(4)
		var basis=family.sketch.fit(u)
		for i in range(1,11):
			var n=i%10
			var point=basis*family.sketch.hit(n).get_center()
			assert(Rect2(Vector2.ZERO,u.size).has_point(point))
			mouse(point)
			assert(family.idx==n and not family.swapped)
		mouse(basis*family.PAGE.get_center())
		assert(family.letters)
		await snap("empty"+str(v.x))
		tap(KEY_ESCAPE)
		assert(not family.letters and family.opened)
	tap(KEY_J)
	assert(not paused and u.title and not family.opened)
	if hardware:root.size=reset
	await frames()
	g.saves.restore(g,"bus")
	u.title=false
	g.read["margin"]="正篇"
	g.saves.save(g)
	tap(KEY_ESCAPE)
	assert(u.paused and 1 in u.pass_card.shown(u) and 6 not in u.pass_card.shown(u))
	await snap("pause")
	mouse(u.pass_card.zone(u,1).get_center())
	assert(u.album and not u.paused)
	mouse(u.atlas.takeoff(u)*u.atlas.BYWAY.get_center())
	assert(family.opened and not family.active and not u.paused)
	var original=g
	var here=g.player.transform
	mouse(family.sketch.fit(u)*family.BUTTON.get_center())
	await after("northyard")
	assert(g.origin==original and not g.read.has("margin"))
	assert(original.saves.read_page("bus").read.margin=="正篇")
	assert(original.saves.read_page("northyard").is_empty())
	tap(KEY_M)
	assert(u.album)
	await snap("chapter")
	mouse(u.atlas.takeoff(u)*u.atlas.BYWAY.get_center())
	assert(family.opened and not u.album)
	tap(KEY_ESCAPE)
	tap(KEY_BACKSPACE)
	await frames(6)
	bind_scene()
	assert(g==original and g.player.transform==here and not u.side_trip and not paused and g.read.margin=="正篇")
	tap(KEY_J)
	assert(family.stand==0 and family.last=="northyard")
	tap(KEY_R)
	await after("northyard")
	tap(KEY_J)
	tap(KEY_E)
	assert(not paused and not family.opened)
	await driver.snow_visit(true)
	await driver.walk(2299.516,1.079)
	await driver.interact("snowcut")
	assert(g.phase=="nightline" and g.eve.ringing and not g.read.has("eve_message"))
	tap(KEY_J)
	assert(family.stand==1 and family.last=="nightline")
	tap(KEY_BACKSPACE)
	await frames(7)
	bind_scene()
	assert(g==original and not family.active)
	tap(KEY_J)
	assert(family.last=="nightline")
	tap(KEY_R)
	await after("nightline")
	aim("nightline",g.eve.HERE+Vector3(.741,0,-.945))
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2 and u.who=="远然")
	await snap("phone")
	tap(KEY_2 if other else KEY_1)
	await talk()
	if other:
		var plate=family.story.spoon
		assert(u.game==plate and plate.mode=="listen")
		await skip(93)
		await snap("chop")
		tap(KEY_R)
		await skip(180)
		assert(plate.mode=="tap")
		mouse(plate.tin)
		await skip(22)
		tap(KEY_SPACE)
		await skip(19)
		tap(KEY_E)
		await skip(14)
		tap(KEY_ESCAPE)
		var hold=plate.elapsed
		await skip(21)
		assert(plate.elapsed==hold and paused)
		tap(KEY_ESCAPE)
		await skip(46)
		tap(KEY_E)
		assert(plate.mode=="reply")
		await skip(70)
		await snap("reply")
		await skip(242)
		await talk()
		assert(g.read.lane_beats.size()==4 and g.read.lane_beats[3]>905)
		assert(plate.valid(g.read) and not plate.valid({"lane_reply":"wait","lane_beats":[0,-1]}))
		assert(not plate.valid({"lane_reply":"wait","lane_beats":[0,355,455,501,130]}))
		assert(u.history.any(func(h):return h[1].contains("玻璃就不响了")))
	assert(g.read.lane_reply==("wait" if other else "give"))
	assert(g.eve.lit and g.phase=="firelight")
	await driver.walk(2302.18,-1.1)
	await driver.interact("firelight")
	assert(g.yard.land.outdoors and g.phase=="yardmeal")
	await driver.interact("yard_bright")
	await here_at_dinner()

func here_at_dinner():
	aim("yardmeal",g.player.position)
	tap(KEY_E)
	await talk()
	assert(g.phase=="midnight" and g.reunion.land.root.visible)
	aim("midnight",g.eve.HERE+Vector3(-.51,.0,1.174))
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2 and not g.eve.running)
	tap(KEY_2 if other else KEY_1)
	await talk()
	assert(g.phase=="village" and g.north.running)
	assert(g.read.has("north_shift")==other)
	assert(u.history.any(func(h):return h[1].contains("你奶奶在电话里")))
	await jump(4)
	if other:assert(g.read.lane_beats.size()==4 and not g.read.lane_duet)
	assert(g.north.land.unlocked)
	await jump(5)
	assert(g.north.running)
	g.read.north_cut="ridge"
	g.read.north_alone=false
	g.read.north_muted=false
	var checks=g.north.good_take(g)
	for prop in ["north_cut","north_alone","north_muted"]:g.read.erase(prop)
	assert(checks.has("陈小满|怎么有两下铃？"))
	await jump(6)
	assert(g.fair.land.running)
	await jump(7)
	assert(g.town.lane.entered)
	await jump(8)
	assert(g.field.land.running)
	await jump(9)
	assert(g.origin and g.origin.read.margin=="正篇")
	await frames()
	tap(KEY_J)
	assert(family.memory.lane_visits.size()==13)
	tap(KEY_F)
	assert(family.letters)
	await snap("letter")
	tap(KEY_E)
	tap(KEY_ESCAPE)
	aim("homebus",g.north.P+Vector3(-1.041,0,14.69))
	tap(KEY_E)
	await talk()
	assert(u.game==g.supper.window)
	tap(KEY_X)
	await skip(207)
	await talk()
	await skip(254)
	await talk()
	assert(paused and family.opened and family.letters and g.read.lane_round)
	assert(g.read.husk_wave=="shut" and g.phase=="homebus" and not g.dorm.running)
	assert(family.invitation()=="studio" and family.offers().has("moonoven"))
	await snap("bus_clock")
	for step in 3:tap(KEY_R)
	assert(family.invitation()=="moonoven" and g.phase=="homebus")
	await snap("end")
	tap(KEY_ESCAPE)
	assert(family.opened and not family.letters)
	tap(KEY_ESCAPE)
	await frames(5)
	bind_scene()
	assert(not family.active and g.phase=="bus" and not paused and g.read.margin=="正篇")
	assert(not g.read.has("lane_reply") and g.saves.written==["bus"])
	tap(KEY_J)
	assert(family.last=="homebus" and family.memory.lane_round)
	tap(KEY_ESCAPE)

func test():
	await title()
	print("BYWAY_PASS ",other)
	await g.shutdown()
