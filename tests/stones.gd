extends "res://tests/apricots.gd"
const Rules=Orchard.Rules

func laws():
	var rules=Rules.new()
	var rng=RandomNumberGenerator.new()
	rng.seed=89055
	for k in range(64):
		var moves=[]
		rules.rebuild([])
		for j in range(6):
			var delta=Vector2.RIGHT.rotated(rng.randf_range(-2.,2.))*rng.randf_range(.0,Rules.LIMIT)
			var before=rules.p.duplicate()
			var theta=rules.theta.duplicate()
			var trail=rules.trail(j%2,delta)
			assert(before==rules.p and theta==rules.theta and not rules.moving)
			moves.append(delta)
			rules.shoot(j%2,delta)
			rules.settle()
			assert(rules.p[j%2].is_equal_approx(trail.back()))
			for p in rules.p:
				assert(absf(p.x)<=Rules.BOUNDS.x and absf(p.y)<=Rules.BOUNDS.y)
		var again=Rules.new()
		again.rebuild(moves)
		assert(rules.p==again.p and rules.theta==again.theta,"trace %d %s / %s, %s / %s"%[k,rules.p,again.p,rules.theta,again.theta])
		assert(Orchard.valid({"grove_game":rules.result(),"grove_moves":moves}))
	rules.rebuild([])
	for n in 6:
		var before=rules.p.duplicate()
		var shot=rules.help(n%2)
		assert(rules.p==before)
		rules.shoot(n%2,shot)
		rules.settle()
	assert(rules.result()=="both",str(rules.p))
	rules.rebuild([])
	rules.p=[Vector2(-.34,.044),Vector2(-.233,.044)]
	rules.shoot(0,Vector2(.691,0.))
	rules.settle()
	assert(rules.hits>0 and rules.p[1].x>-.21)
	assert(not Orchard.valid({"grove_round":[Vector2(9,0)]}))
	assert(not Orchard.valid({"grove_round":[Vector2(NAN,0)]}))
	assert(not Orchard.valid({"grove_round":[Vector3.ZERO]}))
	assert(not Orchard.valid({"grove_game":"both"}))
	assert(not Orchard.valid({"grove_game":"far","grove_moves":[Vector2(.2,.1)]}))

func sit():
	await face(Bank.SLAB)
	assert(g.active=="grove_slab",g.active)
	tap(KEY_E)
	await talk()
	await frames()
	var v=g.orchard.pits
	assert(v==u.game and g.focusing and not g.girl.visible)
	return v

func wait_our_turn(v):
	for i in range(278):
		if not u.game or (not v.rules.moving and not v.done() and v.moves.size()%2==0):break
		await physics_frame
	assert(not v.rules.moving)

func test():
	laws()
	root.size=Vector2i(1280,720)
	spawn()
	g.last_bus.install(g)
	await frames()
	await jump(4)
	await in_woods()
	await go(-18.413,-5.119)
	var v=await sit()
	await snap("pits_slab")
	tap(KEY_UP)
	tap(KEY_LEFT)
	tap(KEY_SPACE)
	await skip(7)
	tap(KEY_ESCAPE)
	assert(paused)
	tap(KEY_ESCAPE)
	tap(KEY_X)
	await talk()
	assert(not u.game and g.saves.read_page("apricot").read.grove_round.size()==1)
	var partial=g.read.grove_round.duplicate()
	await jump(9)
	await in_woods()
	await go(-18.413,-5.119)
	v=await sit()
	assert(partial==v.moves)
	await snap("pits_red")
	await wait_our_turn(v)
	assert(v.moves.size()==2)
	tap(KEY_R)
	assert(v.moves.is_empty() and v.rules.p==Rules.START)
	for j in range(3):
		if not u.game:break
		if other:
			mouse(v.marker(v.rules.p[0]))
			mouse(v.marker(v.rules.p[0]),false)
		else:
			tap(KEY_F)
			if j==1:await snap("pits_hint")
			tap(KEY_SPACE)
		await wait_our_turn(v)
	await talk()
	assert(not u.game and g.girl.visible and not g.focusing)
	assert(not g.read.has("grove_round") and g.read.grove_game==("red" if other else "both"),str(v.rules.p))
	assert(g.saves.read_page("homebus").read.grove_moves==v.moves)
	var first=v.moves.duplicate()
	v=await sit()
	assert(v.replay)
	for j in 3:
		if not u.game:break
		tap(KEY_F)
		tap(KEY_SPACE)
		await wait_our_turn(v)
	await talk()
	assert(not u.game and g.read.grove_moves==first)
	tap(KEY_J)
	tap(KEY_F)
	await frames(5)
	var book=family.sketch
	assert(book.leaves[book.page].sketch=="apricotgate")
	assert(family.letters and book.current_leaf()=="grove")
	var final=book.pits.board.p.duplicate()
	tap(KEY_Z)
	assert(book.pits.playing)
	await frames(46)
	await snap("pits_back")
	tap(KEY_Z)
	assert(not book.pits.playing)
	tap(KEY_Z)
	for i in 538:
		if not book.pits.playing:break
		await process_frame
	assert(not book.pits.playing and book.pits.board.p==final)
	assert(g.read.grove_moves==first)
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	print("PITS_PASS ",other," ",g.read.grove_game)
	await g.shutdown()
