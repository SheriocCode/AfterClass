extends "res://tests/byway.gd"

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"longstreet")
	var street=g.town.P
	g.focusing=true
	u.date_time=.0
	u.hint_time=.0
	u.dot=false
	g.hold_view(street+Vector3(5.299,-.538,-6.312),street+Vector3(4.392,.327,-5.182),41.)
	await skip(16)
	await snap("creek_sandal")
	g.town.leave(g)
	var site=g.creek.land
	site.enter(g)
	g.set_phase("waterlane",false)
	u.date_time=.0
	u.hint_time=.0
	u.dot=false
	g.focusing=true
	var samples={
		"door":[Vector3(.422,1.047,10.125),Vector3(-.071,.593,4.713),66.],
		"goose":[Vector3(-.713,.607,5.759),Vector3(.469,.422,4.275),43.],
		"creek":[Vector3(-.436,1.064,-.482),Vector3(1.,.727,-5.37),67.],
		"west":[Vector3(2.137,.951,-5.911),Vector3(-5.227,.547,-4.972),64.],
		"dog":[Vector3(4.142,.623,-7.841),site.DOG,41.],
		"stones":[Vector3(-3.536,.611,-2.731),Vector3(-3.09,.018,-4.113),52.],
		"pool":[Vector3(4.397,2.389,-3.497),Vector3(4.376,.09,-4.77),53.],
		"gate":[Vector3(.683,1.047,8.611),Vector3(.313,1.,11.367),67.]}
	for tag in samples:
		var view=samples[tag]
		g.hold_view(site.P+view[0]-Vector3.UP*1.58,site.P+view[1],view[2])
		await snap("creek_"+tag)
	site.leave(g)
	print("CREEK_VIEWS_PASS")
	await g.shutdown()
