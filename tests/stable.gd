extends "res://tests/garden.gd"
var isolated="user://afterclass06_test_stable_%s_%s_"%[OS.get_process_id(),Time.get_ticks_usec()]
var hatch

func spawn():
	super.spawn()
	g.saves.prefix=isolated
	hatch=day.hatch

func snap(tag):
	if not hardware:return
	for i in 4:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/byway_stable_"+tag+".png")==OK)

func until(value):
	for i in 360:
		if hatch.phase==value:return
		await physics_frame
	assert(false,"Never entered "+value+" from "+hatch.phase)

func enter(stage="offer"):
	var here=day.P+Vector3(-3.662,.0,-3.21)
	g.place(here,g.spots.patch_stable[0])
	await skip(4)
	assert("patch_stable" in g.offered() and "patch_crate" not in g.offered())
	aim("patch_stable",here)
	tap(KEY_E)
	await talk()
	assert(u.game==hatch and hatch.phase==stage and not g.north.land.sun.visible)

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"apricot")
	u.side_trip=false
	await skip(27)
	g.saves.save(g)
	u.hint_time=.0
	u.date_time=.0
	assert(not hatch.valid({"patch_stable":true}) and hatch.valid({"patch_crate":true}))
	assert("patch_stable" not in g.offered())
	await begin("patch_crate")
	await snap("older")
	await talk()
	var p=g.player.transform
	var look=g.eye.transform
	await enter()
	await snap("first")
	tap(KEY_SPACE)
	await until("run")
	tap(KEY_ESCAPE)
	var hold=hatch.land.bird.position
	await skip(11)
	assert(paused and hold==hatch.land.bird.position)
	tap(KEY_ESCAPE)
	await until("peck")
	await skip(11)
	await snap("beak")
	await until("offer")
	await snap("nest")
	assert(hatch.fed==1 and hatch.land.bird.position.distance_to(hatch.land.BASKET)>.34)
	tap(KEY_E)
	await snap("dark")
	tap(KEY_X)
	await talk()
	assert(p.is_equal_approx(g.player.transform) and look.is_equal_approx(g.eye.transform))
	assert(not g.read.has("patch_stable") and not g.saves.read_page("apricot").read.has("patch_stable"))
	assert(g.north.land.sun.visible and not hatch.land.root.visible and g.girl.visible)
	var partial=g.saves.read_page("apricot")
	assert(partial.read.patch_shell.step=="raise" and hatch.valid(partial.read))
	for pair in [["step","other"],["count",true],["count",8],["turn",NAN],["light",0],["flower",2],["feet",Vector3.INF],["grip",Vector2(3.,.1)]]:
		var bad=partial.read.duplicate(true)
		bad.patch_shell[pair[0]]=pair[1]
		assert(not hatch.valid(bad))
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[partial]
	g.saves.resume(g)
	await skip(27)
	await enter("raise")
	tap(KEY_E)
	tap(KEY_LEFT)
	await skip(24)
	await snap("paws")
	tap(KEY_X)
	await talk()
	assert(g.saves.read_page("apricot").read.patch_shell.step=="choose")
	await enter("choose")
	assert(not hatch.near_flower)
	tap(KEY_E)
	await until("listen")
	await skip(31)
	await snap("wake")
	tap(KEY_E)
	assert(g.read.patch_warm=="paw" and not g.read.patch_light and g.read.patch_rice==1)
	await talk()
	var saved=g.saves.read_page("apricot")
	assert(saved.read.patch_warm=="paw" and not saved.read.has("patch_shell"))
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[saved]
	g.saves.resume(g)
	await skip(29)
	assert(g.read.patch_warm=="paw" and not g.read.patch_light)
	assert("patch_stable" not in g.offered())
	for pair in [["patch_rice",4],["patch_rice",false],["patch_rice",0],["patch_crate",false],["patch_warm","egg"],["patch_light",1],["patch_stable",null]]:
		var edit=g.read.duplicate(true)
		edit[pair[0]]=pair[1]
		assert(not hatch.valid(edit))
	g.free()
	await process_frame
	spawn()
	g.saves.preview(g,"apricot")
	u.side_trip=false
	await skip(27)
	g.saves.save(g)
	await begin("patch_crate")
	await talk()
	await enter()
	mouse(Vector2(284.,455.))
	await until("offer")
	assert(hatch.fed==1)
	tap(KEY_X)
	await talk()
	await enter()
	assert(hatch.fed==1 and hatch.phase=="offer")
	mouse(Vector2(887.,426.))
	await until("offer")
	assert(hatch.fed==2)
	mouse(hatch.land.over(g,hatch.land.resting.origin))
	assert(hatch.phase=="raise")
	mouse(u.size*hatch.sun)
	await skip(67)
	await snap("sun")
	assert(hatch.traced)
	tap(KEY_ENTER)
	mouse(hatch.land.over(g,hatch.land.location(true)))
	await until("listen")
	await skip(51)
	await snap("flower")
	tap(KEY_ENTER)
	await talk()
	assert(g.read.patch_warm=="flower" and g.read.patch_light and g.read.patch_rice==2)
	assert(g.saves.read_page("apricot").read.patch_warm=="flower")
	print("STABLE_PASS rice, mud, dog, flower, pause, both controls, leave, return, saves")
	await g.shutdown()
