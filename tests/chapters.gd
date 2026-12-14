extends RefCounted
# Exercise the same title navigation and stage restoration used by the player.
func run(g):
	var tree=g.get_tree()
	await tree.process_frame
	if g.saves.pages.size()!=g.saves.PAGES.size():
		push_error("Expected a full QA route before loading bookmarks.")
		tree.quit(2)
		return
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
		fresh._input(ev)
		await tree.physics_frame
		var ok=fresh.phase==page.id and fresh.ui.history==page.history and fresh.read==page.read and not fresh.ui.title
		ok=ok and fresh.truth==page.truth and fresh.heard==page.heard and fresh.wish==page.wish and fresh.praised==page.praised
		ok=ok and hash(fresh.mist.marks.get_data())==hash(page.marks)
		match page.id:
			"camera": ok=ok and fresh.term.blocks.PhotoDay.is_visible_in_tree() and fresh.girl.visible
			"lastdesk": ok=ok and fresh.term.blocks.Ticket.is_visible_in_tree() and not fresh.girl.visible
			"roll": ok=ok and fresh.room.yard.is_visible_in_tree() and fresh.room.stub.is_visible_in_tree()
			"window": ok=ok and fresh.dad.visible and fresh.room.parents[0].visible
			"return": ok=ok and fresh.dad.visible and not fresh.room.yard.visible
			"father": ok=ok and fresh.room.flakes.visible and fresh.dad.visible
			"monday": ok=ok and fresh.room.stub.is_visible_in_tree() and not fresh.dad.visible
			"podium": ok=ok and fresh.mist.is_visible_in_tree() and fresh.girl.visible
			"ride": ok=ok and fresh.term.blocks.Cart.is_visible_in_tree()
			"rank": ok=ok and fresh.term.grade.is_visible_in_tree()
			_: ok=ok and fresh.girl.visible
		if not ok:
			push_error("Bad restore at "+str(page.id))
			tree.quit(2)
			return
		print("RESUMED ",page.id," ",fresh.ui.history.size())
		fresh.queue_free()
		await tree.process_frame
	print("RESUME_PASS ",g.saves.pages.size())
	await g.shutdown()
