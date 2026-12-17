extends "res://tests/apricots.gd"
func begin():
	await face(Bank.CUP)
	assert(g.active=="grove_cup")
	tap(KEY_E)
	await talk()
	assert(g.orchard.jug==u.game and g.focusing and u.game.bank.at_mug)
	await frames(4)
	return u.game

func test():
	assert(not Orchard.valid({"grove_jug":8}))
	assert(not Orchard.valid({"grove_water":0}))
	assert(not Orchard.valid({"grove_jug":2,"grove_water":4}))
	await arrive()
	await in_woods()
	await go(-18.267,-4.03)
	await go(-20.808,-4.444)
	await go(-25.831,-5.891)
	await go(-30.621,-6.901)
	await go(-39.569,-7.159)
	var v=await begin()
	await snap("mug_rim")
	await skip(85)
	assert(v.bank.sip==0)
	var pos=g.eye.unproject_position(Bank.MUG+Bank.P)
	mouse(pos)
	assert(v.drag)
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	assert(not v.drag)
	tap(KEY_F)
	await skip(191)
	assert(v.bank.sip==2)
	tap(KEY_X)
	await talk()
	assert(g.saves.read_page(g.phase).read.grove_jug==2 and not g.focusing)
	v=await begin()
	assert(v.bank.sip==2)
	for j in 775:
		if v.bank.sip>=6:break
		await physics_frame
	assert(v.bank.sip==6)
	await snap("mug_ninety")
	# A headless screenshot advances no time. Wait for the seventh drip
	# and its recorded line, with a separate three-second upper bound.
	for j in 180:
		if v.last==7:break
		await physics_frame
	assert(v.bank.sip==7 and u.history.any(func(h):return h[1].contains("我才喊一百")))
	await snap("mug_hundred")
	tap(KEY_SPACE)
	await skip(73)
	await snap("mug_water")
	await skip(111)
	await talk()
	assert(not u.game and not g.focusing and g.saves.read_page(g.phase).read.grove_water==7)
	assert(not g.read.has("grove_jug") and not "grove_cup" in g.offered())
	assert(g.north.land.bank.spray.all(func(it):return not it.visible))
	print("CUP_PASS ",other)
	await g.shutdown()
