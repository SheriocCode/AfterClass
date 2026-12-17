extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"longstreet")
	var town=g.town.P
	g.focusing=true
	u.date_time=.0
	u.hint_time=.0
	u.dot=false
	g.hold_view(town+Vector3(-8.061,1.051-1.58,-4.392),town+g.beans.ALARM,37.)
	await skip(15)
	await snap("dawn_alarm")
	g.town.leave(g)
	var site=g.beans.land
	site.enter(g)
	g.set_phase("beanmorning",false)
	u.date_time=.0
	u.hint_time=.0
	u.dot=false
	g.focusing=true
	var samples={
		"door":[Vector3(-1.069,1.154,-8.45),Vector3(.293,.926,-6.519),66.],
		"bed":[Vector3(1.121,1.249,-7.809),Vector3(-2.978,.751,-9.593),54.],
		"first":[Vector3(.944,1.214,-1.02),Vector3(-1.371,1.242,-4.236),67.],
		"front":[Vector3(.0,1.154,-5.713),Vector3(.0,1.132,-1.637),69.],
		"outside":[Vector3(2.541,1.154,4.281),Vector3(-.378,1.15,-.134),57.],
		"step":[Vector3(-.728,1.134,-.93),Vector3(-1.142,1.463,3.079),68.],
		"vat":[Vector3(2.776,1.325,-8.344),Vector3(3.356,.914,-8.474),43.]}
	for tag in samples:
		var view=samples[tag]
		g.hold_view(site.P+view[0]-Vector3.UP*1.58,site.P+view[1],view[2])
		await skip(12)
		assert(g.eye.global_position.distance_to(site.P+view[0])<.01,"Eye slipped "+tag)
		await snap("dawn_"+tag)
	g.focusing=false
	for tag in ["lid","cloud","paper","up"]:
		g.beans.event(g,tag)
		if tag=="cloud":
			await skip(86)
			g.beans.event(g,"stir")
		await skip(91 if tag=="cloud" else 40)
		await snap("dawn_"+tag)
		g.beans.event(g,"open")
	g.timeline=[]
	g.pending="beanmorning"
	g.beans.peel.begin(g)
	await snap("dawn_peel")
	key(KEY_F)
	await skip(74)
	await snap("dawn_pick")
	key(KEY_X)
	g.beans.leaves.begin(g)
	await snap("dawn_leaf")
	key(KEY_F)
	await skip(21)
	await snap("dawn_song")
	key(KEY_X)
	g.focusing=false
	site.look(g,"room")
	key(KEY_N)
	await snap("dawn_map")
	key(KEY_N)
	site.leave(g)
	print("DAWN_VIEWS_PASS")
	await g.shutdown()
