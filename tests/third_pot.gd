extends "res://tests/byway.gd"
const Day=preload("res://scripts/chapters/last_bowl.gd")
const Treat=preload("res://scripts/play/night_table.gd")
const H=Day.H
var shop
var room
var seen=[]

func walk(x,z):
	await driver.walk(H.x+x,z)

func enter(id):
	aim(id,g.player.position)
	tap(KEY_E)
	await talk()
	if id in Day.TARGETS and id not in seen:seen.append(id)

func check_room():
	shop=g.reunion.game
	room=g.reunion.land
	assert(g.phase=="midnight" and room.root.is_visible_in_tree())
	assert(g.eve.running and not g.yard.land.outdoors)
	assert(not g.eve.pieces.PasteTable.visible)
	assert(room.sugar.size()==8 and room.pleats.size()==8)
	assert(Treat.valid(g.read))

func replay():
	var name=g.phase
	var book=g.saves.read_page(name)
	assert(book and not g.saves.recovered)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[book]
	g.saves.resume(g)
	await skip(17)
	check_room()

func stove():
	await walk(1.402,-1.176)
	await enter("feast_ring")
	await walk(.105,-1.383)
	await enter("feast_glass")
	await walk(-1.176,-1.179)
	await enter("feast_fire")
	await enter("feast_drink")
	await walk(-.621,-1.193)
	await enter("feast_stool")
	await walk(1.377,-1.406)

func release_forward():
	# Simulate losing the held key without disturbing the actual desktop.
	for i in 6:await physics_frame
	assert(Input.is_physical_key_pressed(KEY_W))
	driver.key(KEY_W,false)
	print("WALK_RELEASE_TEST ",g.phase)

func coin():
	await walk(1.434,-.34)
	await enter("feast_bowl")
	assert(u.game==shop and shop.playing=="try")
	await skip(11)
	var win=shop.point
	var light=(win+1)%8
	tap(KEY_1+light)
	assert(shop.focus==light)
	await snap("table_bowl")
	tap(KEY_SPACE)
	await skip(34)
	assert(shop.ready>.4)
	await snap("table_lift")
	await skip(50)
	assert(not shop.found and shop.tried==[light])
	tap(KEY_X)
	assert(not u.game and not g.read.has("feast_bowl"))
	await replay()
	assert(g.read.feast_mark==win and g.read.feast_taps==[light])
	await walk(1.443,-.312)
	await enter("feast_bowl")
	assert(shop.tried==[light] and shop.point==win)
	if other:tap(KEY_F)
	else:
		mouse(shop.spots[win])
		mouse(shop.spots[win],false)
	assert(shop.focus==win and shop.ready>0.)
	await skip(86)
	assert(shop.found and room.cap.visible)
	await snap("table_prize")
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2 if other else KEY_1)
	await talk()
	assert(g.read.feast_luck==("return" if other else "hide") and Treat.valid(g.read))
	if "--drop-w" in OS.get_cmdline_user_args():release_forward.call_deferred()
	await walk(1.106,.688)
	aim("feast_leave",g.player.position)
	tap(KEY_E)
	seen.append("feast_leave")
	await snap("table_tin")
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2 if other else KEY_1)
	await talk()
	assert(g.read.feast_lunch==("join" if other else "note"))
	await walk(.643,1.137)
	await walk(-.447,1.139)
	await enter("feast_shell")
	await enter("feast_news")

func treats():
	await enter("feast_treat")
	assert(u.game==shop and shop.playing=="tin")
	await skip(35)
	await snap("table_sugar")
	for i in 8:
		tap(KEY_D)
		assert(shop.focus==(i+1)%8)
	tap(KEY_4 if other else KEY_7)
	await skip(27)
	key(KEY_SPACE)
	await skip(14)
	assert(shop.paper)
	await snap("table_moon")
	tap(KEY_ESCAPE)
	assert(paused and not shop.paper)
	key(KEY_SPACE,false)
	tap(KEY_ESCAPE)
	tap(KEY_E)
	assert(shop.choose)
	tap(KEY_X)
	assert(u.game==shop and not shop.choose)
	tap(KEY_E)
	await skip(28)
	await snap("table_give")
	tap(KEY_3)
	await talk()
	assert(not u.game and g.read.feast_tin.aunt==(3 if other else 6))
	await replay()
	assert(not room.sugar[g.read.feast_tin.aunt].visible and g.read.feast_paper)
	await walk(1.367,-.578)
	await walk(1.084,.752)
	await walk(.52,1.167)
	await walk(-.431,1.22)
	await enter("feast_treat")
	var sweet=room.sugar[shop.focus]
	assert(shop.focus==0)
	mouse(g.eye.unproject_position(sweet.global_position))
	mouse(g.eye.unproject_position(sweet.global_position),false)
	assert(shop.choose)
	mouse(Vector2(u.size.x*.5,u.size.y-125))
	await talk()
	assert(g.read.feast_tin.mei==0 and not room.sugar[0].visible)
	await enter("feast_treat")
	tap(KEY_2)
	tap(KEY_ENTER)
	tap(KEY_ENTER)
	await talk()
	assert(g.read.feast_tin.me==1 and not room.sugar[1].visible)
	await enter("feast_treat")
	tap(KEY_E)
	assert(not shop.choose)
	tap(KEY_X)
	assert(not u.game and g.read.feast_tin.size()==3 and Treat.valid(g.read))

func test():
	root.size=Vector2i(1280,720)
	for bad in [{"feast_tin":{"me":2,"mei":2}},{"feast_tin":{"father":2}},{"feast_tin":2},{"feast_tin":{"me":true}},{"feast_mark":8},{"feast_taps":[1]},{"feast_mark":0,"feast_taps":[-1]},{"feast_mark":2,"feast_taps":[2,2]},{"feast_paper":"no"},{"feast_luck":"hide"},{"feast_lunch":"note"}]:
		assert(not Treat.valid(bad))
	spawn()
	g.saves.preview(g,"midnight")
	u.side_trip=false
	g.saves.save(g)
	await skip(23)
	check_room()
	u.date_time=.0
	u.hint_time=.0
	await snap("table3")
	await enter("feast_out")
	assert(g.phase=="yardmeal" and g.yard.land.outdoors and g.eve.running and not room.root.visible)
	await enter("yardmeal")
	await skip(13)
	check_room()
	assert(g.read.feast_home)
	await stove()
	await coin()
	await treats()
	assert(seen.size()==Day.TARGETS.size()-1)
	var notes=preload("res://scripts/chapters/riverside_notes.gd").make(g.read)
	var pages=notes.filter(func(e):return e.key=="stay")
	assert(pages.size()==2 and pages[0].sketch=="steel")
	assert(pages[1].rows.any(func(line):return ("掏了馅儿" if other else "捎回来") in line))
	assert(g.saves.read_page("midnight").read.feast_tin.size()==3)
	await enter("midnight")
	assert(g.phase=="exhibit" and not g.eve.running and not room.root.visible)
	assert(u.history.any(func(r):return ("刮了两下" if other else "一颗花生") in r[1]))
	print("TABLE_PASS ",other," ",g.read.feast_luck," ",g.read.feast_lunch," ",seen.size()," spots")
	await g.shutdown()
