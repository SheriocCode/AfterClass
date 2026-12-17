extends "res://tests/early.gd"
const Glass=preload("res://scripts/play/jar_light.gd")

func begin():
	await point("jar_light")
	tap(KEY_E)
	await talk()
	assert(u.game==g.dorm.water and g.focusing)
	await skip(37)

func shine(id):
	var play=g.dorm.water
	print("FIND ",id)
	tap(KEY_TAB)
	assert(play.select==id, str([id,play.select]))
	await skip(64)
	tap(KEY_SPACE)
	await skip(17)
	assert(play.mask & (1<<id))
	assert(play.caught==id)
	await snap("lamp_"+play.TAG[id])
	await skip(46)

func leave(k):
	tap(k)
	await talk()
	assert(not g.focusing and not u.game and not g.dorm.water.on)
	assert(g.saves.read_page("dorm").read.jar_mask==g.read.jar_mask)
	assert(not g.dorm.water.plane.visible and not g.dorm.water.source.visible)
	assert(g.dorm.nodes.BottleWater.visible)
	for part in g.dorm.water.traces:assert(not part.visible)

func test():
	for record in [{"jar_mask":8},{"jar_mask":2,"jar_told":1},{"jar_mask":"1"},{"jar_aim":Vector2(INF,0.)},{"jar_mask":1,"jar_seen":"bus"},{"jar_mask":7,"jar_seen":1}]:
		assert(not Glass.valid(record))
	assert(Glass.valid({}) and Glass.valid({"jar_mask":6,"jar_seen":"bus"}))
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"dorm")
	u.side_trip=false
	var play=g.dorm.water
	if not other:
		g.read["peach_jar"]=true
		play.set_jar(g)
	g.saves.save(g)
	await skip(22)
	await driver.walk(712.802,.073)
	await point("jar_light")
	await snap("lamp_sink")
	await begin()
	assert(play.mask==0 and g.dorm.nodes.FruitLabel.visible!=other)
	tap(KEY_E)
	assert(u.game==play)
	key(KEY_RIGHT)
	await skip(17)
	tap(KEY_ESCAPE)
	assert(paused and play.keys.is_empty())
	key(KEY_RIGHT,false)
	tap(KEY_ESCAPE)
	await shine(0)
	await leave(KEY_X)
	assert(g.read.jar_mask==1 and not g.read.has("jar_seen"))
	await begin()
	assert(play.mask==1)
	tap(KEY_F)
	await skip(101)
	assert(play.mask==3 and play.caught==1)
	await snap("lamp_bus")
	await leave(KEY_E)
	assert(g.read.jar_seen=="bus" and g.read.jar_told==2)
	var expected=["电扇","再坐一站","那条鲸"]
	for idx in [1,2,0]:
		g.timeline=g.story.goodbye.duplicate(true)
		g.dorm.recall(g,"goodbye")
		assert(g.timeline.any(func(a):return a is String and expected[idx] in a))
		g.timeline.clear()
		if idx==0:break
		await begin()
		root.size=Vector2i(1024,768) if idx==1 else Vector2i(1920,816)
		if idx==1:
			tap(KEY_TAB)
			tap(KEY_TAB)
			await shine(2)
		else:await shine(0)
		await snap("lamp_glow"+str(idx))
		await leave(KEY_E)
		assert(g.read.jar_seen==play.TAG[(idx+1)%3])
	assert(g.read.jar_told==7)
	assert(Glass.valid(g.read) and g.saves.read_page("dorm").read.jar_told==7)
	await driver.walk(712.011,-.829)
	await point("theatre")
	assert(g.dorm.projector.light_energy>.1)
	print("JAR_LIGHT_PASS ",other," ",g.read.jar_mask," ",g.read.jar_told)
	await g.shutdown()
