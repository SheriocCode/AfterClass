extends SceneTree
const Game=preload("res://scripts/main.gd")
const Table=preload("res://scripts/ui/threads.gd")
func _initialize():call_deferred("run")
func key(g,c):
	var e=InputEventKey.new()
	e.keycode=c
	e.pressed=true
	g._input(e)
func press(g,p):
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=p
	g._input(e)
func snap(name):
	if DisplayServer.get_name()=="headless":return
	for j in 7:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
func run():
	var g=Game.new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	var a=g.ui.atlas
	var u=g.ui
	key(g,KEY_M)
	key(g,KEY_TAB)
	assert(u.album and a.thread)
	a.now={"north_alone":true,"north_cut":"rainbow","north_fare":true,"opened":1,"rail_wait":true,"rail_marks":[],"snack":true,"fish":true,"seat_for":"door","class_print":PackedByteArray(),"recent_to":"me"}
	var n=0
	for i in Table.THREAD.size():
		assert(a.who==i)
		var entries=a.stops(u)
		for j in entries.size():
			var id=entries[j][0]
			var ch=Table.root_of(id)
			assert(ch>=0 and (id=="stop" or id in Table.Book.PAGES))
			assert(a.branch==j and Table.QUESTION.has(id))
			var bounds=a.stub(u)*a.row(j,entries.size())
			assert(Rect2(Vector2.ZERO,u.size).encloses(bounds))
			for z in range(j):assert(not a.row(z,entries.size()).intersects(a.row(j,entries.size())))
			if i==0 and id=="apricot":await snap("people_xiaoman")
			if i==2 and id=="roll":await snap("people_father")
			key(g,KEY_DOWN)
			n+=1
		key(g,KEY_RIGHT)
	key(g,KEY_TAB)
	assert(not a.thread)
	for i in Table.Book.STOPS.size():
		key(g,KEY_0+i)
		var links=a.stops(u)
		for j in links.size():
			assert(Table.QUESTION.has(links[j][0]))
			for z in range(j):assert(not a.row(z,links.size()).intersects(a.row(j,links.size())))
			if links[j][0]=="stop":await snap("begin_line")
			if links[j][0]=="lastdesk":await snap("end_line")
			key(g,KEY_DOWN)
	press(g,a.takeoff(u)*a.PERSON.get_center())
	assert(a.thread and not a.campus)
	press(g,a.takeoff(u)*a.PATH[0])
	var j=0
	for item in a.stops(u):
		if item[0]=="apricot":break
		j+=1
	press(g,a.stub(u)*a.row(j,a.stops(u).size()).get_center())
	assert(u.side_trip and not u.album and g.phase=="apricot" and g.north.running)
	print("THREADS_PASS ",Table.THREAD.size()," links ",n)
	await g.shutdown()
