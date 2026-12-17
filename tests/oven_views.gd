extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"moonoven")
	var site=g.batch.land
	assert(site.running and g.phase=="moonoven" and g.offered().size()>=18)
	g.focusing=true
	g.girl.hide()
	u.dot=false
	u.date_time=.0
	u.hint_time=.0
	u.tip("",.0)
	var shots={
		"shop":[Vector3(-1.64,1.58,4.32),Vector3(.188,1.702,-.26),61.],
		"sky":[Vector3(2.218,1.533,5.242),Vector3(-1.44,2.427,-.057),59.],
		"door":[Vector3(.321,1.58,-.741),Vector3(.04,1.438,-4.381),68.],
		"oven":[Vector3(-1.185,1.491,-3.128),Vector3(-1.184,1.206,-5.024),41.],
		"table":[Vector3(3.189,2.274,-2.128),site.Paper.C,47.],
		"press":[Vector3(.271,1.451,-4.087),site.PRESS+Vector3.UP*.19,48.],
		"exit":[Vector3(.513,1.486,-2.636),Vector3(.141,1.565,1.428),66.],
		"bite":[Vector3(2.613,1.398,1.592),site.TEA+Vector3.UP*.106,44.],
		"knot":[Vector3(3.266,1.564,-2.241),site.Paper.C+Vector3.UP*.081,44.],
		"gold":[Vector3(-1.184,1.594,-3.19),Vector3(-1.184,1.34,-4.524),42.]}
	for key_name in shots:
		if key_name=="bite":site.tear(.513,-.436)
		if key_name=="knot":site.sheet.reset({"batch_knot":"top"})
		if key_name=="gold":
			for i in 12:site.heat[i]=Vector2(.422,.856)
			site.put_tin(0,.0,.0)
			site.put_tin(1,1.,.0)
		var shot=shots[key_name]
		g.hold_view(site.P+shot[0]-Vector3.UP*1.58,site.P+shot[1],shot[2])
		await skip(5)
		await snap("moon_"+key_name)
		assert(g.eye.global_position.distance_to(site.P+shot[0])<.012)
	site.leave(g)
	print("OVEN_VIEWS_PASS ",site.parts.size())
	await g.shutdown()
