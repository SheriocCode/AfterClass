extends RefCounted
# Exercise the same title navigation and stage restoration used by the player.
func run(g):
	var tree=g.get_tree()
	await tree.process_frame
	if g.saves.pages.size()!=g.saves.PAGES.size():
		push_error("Expected a full QA route before loading bookmarks.")
		tree.quit(2)
		return
	var p=InputEventMouseButton.new()
	p.button_index=MOUSE_BUTTON_LEFT
	p.pressed=true
	var left=g.ui.press.row(g.ui,1).position+Vector2(0,40)
	p.position=left+Vector2(415,0)
	g._input(p)
	assert(g.saves.index==1 and g.ui.title)
	p.position=left+Vector2(367,0)
	g._input(p)
	assert(g.saves.index==0 and g.ui.title)
	p.position=g.ui.title_row().get_center()
	g._input(p)
	assert(g.ui.album)
	g.ui.atlas.close(g)
	var broken=[]
	for page in g.saves.pages:
		var fresh=g.get_script().new()
		fresh.preview_save=true
		tree.root.add_child(fresh)
		await tree.physics_frame
		var ev=InputEventKey.new()
		ev.pressed=true
		ev.keycode=KEY_RIGHT
		for i in fresh.saves.pages.size():
			if fresh.saves.pages[fresh.saves.index].id==page.id: break
			fresh._input(ev)
		ev.keycode=KEY_ENTER
		p.position=fresh.ui.press.row(fresh.ui,1).get_center()
		fresh._input(p if page.id in ["bus","lastdesk"] else ev)
		await tree.physics_frame
		var ok=fresh.phase==page.id and fresh.ui.history==page.history and fresh.read==page.read and not fresh.ui.title
		ok=ok and fresh.ui.replay.picked==page.read.get("underline",[])
		ok=ok and fresh.truth==page.truth and fresh.heard==page.heard and fresh.wish==page.wish and fresh.praised==page.praised
		ok=ok and hash(fresh.mist.marks.get_data())==hash(page.marks)
		var same_page=ok
		match page.id:
			"bus": ok=ok and fresh.term.blocks.Closure.is_visible_in_tree() and not fresh.girl.visible
			"sendoff","mailbox":
				var early=page.id=="sendoff"
				var stop=fresh.station
				ok=ok and stop.running and stop.early==early and stop.yard.root.is_visible_in_tree() and stop.yard.bus.visible==early and fresh.girl.visible==early
				if early:ok=ok and stop.bag.root.is_visible_in_tree() and (not page.read.has("coach_case") or stop.bag.rules.state==page.read.coach_case)
				else:ok=ok and stop.letter.root.is_visible_in_tree() and (not page.read.has("coach_letter") or stop.letter.rules.state()==page.read.coach_letter)
			"eaves":ok=ok and fresh.drizzle.running and fresh.drizzle.yard.root.is_visible_in_tree() and fresh.girl.visible
			"blackrag","raincheck":ok=ok and fresh.june.running and fresh.june.root.is_visible_in_tree() and fresh.girl.visible and (page.id=="blackrag" or fresh.read.has("slate_keep"))
			"camera","goodbye":
				ok=ok and fresh.term.blocks.PhotoDay.is_visible_in_tree() and fresh.girl.visible and fresh.resale.stand.root.is_visible_in_tree()
				if page.read.has("photo_timer"):
					ok=ok and fresh.active=="goodbye" and fresh.ui.looking_at_face()
					ok=ok and fresh.player.position.distance_to(fresh.graduation.SIDE)<.04
					for id in fresh.graduation.THINGS:
						var here=page.read.has(fresh.graduation.THINGS[id][1])
						ok=ok and fresh.offered().has(id)==(here and not page.read.has(id))
					ok=ok and not fresh.graduation.indicator.visible
					print("AFTER_SHUTTER_RESTORED ",fresh.ui.action)
			"newmate": ok=ok and fresh.term.autumn.bag.is_visible_in_tree()
			"blink":ok=ok and fresh.sunny.running and fresh.sunny.scene.root.visible and fresh.sunny.scene.notes[0].visible==page.read.has("sunspot")
			"duty": ok=ok and fresh.term.autumn.essay.is_visible_in_tree()
			"oldfair":
				var fair=fresh.fair.land
				ok=ok and fair.running and fair.root.is_visible_in_tree() and not fresh.girl.visible and not fresh.dad.visible
				ok=ok and absf(fresh.eye.position.y-fair.EYE)<.02 and fair.parts.RedLoad.is_visible_in_tree()
				ok=ok and fair.parts.BlueLoad.visible==(page.read.get("fair_load","")!="two")
				ok=ok and fair.parts.CaneFound.visible!=page.read.has("fair_cane")
				ok=ok and fair.mounts.filter(func(d):return d.visible).size()==page.read.get("fair_spots",0)
			"backhill": ok=ok and fresh.field.land.running and fresh.field.land.parts.Gander.is_visible_in_tree()
			"beanmorning":ok=ok and fresh.beans.land.running and fresh.beans.land.parts.Stew.is_visible_in_tree() and not fresh.girl.visible and not fresh.town.lane.entered
			"waterlane": ok=ok and fresh.creek.land.running and fresh.creek.land.parts.WaterGlass.is_visible_in_tree() and not fresh.town.lane.entered and not fresh.girl.visible
			"longstreet": ok=ok and fresh.town.lane.entered and fresh.town.lane.parts.BlueChina.is_visible_in_tree()
			"village","apricot","hill","homebus": ok=ok and fresh.north.running and fresh.north.land.unlocked==(page.id!="village") and fresh.north.land.pieces.Lintel.is_visible_in_tree()
			"peachyard":
				var site=fresh.peach.land
				ok=ok and site.running and site.parts.SupperTable.is_visible_in_tree() and not fresh.studio.land.running
				ok=ok and fresh.player.position.distance_to(site.P+site.REST[page.read.get("peach_at",0)])<.05
				ok=ok and site.day==(page.read.get("photo_for")=="glass")
			"studio":
				var shop=fresh.studio.land
				ok=ok and shop.running and shop.parts.SweptCloth.is_visible_in_tree() and not fresh.north.running
				# An unfinished roll stays at the workbench. Once returned,
				# the player comes through the front door to see the print.
				var arrival=shop.ENTRY if page.read.has("photo_given") else shop.REST[page.read.get("photo_at",0)]
				ok=ok and fresh.player.position.distance_to(shop.P+arrival)<.05
				if page.read.has("photo_given"):
					ok=ok and shop.window_pic.is_visible_in_tree()==(page.read.photo_for=="door")
				print("STUDIO_REENTRY ",page.read.get("photo_for","workbench")," ",arrival)
			"moonoven":
				var shop=fresh.batch.land
				var at=shop.P+shop.START[page.read.get("batch_at",0)][0]
				ok=ok and shop.running and shop.parts.Rack0.is_visible_in_tree() and not fresh.dorm.running and fresh.girl.visible
				ok=ok and fresh.player.position.distance_to(at)<.05
			"halfstorey": ok=ok and fresh.loft.land.running and fresh.loft.land.parts.StoryBook.is_visible_in_tree() and not fresh.dorm.running and fresh.girl.visible
			"dorm":
				ok=ok and fresh.dorm.running and fresh.dorm.nodes.Bedsheet.is_visible_in_tree() and fresh.dorm.carried==(page.read.has("bottle") and not page.read.has("bedfoot"))
				ok=ok and fresh.dorm.boat.is_visible_in_tree()==page.read.has("ferry_port")
				ok=ok and fresh.dorm.stub.is_visible_in_tree()==page.read.has("dorm_ticket")
			"lastdesk":
				if fresh.read.has("recent_pixels"):
					ok=ok and fresh.read.recent_pixels.size()==529200 and fresh.ui.journal.LastPic.photo(fresh.read).get_image().get_data()==page.read.recent_pixels
					print("MESSAGE_RESTORED ",page.read.recent_pixels.size())
				ok=ok and fresh.term.blocks.Ticket.is_visible_in_tree() and not fresh.girl.visible
				if fresh.read.has("class_print"):
					ok=ok and fresh.graduation.picture.get_image().get_data()==page.read.class_print
					print("PRINT_RESTORED ",page.read.class_print.size())
			"roll": ok=ok and fresh.room.yard.is_visible_in_tree() and fresh.room.stub.is_visible_in_tree()
			"gatehouse":
				ok=ok and fresh.porter.land.now and fresh.porter.land.root.is_visible_in_tree()
				ok=ok and fresh.girl.visible and not fresh.room.visible and not fresh.dad.visible
				ok=ok and fresh.porter.land.entries[1].text==("吴秋兰" if page.read.has("porter_signed") else "")
			"window": ok=ok and fresh.dad.visible and fresh.room.parents[0].visible
			"return": ok=ok and fresh.dad.visible and not fresh.room.yard.visible
			"father": ok=ok and fresh.room.flakes.visible and fresh.dad.visible
			"monday": ok=ok and fresh.room.stub.is_visible_in_tree() and not fresh.dad.visible and fresh.girl.visible and fresh.girl.position==fresh.spring.rows.SEAT
			"northyard","yardmeal":ok=ok and fresh.eve.running and fresh.yard.land.outdoors and fresh.eve.lit==(page.id=="yardmeal") and fresh.yard.land.root.is_visible_in_tree()
			"snowcut","nightline","firelight","midnight":ok=ok and fresh.eve.running and fresh.eve.root.is_visible_in_tree() and (fresh.eve.pieces.FoldBlank.visible==(page.id=="snowcut")) and (page.id=="snowcut" or fresh.read.has("eve_paper") and fresh.eve.paper.is_visible_in_tree()) and (page.id!="firelight" or fresh.read.has("eve_message") and fresh.eve.lit)
			"watchdesk":ok=ok and fresh.clocks.running and fresh.clocks.room.node.is_visible_in_tree() and not fresh.market.running
			"noontable","reopen":ok=ok and fresh.market.running and fresh.market.shop.node.is_visible_in_tree() and fresh.market.adult==(page.id=="reopen") and fresh.market.shop.seats==page.read.get("noon_seats",fresh.market.Work.START)
			"exhibit": ok=ok and fresh.spring.exhibit.is_visible_in_tree() and fresh.spring.paper.albedo_texture.get_image().save_png_to_buffer()==page.read.charcoal
			"podium": ok=ok and fresh.mist.is_visible_in_tree() and fresh.girl.visible
			"ride": ok=ok and fresh.term.blocks.Cart.is_visible_in_tree()
			"dub":ok=ok and fresh.booth.running and fresh.girl.visible and fresh.booth.root.is_visible_in_tree() and not fresh.saturday.mounted
			"palace","racks": ok=ok and fresh.saturday.parked.is_visible_in_tree() and fresh.girl.visible and not fresh.saturday.mounted
			"snack": ok=ok and fresh.term.blocks.Cart.is_visible_in_tree() and fresh.read.has("charcoal")
			"terminal","send_17":ok=ok and fresh.lab.running and fresh.lab.room.node.is_visible_in_tree() and fresh.lab.room.form==(page.id=="send_17") and fresh.lab.Way.valid(fresh.read)
			"soda":ok=ok and fresh.park.ground.is_visible_in_tree() and fresh.girl.visible
			"bags","swipe","walkout":ok=ok and fresh.night.running and fresh.night.root.is_visible_in_tree() and fresh.night.dark==(page.id=="walkout") and fresh.night.nodes.MyBundle.visible==(page.id=="bags")
			"proof":ok=ok and fresh.morning.pile.is_visible_in_tree() and fresh.read.has("cap")
			"player":ok=ok and fresh.park.tape.is_visible_in_tree() and fresh.park.night and not fresh.dad.visible
			"rank": ok=ok and fresh.term.grade.is_visible_in_tree()
			"breakfast":ok=ok and fresh.meal.running and fresh.meal.tray.is_visible_in_tree()==page.read.has("dish") and fresh.meal.place==page.read.get("meal_place",-1)
			"slip": ok=ok and fresh.report.office.is_visible_in_tree() and fresh.report.keypad.size()==12 and not fresh.room.visible
			"girl":
				ok=ok and fresh.girl.visible and fresh.girl.hold_item=="book"
				ok=ok and fresh.room.book.is_visible_in_tree() and fresh.room.orange.is_visible_in_tree()
			"stand":
				ok=ok and fresh.girl.visible and fresh.pe.running and fresh.pe.field.root.is_visible_in_tree()
				ok=ok and fresh.pe.field.pieces.OldNumber.visible!=page.read.has("oldbib")
			_:
				print("No restore check for ",page.id)
				ok=false
		if not ok:
			broken.append(page.id)
			var changed=[]
			for field in page.read.keys()+fresh.read.keys():
				if field in changed:continue
				if page.read.has(field)!=fresh.read.has(field) or page.read.get(field)!=fresh.read.get(field):
					changed.append(field)
			print("RESTORE_MISMATCH ",page.id," phase=",fresh.phase," history=",fresh.ui.history==page.history,
				" page=",same_page," changed=",changed)
		else:
			print("RESUMED ",page.id," ",fresh.ui.history.size())
		fresh.queue_free()
		await tree.process_frame
	if not broken.is_empty():
		push_error("Bad restores at "+str(broken))
		tree.quit(2)
		return
	print("RESUME_PASS ",g.saves.pages.size())
	for j in g.ui.CONTENTS.size():
		var fresh=g.get_script().new()
		fresh.preview_save=true
		tree.root.add_child(fresh)
		await tree.physics_frame
		var ev=InputEventKey.new()
		ev.pressed=true
		ev.keycode=KEY_TAB
		fresh._input(ev)
		assert(fresh.ui.album)
		ev.keycode=KEY_0+j
		fresh._input(ev)
		ev.keycode=KEY_ENTER
		fresh._input(ev)
		await tree.physics_frame
		assert(fresh.phase==g.ui.CONTENTS[j][0])
		assert(fresh.ui.side_trip and not fresh.ui.title and not fresh.ui.album)
		var path=fresh.saves.prefix+fresh.phase+".dat"
		var before=FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
		fresh.saves.save(fresh)
		assert(before==(FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""))
		fresh.queue_free()
		await tree.process_frame
	print("CHAPTER_PASS ",g.ui.CONTENTS.size())
	await g.shutdown()
