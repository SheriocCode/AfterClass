extends SceneTree
const App=preload("res://scripts/main.gd")
const Land=preload("res://scripts/world/village.gd")
const Reel=preload("res://scripts/play/three_seconds.gd")
var g
var play
var land
var seen=[]
var camera=true

func _initialize():call_deferred("run")
func frames(n):
	for i in n:await physics_frame

func key(code,pressed=true):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=pressed
	g._input(e)
func tap(code):
	key(code)
	key(code,false)
func drag(x,y):
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(x,y)
	g._input(e)
func shot(name):
	if not camera:return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/river_"+name+".png")

func look(id,x,z):
	g.place(Land.P+Vector3(x,Land.height(z),z),g.spots[id][0])
	g.ui.hint_time=.0
	g.ui.date_time=.0
	await frames(4)
	g.update_target()
	print("LOOK ",id," phase ",g.phase," got ",g.active)
	assert(g.active==id)
	seen.append(id)

func talk(pick=1):
	for i in 82:
		while g.locked:await physics_frame
		if g.ui.game or g.ui.caption=="" or g.ui.final:return
		tap(pick+KEY_1-1 if g.ui.options.size()>0 else KEY_E)
		await physics_frame
	assert(false,"talk")

func peek(id,x,z,pick=1):
	await look(id,x,z)
	tap(KEY_E)
	await talk(pick)

func reset_to(id):
	g.saves.preview(g,id)
	g.saves.prefix="user://afterclass06_test_riverside_"
	g.ui.side_trip=false
	g.saves.save(g)

func clip(id):
	assert(g.read.north_reel.has(id))
	var art=g.read.north_reel[id]
	if not camera:return
	print("FILM ",id," frames ",art.size())
	assert(art.size()==15)
	for frame in art:
		assert(Reel.readable(frame))
	assert(Reel.develop(art[0]).get_size()==Vector2(320,180))
	assert(hash(art[0])!=hash(art[-1]))

func run():
	camera=DisplayServer.get_name()!="headless"
	g=App.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	reset_to("village")
	play=g.north.games
	land=g.north.land
	await frames(8)
	await shot("fare")
	var start=g.player.position
	tap(KEY_X)
	assert(g.west.active and not land.root.visible)
	tap(KEY_X)
	assert(not g.west.active and g.player.position.distance_to(start)<.01 and land.root.visible)
	tap(KEY_F)
	assert(play.mode=="lens")
	tap(KEY_F)
	assert(not g.ui.game and not g.read.has("north_reel"))
	g.ui.date_time=.0
	await peek("noon_bus",-1.53,10.574)
	await peek("ice_box",5.228,10.126)
	await peek("screen_pay",6.056,11.337)
	await peek("parcel_shop",5.607,13.795)
	await look("shoal",4.343,8.792)
	await shot("sieve")
	tap(KEY_E)
	await talk()
	assert(play.mode=="fish")
	key(KEY_SPACE)
	drag(91.,-16.)
	await frames(33)
	tap(KEY_ESCAPE)
	assert(paused and not play.down)
	key(KEY_SPACE,false)
	tap(KEY_ESCAPE)
	await frames(15)
	if play.fish.release<.0:tap(KEY_E)
	await frames(23)
	await shot("fish")
	for i in 611:
		if not g.ui.game:break
		if play.fish.release>.37 and play.fish.release<.39:await shot("net")
		await physics_frame
	assert(not g.ui.game and g.read.get("north_fish",0)>0)
	clip("minnows")
	await talk()
	await peek("river_rail",-.29,4.437)
	await peek("clinic",.839,-.816)
	await peek("red_loop",-.653,-4.089)
	await peek("wrong_address",.926,-7.238)
	await peek("village",-.457,-5.416)
	await frames(92)
	assert(land.opened==1. and land.gate.disabled and g.phase=="apricot")
	g.place(Land.P+Vector3(-2.451,0,-5.334),Land.P+Vector3(-6.358,.65,-5.339))
	await frames(36)
	await shot("garden")
	tap(KEY_F)
	tap(KEY_SPACE)
	await frames(30)
	drag(77.,-54.)
	await shot("film")
	await frames(169)
	assert(not g.ui.game)
	clip("window")
	await talk()
	await peek("fruit",-5.418,-3.871)
	await peek("baked_potato",-5.113,-7.667)
	await peek("summer_window",-6.339,-8.138)
	await peek("screen_door",-8.714,-8.049)
	await peek("video_call",-7.098,-7.077)
	assert(g.read.north_secret)
	await peek("bucket",-9.437,-2.374)
	await peek("sprouts",-8.715,-4.024)
	assert(g.read.turn_home)
	await peek("shells",-4.901,-5.418)
	assert(play.mode=="beans")
	await frames(18)
	await shot("beans")
	tap(KEY_SPACE)
	await frames(43)
	tap(KEY_E)
	await frames(74)
	await shot("paws")
	for i in 275:
		if not g.ui.game:break
		await physics_frame
	if g.ui.game:tap(KEY_F)
	assert(g.read.get("north_duet",false))
	clip("shells")
	await talk()
	await peek("sunshower",-7.269,-5.202)
	assert(play.mode=="hose")
	key(KEY_SPACE)
	await frames(103)
	await shot("water")
	key(KEY_SPACE,false)
	tap(KEY_E)
	for i in 568:
		if play.hose.done>.0:break
		await physics_frame
	assert(g.read.get("north_bow",false))
	await frames(94)
	await shot("prism")
	await frames(283)
	assert(not g.ui.game)
	clip("rainbow")
	await talk()
	var page=g.saves.read_page("apricot")
	assert(page.read.north_pods==g.read.north_pods and page.read.north_water==7 and page.read.north_secret)
	assert(hash(page.read.north_reel)==hash(g.read.north_reel))
	await peek("apricot",-.413,-15.274)
	assert(g.phase=="hill")
	await peek("turnout",-.274,-29.025)
	assert(g.read.north_hand)
	await peek("incense",.672,-43.613)
	await peek("birds_eye",-4.98,-41.049)
	await peek("carved",6.093,-43.083)
	await look("hill",4.16,-42.216)
	await shot("bench")
	tap(KEY_E)
	await frames(3)
	await shot("admit")
	await talk()
	assert(play.mode=="edit")
	await frames(47)
	await shot("pan")
	await frames(164)
	clip("ridge")
	assert(g.north.film.stage=="edit")
	assert(g.north.film.list.size()==5)
	tap(KEY_D)
	tap(KEY_D)
	assert(g.north.film.list[g.north.film.slot]=="rainbow")
	await frames(78)
	await shot("mix")
	tap(KEY_SPACE)
	tap(KEY_UP)
	assert(not g.north.film.playing and g.north.film.mute)
	tap(KEY_E)
	await talk()
	assert(play.mode=="wait")
	await frames(42)
	await shot("silence")
	await frames(160)
	await talk()
	assert(not g.north.running and g.phase=="oldfair" and g.fair.land.running)
	await shot("fair")
	g.place(g.fair.P+Vector3(.602,2.7,-19.612),g.spots.oldfair[0])
	g.update_target()
	assert(g.active=="oldfair")
	tap(KEY_E)
	await talk()
	assert(not g.fair.land.running and g.phase=="longstreet")
	assert(g.read.north_cut=="rainbow" and g.read.north_muted)
	tap(KEY_B)
	# Headless runs keep timing samples but cannot develop real film.
	assert(g.ui.journal.clippings.size()==(5 if camera else 0))
	for i in g.ui.journal.entries.size():
		if g.ui.journal.entries[i][5]=="clip_rainbow":
			g.ui.journal.select(i)
			break
	await frames(25)
	await shot("clipping")
	tap(KEY_ESCAPE)
	var store=g.saves.read_page("longstreet")
	assert(hash(store.read.north_reel)==hash(g.read.north_reel))
	var game2=App.new()
	game2.preview_save=true
	root.add_child(game2)
	game2.testing=true
	game2.saves.prefix=g.saves.prefix
	game2.saves.pages=[store]
	game2.saves.resume(game2)
	assert(game2.phase=="longstreet" and game2.town.lane.entered and game2.read.north_cut=="rainbow" and game2.read.north_paws)
	game2.queue_free()
	await frames(4)
	g.pending="longstreet"
	g.north.event(g,"replay")
	await frames(73)
	await shot("replay")
	await frames(122)
	assert(not g.ui.game)
	assert(seen.size()==g.north.TARGETS.size())
	g.transition("end")
	await frames(53)
	var out=g.ui.stack
	assert(g.ui.final and not out.pages.is_empty())
	if DisplayServer.get_name()!="headless":
		for j in out.pages.size():
			if out.pages[j].key=="river":
				out.focus=j
				break
		assert(out.pages[out.focus].key=="river" and out.loop.size()==15)
		tap(KEY_Z)
		await frames(33)
		await shot("years")
		await frames(70)
		assert(out.frame_age>1.)
		tap(KEY_F)
		tap(KEY_ESCAPE)
		assert(not out.front and not out.close_up)
	print("SUMMER_PASS ",seen.size()," points ",store.read.north_reel.size()," clips 3 activities, restored")
	await g.shutdown()
