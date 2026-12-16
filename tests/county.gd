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
func snap(name):
	if DisplayServer.get_name()=="headless":return
	for j in 49:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)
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
	for i in map.pick("apricot").y:key(KEY_DOWN)
	await snap("county_field")
	assert(map.current_id()=="apricot")
	key(KEY_G)
	assert(not map.active and u.leaf==7 and a.stops(u)[a.branch][0]=="apricot")
	key(KEY_G)
	press(map.row(map.pick("hill").y).get_center())
	assert(g.phase=="hill" and u.side_trip and g.north.running and not paused and not u.album)
	g.ui.side_trip=false
	var where=g.player.transform
	# A private save can be more specific than a public chapter index.
	key(KEY_G)
	assert(map.active and map.current_id()=="hill")
	press(map.zone(8).get_center())
	press(map.row(4).get_center())
	for i in 5:await process_frame
	assert(current_scene!=g and current_scene.june.running and current_scene.origin==g)
	current_scene.resume_preview()
	for i in 6:await process_frame
	assert(current_scene==g and where.is_equal_approx(g.player.transform) and g.north.running)
	print("COUNTY_PASS ",ids.size()," pages from ",map.PLACES.size()," locations, branch and return")
	await g.shutdown()
