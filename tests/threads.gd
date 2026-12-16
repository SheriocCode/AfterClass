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
func cross_references(g):
	var u=g.ui
	var a=u.atlas
	var s=a.slips
	var seen={}
	for i in Table.Book.STOPS.size():
		key(g,KEY_0+i)
		for j in a.stops(u).size():
			assert(j==a.branch)
			var start=a.selected_id(u)
			var first=s.select(u,a)
			if first!="":
				assert(not s.AREA.intersects(a.ENTER))
				for k in s.links.size():
					var target=s.first
					assert(target not in seen,"Reused slip "+target)
					seen[target]=start
					if k%2:
						press(g,a.takeoff(u)*s.AREA.get_center())
					else:key(g,KEY_V)
					assert(a.invites.active and a.invites.note().id==target)
					assert(Table.stop_for(a.invites.note().entry)==start)
					key(g,KEY_ESCAPE)
					assert(u.album and not a.invites.active and start==a.selected_id(u))
					if not k%2:key(g,KEY_BRACKETRIGHT)
					else:press(g,a.takeoff(u)*s.AFTER.get_center())
				assert(s.first==first)
			for z in a.stops(u).size():
				var box=a.stub(u)*a.row(z,a.stops(u).size())
				assert(not box.intersects(a.takeoff(u)*s.AREA),"A station occludes the illustration")
			key(g,KEY_DOWN)
	var total=0
	for pile in s.Trail.PILES:total+=pile.notes.size()
	assert(seen.size()==total)
	key(g,KEY_7)
	for i in 3:key(g,KEY_DOWN)
	assert(a.selected_id(u)=="noontable")
	key(g,KEY_TAB)
	assert(a.selected_id(u)=="noontable" and a.thread)
	key(g,KEY_TAB)
	assert(a.selected_id(u)=="noontable" and not a.thread)
	print("ATLAS_CROSS_LINKS ",total)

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
	a.now={"north_alone":true,"north_cut":"rainbow","north_fare":true,"opened":1,"rail_wait":true,"rail_marks":[],"snack":true,"fish":true,"seat_for":"door","class_print":PackedByteArray(),"recent_to":"me","fish_by":2,"paw_mark":1,"glass_path":[1,5,1],"rain_reply":"mail"}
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
			if Table.THREAD[i][0]=="食堂的猫" and id=="breakfast":
				assert(a.slips.select(u,a)=="paw")
				await snap("people_paw")
			if Table.THREAD[i][0]=="小满妈妈" and id=="noontable":
				assert(a.slips.select(u,a)=="beads")
				await snap("people_qiulan")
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
	cross_references(g)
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
