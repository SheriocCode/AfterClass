extends "res://tests/byway.gd"
# Use the real village notebook. Place a pin on the crate, go back to the
# very same corner from the market and check the drawing in the brother's notebook.
func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.last_bus.install(g)
	await frames()
	await jump(4)
	await skip(29)
	assert(g.north.land.unlocked and g.north.running)
	var atlas=u.atlas
	var slips=atlas.invites
	tap(KEY_M)
	tap(KEY_V)
	assert(pressed_here(slips))
	var found=false
	for n in 28:
		if slips.Trail.PILES[slips.group].name=="院墙两边":
			found=true
			break
		tap(KEY_RIGHT)
	assert(found)
	tap(KEY_DOWN)
	tap(KEY_DOWN)
	assert(slips.note().id=="warmegg" and "warmegg" in slips.available)
	await frames(11)
	await snap("stable_slip")
	tap(KEY_H)
	assert(not paused and u.pocket.pin.tag=="patch_crate")
	var mark=g.north.P+Vector3(-3.662,0.,-3.21)
	aim("patch_crate",mark)
	tap(KEY_E)
	await talk()
	assert(u.pocket.pin.tag=="patch_stable")
	aim("patch_stable",mark)
	tap(KEY_E)
	await talk()
	assert(u.game==g.garden.hatch and u.pocket.pin.is_empty())
	tap(KEY_SPACE)
	await skip(146)
	assert(u.game.fed==1)
	tap(KEY_E)
	tap(KEY_F)
	await skip(58)
	assert(u.game.traced)
	tap(KEY_ESCAPE)
	assert(paused and u.pass_card.note=="马圈里没有马" and u.pass_card.stamp.contains("五岁"))
	await snap("stable_pass")
	tap(KEY_ESCAPE)
	tap(KEY_X)
	await talk()
	assert(g.saves.read_page("apricot").read.patch_shell.light)
	await jump(7)
	assert(g.phase=="longstreet" and g.read.patch_shell.step=="raise")
	tap(KEY_J)
	tap(KEY_H)
	assert(family.fold>=0 and family.corners[family.fold].id=="warmegg")
	await snap("stable_tab")
	tap(KEY_E)
	await after("apricot")
	assert(u.pocket.pin.tag=="patch_stable" and g.read.patch_crate)
	aim("patch_stable",mark)
	tap(KEY_E)
	await talk()
	assert(u.game==g.garden.hatch and u.game.phase=="raise" and u.game.traced)
	tap(KEY_E)
	await skip(24)
	tap(KEY_ENTER)
	await skip(105)
	tap(KEY_E)
	await talk()
	assert(g.read.patch_warm=="flower" and g.read.patch_light and not g.read.has("patch_shell"))
	assert(g.read.lane_visits.has("longstreet"))
	tap(KEY_J)
	assert(family.corners.is_empty())
	tap(KEY_F)
	var book=family.sketch
	for i in book.leaves.size():
		if book.current_leaf()=="stable":break
		tap(KEY_RIGHT)
	assert(book.current_leaf()=="stable" and family.letters)
	for size in ([Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)] if hardware else [root.size]):
		root.size=size
		await frames(18)
		await snap("stable_page_"+str(size.x))
	print("FIVE_PASS crate, town and back, paper corner, drawing")
	await g.shutdown()

func pressed_here(slips):
	if not slips.active:return false
	if not slips.Trail.family(slips.group):tap(KEY_TAB)
	return slips.Trail.family(slips.group)
