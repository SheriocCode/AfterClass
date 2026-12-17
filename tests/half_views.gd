extends "res://tests/byway.gd"
const Site=preload("res://scripts/world/half_storey.gd")

func test():
	root.size=Vector2i(1280,720)
	spawn()
	u.title=false
	var site=Site.new()
	site.enter(g)
	assert(site.parts.StoryBook and site.parts.LittleSpoon and site.parts.Bar00 and site.ice.size()==8)
	assert(site.parts.Pear0 and site.parts.Pear1 and site.parts.Pear2)
	for i in 36:
		var p=site.parts["Bar%02d"%i].position
		assert(absf(Site.surface(p)-p.y+.5568)<.003)
	site.step_light(g,1./60.)
	u.date_time=.0
	u.hint_time=.0
	u.dot=false
	g.focusing=true
	var samples={
		"room":[Site.ROOM+Vector3.UP*1.58,Site.LOOK,66.],
		"fan":[Vector3(4.16,7.488,.296),Vector3(7.146,7.183,2.751),61.],
		"pear":[Vector3(3.963,7.362,-1.124),Site.PAN+Vector3.UP*.106,48.],
		"tower":[Vector3(4.388,7.526,-.958),Vector3(5.62,10.183,-19.66),46.],
		"top":[Site.HIGH+Vector3.UP*1.58,Vector3(-.421,5.764,-3.921),66.],
		"paper":[Vector3(.199,5.814,-2.272),Site.PAPER,59.],
		"chair":[Vector3(1.611,5.576,-2.591),Vector3(-.817,5.704,-3.476),62.],
		"down":[Vector3(.769,5.977,-2.262),Vector3(1.073,4.123,3.261),66.],
		"second":[Vector3(-.801,4.491,1.57),Vector3(.18,4.601,4.672),72.],
		"west":[Vector3(-.867,4.539,2.331),Vector3(.0,2.961,-3.723),68.],
		"roof":[Vector3(.124,2.959,-2.017),Vector3(.533,2.698,-4.728),63.],
		"boxes":[Vector3(.28,1.434,2.43),Vector3(-.821,1.267,4.717),64.],
		"tunnel":[Vector3(-.299,1.617,3.87),Vector3(-.137,1.611,11.217),64.],
		"bike":[Vector3(-.376,1.581,10.263),Vector3(3.485,.988,8.682),61.],
		"return":[Vector3(1.244,1.391,11.886),Vector3(-.592,1.6,5.441),72.]}
	for k in samples:
		var v=samples[k]
		g.hold_view(Site.P+v[0]-Vector3.UP*1.58,Site.P+v[1],v[2])
		await snap("half_"+k)
	site.leave(g)
	print("HALF_VIEWS_PASS ",site.parts.size()," ",samples.size())
	await g.shutdown()
