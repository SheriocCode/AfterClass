extends "res://tests/early.gd"
const Corners=preload("res://scripts/chapters/paper_corners.gd")

func press(where):
	var point_on_map=family.sketch.fit(u)*where.get_center()
	mouse(point_on_map)
	if not family.swapped:mouse(point_on_map,false)

func choices():
	var unfinished={"patch_shell":{"step":"raise"},"jar_mask":3,"pipe_pose":Vector2.ZERO,"yard_roll":1,"yard_pastes":1,"yard_rows":1,"yard_bowls":[0],"feast_tin":{"aunt":1},"feast_taps":[1],
		"mill_sets":2,"grove_catch":[true],"grove_round":[[1,2]],"grove_jug":1,"town_stone":{"tile":3,"feet":[]},"town_baskets":[2],
		"bean_draft":[[3,0]],"creek_slats":[1,-1,1],"husk_hands":{},"loft_keel":1,"loft_draft":[0,-1,-1],"batch_paper":[0],"batch_oven":{}}
	var full={"jar_seen":"whale","jar_mask":7,"yard_roll":10,"yard_hat":"pail","yard_pastes":3,"yard_word":"peace","yard_rows":3,"yard_coal":true,"yard_bowls":[0,2,1],
		"feast_tin":{"aunt":1,"sister":2,"gran":3},"feast_taps":[1,3],"feast_luck":"return","mill_sets":3,
		"grove_game":"red","grove_share":"sis","grove_water":4,"town_hop":1,"town_baskets":[2,3],
		"bean_song":[[3,0]],"creek_slats":[1,-1,1],"creek_leaf":"keep","husk_guard":"chair","loft_ate":1,"loft_page":[0,1,1]}
	assert(Corners.all({}).is_empty() and Corners.all(full).is_empty())
	var list=Corners.all(unfinished)
	assert(list.size()+5==Corners.WORDS.size())
	assert(Corners.all({"jar_mask":0})[0].id=="ripples")
	assert(Corners.all({"photo_tabs":7})[0].id=="oldglue")
	assert(Corners.all({"peach_portions":[0,0,0,1,1,0,1]})[0].id=="yellowfruit")
	assert(Corners.all({"photo_pose":[]})[0].id=="oneinch")
	assert(Corners.all({"photo_roll":[{"dry":false}]})[0].id=="silver")
	assert(Corners.all({"photo_keep":0})[0].id=="inframe")
	for p in list:
		assert(p.entry in family.Route.ENTRIES and p.spot in g.spots and p.id in Corners.WORDS)
		assert(family.parent(p.entry)>=0)

func leave_song():
	await enter()
	await point("bean_songbook")
	tap(KEY_E)
	await talk()
	tap(KEY_2)
	await skip(22)
	tap(KEY_5)
	tap(KEY_X)
	await talk()
	var earlier=g.read.bean_draft.duplicate(true)
	assert(earlier.size()==2 and g.saves.read_page("beanmorning").read.bean_draft==earlier)
	tap(KEY_J)
	assert(family.doors==["longstreet","beanmorning"] and family.where()=="beanmorning")
	tap(KEY_H)
	assert(family.fold==0)
	tap(KEY_H)
	assert(family.fold<0)
	press(family.SIDES)
	assert(family.where()=="longstreet")
	press(family.BUTTON)
	await after("longstreet")
	assert(g.town.lane.entered)
	await jump(4)
	tap(KEY_J)
	var original=family.last
	tap(KEY_H)
	assert(family.idx==7 and family.where()=="beanmorning")
	tap(KEY_C)
	assert(family.cover==1 and family.corners.is_empty() and family.fold<0)
	tap(KEY_H)
	assert(family.fold<0 and family.memory.is_empty())
	tap(KEY_C)
	assert(family.last==original and family.where()==original)
	press(family.CORNER)
	assert(family.where()=="beanmorning" and family.fold==0)
	await snap("corner_whistle")
	tap(KEY_E)
	await after("beanmorning")
	assert(g.read.bean_draft==earlier and u.pocket.pin.tag=="bean_songbook")
	await snap("corner_sill")
	await point("bean_songbook")
	tap(KEY_E)
	await talk()
	assert(u.game==g.beans.leaves and u.game.hits==earlier and u.pocket.pin.is_empty())
	tap(KEY_3)
	tap(KEY_E)
	for i in 335:
		if not u.game:break
		await physics_frame
	await talk()
	assert(g.read.bean_song.size()==3 and not g.read.has("bean_draft"))
	tap(KEY_J)
	assert(family.corners.is_empty() and family.where()=="beanmorning")
	tap(KEY_UP)
	assert(family.where()=="longstreet")
	tap(KEY_DOWN)
	assert(family.where()=="beanmorning")
	tap(KEY_UP)
	tap(KEY_R)
	assert(not family.opened and not paused and g.phase=="beanmorning")

func reopen():
	g.read.merge({"lane_visits":["apricot","midnight","longstreet","waterlane","beanmorning","halfstorey","homebus"],
		"grove_latch":true,"grove_jug":3,"grove_catch":[false,true],"town_baskets":[3],"loft_keel":2,"loft_chips":[2,3],
		"bean_draft":[[3,0],[1,287]],"yard_bowls":[2,1]},true)
	g.saves.save(g)
	var saved=g.saves.read_page(g.phase)
	assert(not saved.is_empty() and saved.read.grove_jug==3)
	tap(KEY_J)
	assert(family.corners.size()==6 and family.idx==7)
	var found=[]
	for i in family.corners.size():
		tap(KEY_H)
		assert(family.fold>=0 and not family.fold in found)
		found.append(family.fold)
	tap(KEY_8)
	assert(family.fold<0 and family.doors==["longstreet","beanmorning","waterlane"])
	tap(KEY_DOWN)
	assert(family.where()=="beanmorning")
	tap(KEY_UP)
	assert(family.where()=="longstreet")
	tap(KEY_UP)
	assert(family.where()=="waterlane")
	for size in ([Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)] if hardware else [root.size]):
		root.size=size
		await frames()
		await snap("corner_doors_"+str(size.x))
		press(family.sketch.corner_hit(4,family))
		assert(family.corners[family.fold].id=="shirt")
		press(family.sketch.corner_hit(4,family))
		assert(family.corners[family.fold].id=="ninety")
		await snap("corner_bank_"+str(size.x))
		tap(KEY_8)
		tap(KEY_UP)
	tap(KEY_5)
	tap(KEY_H)
	tap(KEY_H)
	assert(family.where()=="apricot" and family.corners[family.fold].id=="ninety")
	tap(KEY_E)
	await after("apricot")
	assert(g.north.land.unlocked and u.pocket.pin.tag=="grove_cup" and g.north.land.bank.sip==3)
	var here=g
	var pos=g.player.position
	tap(KEY_J)
	tap(KEY_H)
	tap(KEY_E)
	assert(not family.opened and g==here and u.pocket.pin.tag=="grove_coat" and pos==g.player.position)
	tap(KEY_J)
	tap(KEY_3)
	tap(KEY_DOWN)
	assert(family.where()=="midnight")
	tap(KEY_E)
	await after("midnight")
	assert(g.read.grove_jug==3)

func test():
	root.size=Vector2i(1280,720)
	spawn()
	choices()
	g.last_bus.install(g)
	await frames()
	await jump(7)
	if other:await reopen()
	else:await leave_song()
	print("FOLDS_PASS ",other)
	await g.shutdown()
