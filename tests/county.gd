extends SceneTree
const Game=preload("res://scripts/main.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
var g
var a
var u
var map
func _initialize():call_deferred("run")
func key(c):
	var e=InputEventKey.new()
	e.keycode=c
	e.pressed=true
	g._input(e)
func press(p):
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=a.takeoff(u)*p
	g._input(e)
func choose_row(j):
	var p=map.row(j).get_center()
	if j!=map.selected:
		press(p)
		assert(map.selected==j and u.album and map.active)
	press(p)
func snap(name):
	if DisplayServer.get_name()=="headless":return
	for j in 49:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)
# Click the actual ink for each destination from a running story. Keep
# its preview open until the player can return using the normal key.
func through_every_door(ids):
	var origin=g.player.transform
	for id in ids:
		var address=map.pick(id)
		key(KEY_G)
		assert(paused and map.active and u.album)
		if map.place==address.x:key(KEY_LEFT)
		press(map.zone(address.x).get_center())
		assert(map.place==address.x and map.selected==0)
		for i in map.folds[map.place].size():
			var page=map.folds[map.place][i]
			if address.y>=page[0] and address.y<page[1] and i!=map.leaf():
				press(map.ear(i).get_center())
				break
		var box=map.row(address.y)
		assert(box.has_area() and Rect2(Vector2.ZERO,u.size).encloses(a.takeoff(u)*box),id)
		choose_row(address.y)
		for i in 5:await process_frame
		var preview=current_scene
		assert(preview!=g and preview.origin==g and preview.ui.side_trip,id)
		assert(preview.phase==id and not paused,"Clicked "+id+" and reached "+preview.phase)
		var back=InputEventKey.new()
		back.keycode=KEY_BACKSPACE
		back.pressed=true
		preview._input(back)
		for i in 5:await process_frame
		assert(current_scene==g and not g.locked and not u.album and origin.is_equal_approx(g.player.transform),"Return "+id)
		print("PIN_TRIP ",id)
	print("PINS_PASS ",ids.size())

func run():
	g=Game.new()
	g.preview_save=true
	current_scene=null
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	u=g.ui
	a=u.atlas
	map=a.county
	key(KEY_M)
	key(KEY_4)
	for j in 3:key(KEY_DOWN)
	key(KEY_G)
	assert(map.active and map.current_id()=="dub")
	var ids=[]
	for j in map.PLACES.size():
		var place=map.PLACES[j]
		assert(place[5].margin.size()==3 and map.Items.USES.has(place[5].margin[0]))
		var coord=place[2]+place[5].paste
		assert(a.ink.BOUNDS.has_point(coord))
		assert(a.ink.tuck(map,"keys",place[2])==coord,place[0])
		assert(a.ink.tuck(map,"keys",place[2]+place[3])==coord,place[0])
		for k in range(j):assert(not map.zone(k).intersects(map.zone(j)),"%d and %d overlap"%[j,k])
		assert(Rect2(Vector2.ZERO,u.size).encloses(a.takeoff(u)*map.zone(j)))
		for item in map.lines[j]:
			assert(not item[0] in ids)
			ids.append(item[0])
			assert(map.pick(item[0]).x==j and item[0] in map.ThreadBook.QUESTION)
			assert(map.ThreadBook.root_of(item[0])>=0)
	assert(ids.size()==Book.PAGES.size()+1 and "stop" in ids)
	for id in Book.PAGES:assert(id in ids)
	for set_ids in Book.CHAPTERS:
		for phase in set_ids.split(" "):assert(map.opening(phase) in ids)
	await snap("county_town")
	key(KEY_HOME)
	assert(map.current_id()=="stop")
	for j in map.PLACES.size():
		assert(map.place==j)
		for i in map.lines[j].size():
			assert(map.selected==i and map.current_id()==map.lines[j][i][0])
			var box=map.row(i)
			assert(box.has_area() and box.end.y<=508 and not box.intersects(a.ENTER))
			for n in map.lines[j].size():
				if n!=i:assert(not box.intersects(map.row(n)))
			if map.current_id()=="noontable":await snap("county_market")
			if map.current_id()=="terminal":await snap("county_pair")
			if map.current_id()=="raincheck":await snap("county_slate")
			if map.current_id()=="mailbox":await snap("county_station")
			key(KEY_DOWN)
		key(KEY_RIGHT)
	press(map.zone(map.WEST).get_center())
	key(KEY_E)
	assert(a.campus and not map.active)
	press(a.TOWN.get_center())
	assert(map.active and map.place==map.WEST)
	key(KEY_0)
	assert(not map.active and not a.thread and not a.campus and a.branch==0)
	press(a.TOWN.get_center())
	press(map.zone(9).get_center())
	assert(map.folds[9].size()==4 and map.current_id()=="northyard")
	await snap("county_snow")
	key(KEY_PAGEUP)
	assert(map.current_id()=="homebus" and not map.row(0).has_area())
	await snap("county_return")
	key(KEY_PAGEDOWN)
	assert(map.current_id()=="northyard")
	press(map.ear(2).get_center())
	assert(map.current_id()=="longstreet" and not map.row(7).has_area())
	await snap("county_bridge")
	press(map.ear(1).get_center())
	key(KEY_DOWN)
	await snap("county_field")
	assert(map.current_id()=="apricot")
	key(KEY_G)
	assert(not map.active and u.leaf==7 and a.stops(u)[a.branch][0]=="apricot")
	key(KEY_G)
	choose_row(map.pick("hill").y)
	assert(g.phase=="hill" and u.side_trip and g.north.running and not paused and not u.album)
	g.ui.side_trip=false
	var where=g.player.transform
	# A private save can be more specific than a public chapter index.
	key(KEY_G)
	assert(map.active and map.current_id()=="hill")
	press(map.zone(8).get_center())
	choose_row(4)
	for i in 5:await process_frame
	assert(current_scene!=g and current_scene.june.running and current_scene.origin==g)
	current_scene.resume_preview()
	for i in 6:await process_frame
	assert(current_scene==g and where.is_equal_approx(g.player.transform) and g.north.running)
	if "--all-pins" in OS.get_cmdline_user_args():await through_every_door(ids)
	print("COUNTY_PASS ",ids.size()," pages from ",map.PLACES.size()," locations, branch and return")
	await g.shutdown()
