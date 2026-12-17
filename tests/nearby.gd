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
	for j in 14:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)
func spawn(page):
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix="user://afterclass06_test_near_"
	u=g.ui
	a=u.atlas
	map=a.near
	if page!="":g.saves.preview(g,page)

func retire():
	if paused:key(KEY_ESCAPE)
	current_scene=null
	g.free()
	await process_frame

func run():
	spawn("")
	key(KEY_N)
	assert(not u.album)
	key(KEY_M)
	key(KEY_N)
	assert(u.album and not map.active)
	key(KEY_ESCAPE)
	g.last_bus.install(g)
	key(KEY_E)
	for i in 4:await process_frame
	var items=map.Things
	g.read["cap"]=true
	for id in items.USES:
		var def=items.USES[id]
		if def[0]=="west":continue
		var original=g.phase
		g.phase=def[0].split(" ")[0]
		u.pocket.ensure(g)
		assert(u.pocket.pending(def[1])==id,id+" not packed")
		assert(map.Things.action(id,{}).size()>1)
		assert(g.snd.bank.has(def[5]),id+" missing sound")
		assert(g.spots.has(def[2]),id+" no place")
		g.phase=original
	for item in items.OBJECT:
		assert(items.OBJECT[item][3] in a.Book.PAGES or items.OBJECT[item][3]=="stop")
	var count=0
	for group in Book.CHAPTERS:
		for id in group.split(" "):
			if id in preload("res://scripts/chapters/timetable.gd").RIDING:continue
			g.phase=id
			var at=g.spots[id][0]
			g.place(at+Vector3(0,-at.y,.66),at)
			map.enter(g)
			if id=="oldfair":
				assert(g.fair.land.boulders.is_empty() and map.small.size()==5)
			assert(map.day!="",id)
			assert(not u.pocket.list.is_empty())
			if id not in items.FEVER and id not in ["saddle","gate"]:
				assert(map.slots.any(func(s):return s.id==id),id)
				for task in u.pocket.actions.values():
					assert(map.slots.any(func(s):return s.use==task),id+" cannot see "+task)
			else:assert(not map.quiet or map.slots.is_empty())
			count+=1
	map.active=false
	g.phase="stop"
	await retire()
	for page in ["newmate","breakfast","dub","apricot","oldfair","hill","stand","bags","dorm","player","raincheck","stop"]:
		spawn(page)
		for frame in 6:await process_frame
		if page=="apricot":
			g.place(g.north.P+Vector3(-5,0,-4.17),g.spots.screen_door[0])
		var old=g.player.transform
		if page=="newmate":
			key(KEY_ESCAPE)
			assert(paused and u.paused)
		key(KEY_N)
		assert(u.album and paused and map.active,page)
		if page=="oldfair":
			assert(g.fair.land.running and g.fair.land.boulders.size()==16)
			assert(map.shapes.filter(func(s):return s[2]==.266).size()==16)
			for j in 16:
				var rock=g.fair.land.parts["OldStone%02d"%j]
				var c=rock.position+rock.get_aabb().get_center()
				assert(map.shapes.any(func(s):return s[0].get_center().is_equal_approx(Vector2(c.x,c.z))))
		await snap("near_"+page)
		if page=="newmate":
			key(KEY_HOME)
			assert(map.slots[map.selected].use=="borrow")
			key(KEY_I)
			assert(u.pocket.opened and not u.album and u.pocket.prop.name=="Rubber")
			key(KEY_N)
			assert(not u.pocket.opened and map.active)
			press(map.slots[0].pin)
			assert(not u.album and u.pocket.pin.use=="borrow" and not paused)
			assert(g.player.transform==old)
			key(KEY_M)
			press(a.AROUND.get_center())
			assert(map.active and map.is_pinned(u.pocket,map.selected))
			key(KEY_E)
			assert(u.pocket.pin.is_empty() and not paused)
			key(KEY_N)
			key(KEY_F)
			assert(a.campus and not map.active)
			key(KEY_N)
		if page=="player":
			assert(map.quiet and map.slots.is_empty() and not u.pocket.on_screen)
		else:
			assert(map.slots.size()>0)
			for index in map.slots.size():
				key(KEY_DOWN)
				assert(map.selected>=map.first and map.selected<map.first+map.LIMIT)
				assert(map.LEFT.grow(52.).has_point(map.slots[map.selected].pin))
			key(KEY_END)
			press(map.list_hit(map.selected).get_center())
			assert(not u.album and not paused and not u.pocket.pin.is_empty())
			key(KEY_N)
		key(KEY_G)
		assert(a.county.active and not map.active)
		key(KEY_N)
		key(KEY_TAB)
		assert(a.thread and not map.active)
		key(KEY_N)
		key(KEY_3)
		assert(not a.thread and not map.active and u.leaf==3)
		key(KEY_N)
		key(KEY_N)
		assert(not u.album and not paused and g.phase==page)
		if page!="stop":await retire()
	key(KEY_X)
	for j in 4:await process_frame
	key(KEY_N)
	assert(g.west.active and map.active and map.slots.size()>16)
	key(KEY_RIGHT)
	assert(map.first==map.LIMIT)
	await snap("near_west")
	key(KEY_X)
	assert(not paused and not g.west.active)
	print("NEAR_PASS ",count," phases / ",items.USES.size()," uses")
	await g.shutdown()
