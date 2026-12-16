extends "res://tests/byway.gd"

func test():
	spawn()
	g.saves.preview(g,"oldfair")
	await frames()
	await driver.fair_day("--quick" in OS.get_cmdline_user_args())
	assert(g.town.lane.entered and not g.fair.land.root.visible and g.eye.position.y>1.55)
	print("FAIR_THROUGH_PASS")
	await g.shutdown()
