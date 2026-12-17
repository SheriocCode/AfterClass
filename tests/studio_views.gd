extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"studio")
	var site=g.studio.land
	# Paper on the indoor set must stay put, including after a windy bus ride.
	for name in ["SunflowerStem","PaperCollar"]:
		var arrays=site.parts[name].mesh.surface_get_arrays(0)
		for uv in arrays[Mesh.ARRAY_TEX_UV]:assert(int(uv.x*10.)==4)
	site.position_sitters(-.062,.0,.161,true,true,.1)
	g.focusing=true
	u.dot=false
	u.date_time=.0
	u.hint_time=.0
	u.tip("",.0)
	var views={
		"entry":[site.ENTRY+Vector3.UP*1.58,site.LOOK[0],66.],
		"front":[Vector3(-1.444,1.564,-1.51),Vector3(.497,1.54,4.23),61.],
		"counter":[Vector3(-1.848,1.51,1.146),Vector3(-3.358,1.194,2.31),61.],
		"light":[Vector3(-.902,1.493,.828),Vector3(-1.239,1.272,-2.811),55.],
		"models":[Vector3(-1.035,1.102,-1.677),site.FIRST+Vector3(.075,.096,.0),14.],
		"passage":[Vector3(1.02,1.571,3.738),Vector3(3.613,1.608,1.973),66.],
		"lab":[Vector3(2.596,1.578,-.524),Vector3(3.535,1.133,-4.146),66.],
		"tray":[Vector3(4.092,1.625,-3.593),site.TRAY,53.],
		"mirror":[Vector3(3.86,1.44,2.301),Vector3(5.182,1.391,2.633),57.]}
	for label in views:
		var shot=views[label]
		g.hold_view(site.P+shot[0]-Vector3.UP*1.58,site.P+shot[1],shot[2])
		site.tick(g,.0)
		await skip(5)
		await snap("studio_"+label)
		assert(g.eye.global_position.distance_to(site.P+shot[0])<.012)
	site.leave(g)
	print("STUDIO_VIEWS_PASS ",site.parts.size())
	await g.shutdown()
