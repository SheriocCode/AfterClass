extends "res://tests/byway.gd"
const Bank=preload("res://scripts/world/high_bank.gd")
const X=Bank.P.x

func go(x,z):
	await driver.walk(X+x,z)
	assert(absf(g.player.position.y-Bank.height(x,z))<.106)
	if g.girl.position.x<X-14.24:
		var girl=g.girl.position-Bank.P
		assert(absf(girl.y-Bank.height(girl.x,girl.z))<.077)
	print("BANK_STEP ",x," ",z)

func face(at):
	var d=at+Bank.P-g.eye.global_position
	g.player.rotation.y=atan2(-d.x,-d.z)
	g.eye.rotation.x=atan2(d.y,Vector2(d.x,d.z).length())
	await skip(8)

func picture(name,at):
	await face(at)
	await snap("bank_"+name)

func up():
	await go(-8.901,-5.27)
	await picture("jamb",Vector3(-14.,1.162,-5.2))
	await go(-12.261,-5.306)
	await driver.interact("grove_latch")
	await skip(65)
	assert(g.north.land.bank.door.disabled)
	await picture("open",Vector3(-18.,1.889,-5.187))
	await go(-15.516,-5.159)
	await picture("land",Vector3(-19.,1.621,-5.855))
	await go(-16.352,-5.368)
	await go(-16.396,-6.923)
	await driver.interact("grove_crate")
	await go(-16.987,-4.732)
	await picture("tree",Bank.COAT)
	await go(-18.468,-5.181)
	await picture("slab",Bank.SLAB)
	await go(-18.85,-6.548)
	await driver.interact("grove_cut")
	await go(-20.595,-6.284)
	await go(-21.528,-5.432)
	await picture("turn",Vector3(-30.844,4.639,-6.739))
	tap(KEY_N)
	await frames(9)
	assert(paused and u.album)
	var n=u.atlas.near
	assert(n.active and n.slots.size()>=7)
	for i in n.slots:assert(i.id in g.orchard.TARGETS,i.id)
	await snap("bank_map")
	assert(n.slots[0].id=="grove_slab" and n.slots.any(func(s):return s.id=="grove_sign"))
	tap(KEY_END)
	assert(n.first>0)
	tap(KEY_ESCAPE)
	await skip(6)
	await go(-25.374,-5.951)
	await driver.interact("grove_path")
	await go(-26.892,-6.376)
	await go(-30.453,-6.721)
	await go(-31.196,-6.417)
	await picture("top",Vector3(-38.257,4.31,-9.491))
	await driver.interact("grove_chair")
	await go(-30.886,-10.626)
	await picture("side",Vector3(-35.259,4.159,-10.763))
	await go(-32.839,-10.566)
	await driver.interact("grove_bell")
	await picture("under",Vector3(-38.,4.426,-10.834))
	await go(-35.756,-10.565)
	await driver.interact("grove_sign")
	await go(-39.972,-10.668)
	await go(-39.685,-9.866)
	await driver.interact("grove_cup")
	await go(-39.146,-7.132)
	await picture("can",Bank.CUP)
	await go(-38.496,-5.257)
	await picture("valley",Vector3(-10.654,2.133,-3.09))

func down():
	await go(-34.747,-6.045)
	await go(-30.873,-6.394)
	await picture("return",Vector3(-14.689,.954,-5.143))
	await go(-26.027,-6.527)
	await go(-21.47,-5.239)
	await go(-20.634,-4.383)
	await go(-17.263,-4.396)
	await go(-14.768,-5.245)
	await go(-11.732,-5.291)
	await go(-8.351,-5.254)
	await picture("again",Vector3(-15.592,1.813,-5.147))
	assert(not g.orchard.uphill(g))

func arrive():
	spawn()
	g.saves.preview(g,"homebus" if other else "apricot")
	u.side_trip=false
	g.saves.save(g)
	await skip(19)
	if other:await go(-3.924,-5.298)

func test():
	await arrive()
	await up()
	await down()
	assert(g.saves.read_page(g.phase).read.grove_cup and g.read.grove_cut and g.read.grove_latch)
	print("BANK_PASS ",g.phase)
	await g.shutdown()
