extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"longstreet")
	u.side_trip=false
	g.saves.save(g)
	await skip(15)
	var street=g.town.P.x
	await driver.walk(street-9.36,2.221)
	await driver.walk(street-9.36,-1.147)
	await driver.walk(street-8.183,-1.955)
	await driver.interact("town_vat")
	await driver.first_batch()
	assert(g.saves.read_page("longstreet").read.bean_song==g.read.bean_song)
	print("DAWN_PASS ",other," ",g.read.bean_call)
	await g.shutdown()
