extends "res://tests/early.gd"
# Invitations are read-only until the player walks to the object. Try one
# from where we stand and one from the other side of the year.
const Post=preload("res://scripts/chapters/word_from_home.gd")
const Snow=preload("res://scripts/world/snow_court.gd")

func mark(where):
	var point_on_map=family.sketch.fit(u)*where.get_center()
	mouse(point_on_map)
	if not family.swapped:mouse(point_on_map,false)

func entry():
	return family.messages[family.message].id if family.message>=0 else ""

func find_message(name):
	for j in family.messages.size()+1:
		if entry()==name:return
		tap(KEY_V)
	assert(false,"Missing "+name)

func rules():
	assert(Post.waiting({}).is_empty() and Post.valid({}))
	var visited=family.Route.ENTRIES.duplicate()
	var complete={"lane_visits":visited}
	for bad in [0,false,"wake",{},["no_one"],["wake","wake"],[7],["curd",""]]:
		assert(not Post.valid({"lane_visits":visited,"lane_notes":bad}))
	assert(not Post.valid({"lane_notes":["wake"]}))
	assert(not Post.valid({"lane_visits":false,"lane_notes":[]}))
	var all=Post.waiting(complete)
	assert(all.size()==Post.WORDS.size())
	for p in all:
		assert(p.entry in visited and p.spot in g.spots and p.spot in g.story)
		assert(p.spot!="" and p.when!="" and Post.address(p.spot)==p)
		var data={"lane_visits":[p.entry]}
		assert(Post.left(data,p))
		data[p.when]={"feast_tin":{"aunt":1,"sister":2,"gran":3},"yard_bowls":[0,1,2]}.get(p.when,true)
		assert(not Post.left(data,p))
		complete[p.when]=data[p.when]
	assert(Post.waiting(complete).is_empty())
	var half={"lane_visits":["longstreet","apricot"],"town_stone":{"tile":3,"feet":[]},"mill_sets":1}
	assert(not Post.waiting(half).any(func(p):return p.id in ["houses","handmill"]))
	assert(Post.waiting(half).any(func(p):return p.id=="wake"))

func route():
	tap(KEY_J)
	tap(KEY_V)
	assert(family.memory.is_empty() and entry()=="")
	await jump(2)
	await jump(7)
	var start=g.player.transform
	tap(KEY_J)
	var before=g.saves.snapshot(g).read.duplicate(true)
	mark(family.CALL)
	assert(entry()=="wake" and family.where()=="longstreet")
	await snap("word_clock")
	tap(KEY_C)
	assert(family.messages.is_empty() and entry()=="" and family.memory.is_empty())
	tap(KEY_C)
	tap(KEY_V)
	tap(KEY_V)
	assert(entry()=="ducklings")
	tap(KEY_8)
	assert(entry()=="")
	tap(KEY_V)
	assert(entry()=="wake" and before==g.read)
	mark(family.BUTTON)
	assert(not family.opened and not paused and start==g.player.transform and u.pocket.pin.tag=="town_alarm")
	assert(not g.read.has("lane_notes"))
	await driver.walk(STREET-9.36,2.221)
	await driver.walk(STREET-9.36,-1.147)
	await driver.walk(STREET-8.183,-1.955)
	await driver.walk(STREET-8.216,-3.736)
	await point("town_alarm")
	tap(KEY_E)
	assert(u.caption==Post.WORDS.wake[2].get_slice("|",1))
	tap(KEY_E)
	assert(u.who=="陈小满" and u.caption==Post.WORDS.wake[3].get_slice("|",1))
	await snap("word_reply")
	await talk()
	assert(g.phase=="beanmorning" and g.read.lane_notes==["wake"])
	assert(g.saves.read_page("beanmorning").read.lane_notes==["wake"])
	tap(KEY_J)
	assert(not family.messages.any(func(p):return p.id=="wake"))
	tap(KEY_3)
	find_message("ember")
	assert(not g.read.has("yard_glow"))
	tap(KEY_E)
	await after("yardmeal")
	assert(u.pocket.pin.tag=="yard_spark" and family.expected.id=="ember")
	await driver.walk(Snow.P.x+4.755,-5.781)
	await driver.walk(Snow.P.x+5.941,-6.303)
	aim("yard_spark",g.player.position)
	tap(KEY_E)
	assert(g.read.lane_notes==["wake","ember"])
	await talk()
	assert(u.game==g.yard.light)
	tap(KEY_F)
	await skip(212)
	tap(KEY_F)
	tap(KEY_E)
	await talk()
	assert(g.saves.read_page("yardmeal").read.lane_notes==["wake","ember"] and g.read.has("yard_glow"))
	tap(KEY_J)
	tap(KEY_F)
	var ink=family.sketch
	var reading=ink.page
	tap(KEY_END)
	assert(ink.current_leaf()=="post")
	mark(ink.LETTERS)
	assert(ink.page==reading)
	mark(ink.LETTERS)
	assert(ink.current_leaf()=="post" and ink.leaves[ink.page].post=="ember")
	await snap("word_inbox")
	tap(KEY_X)
	assert(ink.leaves[ink.page].post=="wake")
	await snap("word_letter")
	mark(ink.PLAY)
	assert(ink.leaves[ink.page].post=="ember")
	tap(KEY_Z)
	assert(ink.leaves[ink.page].post=="wake")
	if hardware:
		tap(KEY_P)
		await frames(4)
		assert(ink.last_print!="" and FileAccess.file_exists(ink.last_print))
	tap(KEY_C)
	assert(ink.current_leaf()=="empty" and not family.memory.has("lane_notes"))
	tap(KEY_C)
	assert(ink.current_leaf()=="post" and ink.leaves[ink.page].post=="wake")
	tap(KEY_F)
	tap(KEY_8)
	find_message("ducklings")
	tap(KEY_E)
	await after("longstreet")
	assert(g.read.lane_notes==["wake","ember"] and g.read.yard_glow[0] and u.pocket.pin.tag=="town_sandal")
	print("WORDS_PASS ",Post.WORDS.size()," remembered, album, press and return")

func audit():
	# Direct entry fixtures. The story test above does the actual walk.
	var count=0
	for id in family.Route.ENTRIES:
		var rows=Post.waiting({"lane_visits":[id]})
		if rows.is_empty():continue
		if not family.opened:tap(KEY_J)
		family.travel.call_deferred(g,id)
		if id=="village":
			await frames(6)
			bind_scene()
			await talk()
			assert(u.options.size()==2)
			tap(KEY_1)
			await talk()
		await after(id)
		await talk()
		tap(KEY_J)
		for p in rows:
			find_message(p.id)
			var here=g.player.transform
			tap(KEY_E)
			assert(not family.swapped and not paused and here==g.player.transform,"Not walkable "+p.id)
			assert(u.pocket.pin.get("tag")==p.get("via",p.spot),"Lost direction "+p.id)
			assert(not g.read.has("lane_notes"))
			assert(family.expected==p)
			tap(KEY_J)
			count+=1
	assert(count==Post.WORDS.size())
	print("LETTERS_PASS ",count," map links")

func test():
	root.size=Vector2i(1280,720)
	spawn()
	rules()
	g.last_bus.install(g)
	await frames()
	if "--all-letters" in OS.get_cmdline_user_args():await audit()
	else:await route()
	await g.shutdown()
