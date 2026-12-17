extends SceneTree
# Exercise prop interactions without mutating a real save.
var g
func _initialize():call_deferred("run")
func snap(id,n=13):
	for i in n:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("HEM_VIEW ",id)
func tap(code):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	g._input(ev)
func wheel(button):
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=button
	g._input(e)

func click(pos):
	var ev=InputEventMouseButton.new()
	ev.position=pos
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	g._input(ev)
func drag(pos):
	var ev=InputEventMouseMotion.new()
	ev.position=pos
	g._input(ev)

func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix="user://afterclass06_test_pocket_"
	g.saves.preview(g,"newmate")
	var u=g.ui
	var p=u.pocket
	p.mode=1
	u.hint_time=.0
	u.date_time=.0
	u.side_trip=false
	g.saves.save(g)
	await snap("hem",47)
	assert(not p.list.is_empty() and p.visible)
	var spot=g.player.transform
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	assert(p.peek=="Rubber" and not paused)
	await snap("hem_glance",20)
	wheel(MOUSE_BUTTON_MIDDLE)
	assert(p.pin.use=="borrow" and not paused)
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	wheel(MOUSE_BUTTON_MIDDLE)
	assert(p.pin.is_empty() and not u.album)
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	assert(p.peek=="Pen" and g.player.transform.is_equal_approx(spot))
	wheel(MOUSE_BUTTON_MIDDLE)
	assert(p.opened and paused and p.list[p.cursor]=="Pen" and p.carried=="")
	tap(KEY_ESCAPE)
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	tap(KEY_I)
	assert(p.opened and paused and not u.log_open)
	await snap("open_pocket",39)
	assert(p.pending("Rubber")=="borrow" and p.prop.view)
	p.select(g,p.list.find("Pen"))
	tap(KEY_SPACE)
	assert(p.carried=="Pen" and p.cursor==0 and g.saves.read_page("newmate").read.pouch_keep=="Pen")
	tap(KEY_G)
	assert(not p.opened and u.album and u.atlas.county.active)
	await snap("bag_here")
	tap(KEY_ESCAPE)
	tap(KEY_I)
	tap(KEY_B)
	assert(u.journal.opened and not p.opened)
	tap(KEY_I)
	assert(p.opened and not u.journal.opened)
	tap(KEY_ESCAPE)
	for i in [2,0,1]:
		tap(KEY_F4)
		assert(p.mode==i)
		if i==0:
			wheel(MOUSE_BUTTON_WHEEL_UP)
			assert(p.remaining==.0 and not p.opened and p.pin.is_empty())
	u.hint_time=.0
	g.place(Vector3(1.71,0,3.61),g.spots.seat[0])
	p.open(g,"Rubber")
	for v in [2,0,1]:
		click(u.size*.5+p.VISIBILITY.get_center())
		assert(p.mode==v and p.opened and paused and is_zero_approx(u.hint_time))
	tap(KEY_E)
	assert(not p.opened and not paused and p.pin.use=="borrow")
	await snap("hem_breeze",27)
	g.place(Vector3(-2.08,0,1.27),g.spots.seat[0])
	await snap("lend_it",14)
	assert(p.hot=="borrow" and p.near_ink)
	p.mode=2
	assert(p.offer(u)==["Rubber","在课桌上盖个「借」"])
	await snap("stamp_here",4)
	p.mode=0
	assert(p.offer(u).is_empty())
	p.mode=1
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	await snap("hem_in_use",16)
	wheel(MOUSE_BUTTON_WHEEL_DOWN)
	assert(p.peek=="Rubber")
	await snap("hem_stamp")
	tap(KEY_I)
	assert(p.list[p.cursor]=="Rubber")
	await snap("lending",35)
	var center=u.size*.5+p.MEASURE.get_center()
	click(center)
	drag(center+Vector2(42,227))
	assert(p.prop.drag and p.prop.verso and p.prop.shifted)
	var ev=InputEventMouseButton.new()
	ev.position=center+Vector2(42,227)
	ev.button_index=MOUSE_BUTTON_LEFT
	g._input(ev)
	assert(not p.prop.drag and p.prop.verso)
	tap(KEY_I)
	tap(KEY_R)
	assert(p.talking and u.caption!="" and p.pin.is_empty())
	await snap("chalked",14)
	for i in 16:
		if u.caption=="":break
		tap(KEY_E)
	assert(g.phase=="newmate" and not p.talking and g.read.has("pouch_borrow"))
	var saved=g.saves.read_page("newmate")
	assert(saved.read.get("pouch_borrow",false) and saved.read.pouch_keep=="Pen")
	tap(KEY_R)
	assert(not p.talking)
	u.side_trip=true
	g.read.erase("pouch_borrow")
	p.old_key=""
	wheel(MOUSE_BUTTON_WHEEL_UP)
	wheel(MOUSE_BUTTON_WHEEL_UP)
	assert(p.peek=="Rubber")
	wheel(MOUSE_BUTTON_MIDDLE)
	assert(p.talking and u.caption!="" and not paused)
	for i in 16:
		if u.caption=="":break
		tap(KEY_E)
	assert(g.read.has("pouch_borrow") and not p.talking)
	tap(KEY_I)
	for i in 2:tap(KEY_DOWN)
	g.read.underline=["陈小满","你放那儿温着。等会儿给我一半。"]
	var files=p.list.duplicate()
	assert(p.prop.items.size()==p.Notes.OBJECT.size())
	var proofs=Image.create(4*422,4*311,false,Image.FORMAT_RGB8)
	var j=0
	var suffix="a"
	for k in p.Notes.OBJECT:
		p.list=[k]
		p.select(g,0)
		assert(p.prop.items[k].visible)
		await snap("hem_"+k,29)
		for side in 2:
			if side==1:
				tap(KEY_F)
				await snap("hem_"+k+"_back",34)
				assert(p.prop.verso)
			var frame=root.get_texture().get_image()
			var item=frame.get_region(Rect2i(frame.get_size()/2+Vector2i(0,-355),Vector2i(588,432)))
			item.convert(Image.FORMAT_RGB8)
			item.resize(422,311,Image.INTERPOLATE_LANCZOS)
			proofs.blit_rect(item,Rect2i(0,0,422,311),Vector2i(j%4*422,(j%16)/4*311))
			j+=1
			if j%16==0:
				proofs.save_png("res://.test/inspect_"+suffix+".png")
				suffix="b"
	p.list=files
	p.select(g,0)
	tap(KEY_ESCAPE)
	assert(not paused)
	if not g.last_bus.body:g.last_bus.install(g)
	for id in p.Notes.USES:
		var entry=p.Notes.USES[id]
		if entry[0]=="west":assert(g.west.OBJECTS.has(entry[2]),id)
		else:assert(g.spots.has(entry[2]),id+" no spot "+entry[2])
	g.go_west(0)
	await snap("hem_rain",32)
	assert(p.pending("Tape")=="silk")
	g.place(p.at(g,"request")+Vector3(.05,-p.at(g,"request").y,1.02),p.at(g,"request"))
	p.open(g,"Tape")
	tap(KEY_E)
	assert(p.talking)
	for i in 18:
		if u.caption=="":break
		tap(KEY_E)
	assert(g.west.active and not p.talking and g.read.has("pouch_silk"))
	print("POCKET_PASS ",p.Notes.OBJECT.size()," ",p.Notes.USES.size())
	await g.shutdown()
