extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"gatehouse")
	var site=g.porter.land
	u.date_time=.0
	u.hint_time=.0
	u.dot=false
	g.focusing=true
	await skip(24)
	await snap("porter")
	for sample in ["rack","log","yarn","gift","cubby","steps"]:
		site.clip(g,sample)
		await snap("porter_"+sample)
	site.view(g,Vector3(-.968,1.644,-1.541),Vector3(1.699,1.122,2.392),65.)
	await snap("porter_exit")
	site.view(g,Vector3(2.415,1.58,1.534),Vector3(-3.071,1.418,-.942),58.)
	await snap("porter_side")
	site.leave(g)
	print("PORTER_VIEWS_PASS")
	await g.shutdown()
