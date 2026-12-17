extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"peachyard")
	var site=g.peach.land
	g.focusing=true
	u.dot=false
	u.date_time=.0
	u.hint_time=.0
	u.tip("",.0)
	var views={
		"gate":[site.ENTRY+Vector3.UP*1.58,site.LOOK[0],66.],
		"entry":[Vector3(-.487,1.573,3.526),Vector3(.154,1.477,-3.838),67.],
		"wash":[Vector3(1.137,1.516,3.543),Vector3(-3.37,1.31,-.154),62.],
		"house":[Vector3(1.299,1.488,1.513),Vector3(-2.139,1.304,-3.401),61.],
		"cloth":[Vector3(-2.209,1.492,-2.29),Vector3(-3.215,1.23,3.143),62.],
		"seat":[Vector3(-1.604,1.414,1.678),Vector3(2.594,1.215,-1.993),56.],
		"jar":[Vector3(1.459,1.085,.115),site.TABLE+Vector3(.0,.092,.0),48.],
		"dish":[site.TABLE+Vector3(.0,1.043,.253),site.TABLE+Vector3(.0,.045,-.041),45.],
		"book":[site.WINDOW+Vector3(.0,.497,.224),site.WINDOW,56.],
		"lane":[Vector3(3.545,1.596,5.831),Vector3(-2.109,1.538,5.692),58.],
		"trunk":[Vector3(3.793,1.521,-2.112),Vector3(.321,1.932,2.893),67.]}
	for day in [false,true]:
		site.relight(g,day)
		u.date_time=.0
		for label in views:
			if day and not label in ["entry","seat","dish","wash"]:continue
			var shot=views[label]
			g.hold_view(site.P+shot[0]-Vector3.UP*1.58,site.P+shot[1],shot[2])
			site.tick(g,.0)
			await skip(4)
			await snap("vine_"+("am_" if day else "")+label)
			assert(g.eye.global_position.distance_to(site.P+shot[0])<.012)
	site.leave(g)
	print("PEACH_VIEWS_PASS ",site.parts.size())
	await g.shutdown()
