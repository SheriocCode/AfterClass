extends "res://tests/byway.gd"

func room():
	spawn()
	g.saves.preview(g,"lastdesk")
	u.side_trip=false
	g.read["field_dad"]=true
	g.read["tile_first"]="sister"
	g.read["town_cake"]=1
	g.read["town_turn"]=2
	g.read["patch_note"]="post"
	g.saves.save(g)
	await skip(9)
	aim("lastdesk",Vector3(147.54,.0,-1.08))
	tap(KEY_E)
	await talk()
	assert(g.phase=="lastglass")
	aim("lastglass",Vector3(146.72,.0,1.287))
	tap(KEY_E)
	await skip(8)
	assert(g.mist.open and u.drawing)

func shapes():
	var s=g.mist.sill
	for id in ["hoop","hill","marble","potato","tin","spoon","roller","pole","bun","fruit","pencil","book","stair","pear","mail","knot","moon","seed","sun","mug","leaf"]:
		var tex=s.pencil.get_mask(id)
		if hardware:
			var rect=tex.get_image().get_used_rect()
			assert(tex.get_width()==256 and rect.size.x>94 and not rect.has_point(Vector2i(0,0)))
	var cold=s.Lines.read({"grove_water":6,"creek_leaf":"send"})
	assert(cold.is_empty())
	assert(s.Lines.read({"dorm_ticket":true}).is_empty() and s.Lines.read({"gate_boat":true}).is_empty())
	var seats={"dorm_ticket":true,"gate_boat":true,"sill_pair":["pencil","hoop"]}
	assert(s.Lines.valid(seats) and s.Lines.read(seats)[1][0].id=="hoop")
	var pair=s.Lines.read({"grove_water":7,"creek_leaf":"keep"})
	assert(pair[0][0].id=="pencil" and pair[1].size()==2)
	assert(not s.Lines.valid({"grove_water":6,"sill_pair":["pencil","mug"]}))
	assert(s.Lines.valid({"grove_water":7,"sill_pair":["pencil","mug"]}))

func early_exit():
	var s=g.mist.sill
	for resolution in ([Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)] if hardware else [root.size]):
		root.size=resolution
		await frames(8)
		assert(s.hit(u.size*.5)==-1)
		for i in 2:
			var point=g.eye.unproject_position(s.panes[i].global_position)
			assert(s.hit(point)==i)
			mouse(point)
			mouse(point,false)
			assert(s.selected==i)
		await skip(44)
		await snap("sill_"+str(resolution.x))
	var past=u.history.size()
	tap(KEY_E)
	await talk()
	await skip(87)
	assert(u.final and not g.read.has("sill_pair") and not s.open)
	assert(u.history.size()-past<15)
	for j in u.stack.pages.size():
		if u.stack.pages[u.stack.focus].key=="sill":break
		tap(KEY_RIGHT)
	tap(KEY_Z)
	tap(KEY_UP)
	assert(u.stack.mist_open() and u.stack.panes.side==0)
	assert(not u.stack.panes.pinned and u.stack.panes.page==[0,0])
	tap(KEY_DOWN)
	tap(KEY_DOWN)
	assert(u.stack.panes.page==[0,1] and not g.read.has("sill_pair"))
	print("SILL_PASS ",other)
	await g.shutdown()

func test():
	root.size=Vector2i(1280,720)
	await room()
	shapes()
	if other:
		await early_exit()
		return
	var s=g.mist.sill
	assert(s.open and s.rows[0].size()==2 and s.rows[1].size()==2 and s.panes[0].visible)
	await skip(97)
	var at=root.size*.5
	mouse(at)
	assert(g.mist.held)
	tap(KEY_ESCAPE)
	assert(paused and not g.mist.held and s.open)
	tap(KEY_ESCAPE)
	g.mist.bicycle()
	await skip(69)
	var picture=hash(g.mist.marks.get_data())
	await snap("sill_room")
	mouse(Vector2(193,356))
	mouse(Vector2(193,356),false)
	assert(s.selected==0 and not g.mist.held and hash(g.mist.marks.get_data())==picture)
	await skip(38)
	await snap("sill_hill")
	tap(KEY_RIGHT)
	tap(KEY_RIGHT)
	await skip(44)
	await snap("sill_letter")
	tap(KEY_F)
	await skip(21)
	assert(g.read.sill_pair==["hill","moon"])
	await snap("sill_pinned")
	var save=g.saves.read_page("lastdesk")
	assert(not save.is_empty() and save.read.get("sill_pair")==g.read.sill_pair and hash(save.marks)==picture)
	assert(not s.Lines.valid({"sill_pair":["tin","mail"]}))
	assert(not s.Lines.valid({"sill_pair":true}))
	await skip(107)
	tap(KEY_E)
	await talk()
	await skip(79)
	assert(u.final and not u.steam and not s.panes[0].visible)
	var stack=u.stack
	for i in stack.pages.size():
		if stack.pages[stack.focus].key=="sill":break
		tap(KEY_RIGHT)
	tap(KEY_Z)
	await skip(54)
	assert(stack.mist_open())
	await snap("sill_card")
	var words=stack.panes.reverse()
	var button=stack.card_pose(u)*stack.panes.AREA[0].get_center()
	mouse(button)
	assert(stack.panes.side==0)
	await snap("sill_words")
	tap(KEY_UP)
	assert(stack.panes.page==[1,1])
	tap(KEY_DOWN)
	tap(KEY_DOWN)
	assert(stack.panes.page==[1,0])
	await snap("sill_mail")
	tap(KEY_SPACE)
	assert(stack.panes.page==[0,1] and words==stack.panes.reverse())
	tap(KEY_F)
	await skip(44)
	if hardware:
		tap(KEY_P)
		await frames(6)
		assert(stack.last_path.begins_with("res://.test/") and FileAccess.file_exists(stack.last_path))
	await snap("sill_post")
	assert(not stack.front and g.read.sill_pair==["hill","moon"])
	print("SILL_PASS ",other)
	await g.shutdown()
