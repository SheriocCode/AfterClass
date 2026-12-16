extends SceneTree
const Game=preload("res://scripts/main.gd")
const Road=preload("res://scripts/play/rail_lines.gd")
const PREFIX="user://afterclass06_test_book_"
var g
var u
var day
var table
var hardware=DisplayServer.get_name()!="headless"

func _initialize():call_deferred("test")

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	day=g.folio
	table=day.game

func key(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	g._input(e)

func mouse(point,down=true):
	var e=InputEventMouseButton.new()
	e.position=point
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	g._input(e)

func frames(n=7):
	for k in n:await process_frame

func snap(tag):
	if not hardware:return
	for i in 7:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/thumb_"+tag+".png")==OK)

func aim(id,pos):
	g.place(pos,g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Aim "+id+": "+str(g.active))

func tap(k):
	key(k)
	key(k,false)

func talk():
	for j in 74:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		tap(KEY_E)
	assert(false,"Unending dialogue")

func skip(n):
	for j in n:await physics_frame



func point(p):
	var q=(p/Road.SIZE-Vector2(.5,.5))*table.Book.SIZE
	return table.point(Vector3(q.x,table.Book.TOP,q.y))

func move_pointer(p):
	var ev=InputEventMouseMotion.new()
	ev.position=p
	ev.relative=Vector2(24.,.0)
	g._input(ev)

func take():
	assert("thumbbook" in g.offered())
	aim("thumbbook",Vector3(148.057,0,-.872))
	tap(KEY_E)
	await talk()
	assert(g.focusing and u.game==table and table.stage=="line")

func set_room():
	spawn()
	g.saves.preview(g,"lastdesk")
	u.side_trip=false
	g.saves.save(g)
	await skip(9)

func draw_line(h):
	var a=point(Vector2(696,h+55.))
	var b=point(Vector2(530,h))
	var c=point(Vector2(353,h+29.))
	mouse(a)
	move_pointer(b)
	move_pointer(c)
	mouse(c,false)
	assert(table.rules.drawn and Road.valid(table.rules.record()))

func travel():
	await set_room()
	aim("thumbbook",Vector3(148.054,0,-.827))
	await snap("desk")
	await take()
	await snap("open")
	tap(KEY_UP)
	tap(KEY_UP)
	assert(table.rules.region()==0)
	tap(KEY_Z)
	tap(KEY_Z)
	assert(not table.rules.drawn)
	var b=point(Vector2(507.,495.))
	mouse(b)
	assert(table.dragging)
	tap(KEY_ESCAPE)
	assert(paused and not table.dragging and not table.rules.drawn)
	tap(KEY_ESCAPE)
	assert(not paused)
	tap(KEY_X)
	await talk()
	assert(not u.game and not g.focusing and not g.read.has("thumbbook") and g.phase=="lastdesk")
	aim("lastdesk",Vector3(147.582,0,-.782))
	tap(KEY_E)
	await talk()
	assert(g.phase=="lastglass" and not g.focusing)
	await take()
	for sz in [Vector2i(1024,768),Vector2i(1920,812),Vector2i(1280,720)]:
		if not hardware and sz.x!=1280:continue
		root.size=sz
		await frames(5)
		var p=Vector2(541.,189.)
		var q=table.relative(point(p))*Road.SIZE
		assert(q.distance_to(p)<1.)
		draw_line(236.)
		assert(table.rules.region()==0)
		await snap("line"+str(sz.x))
		tap(KEY_Z)
	draw_line(497.)
	assert(table.rules.region()==2)
	tap(KEY_E)
	assert(table.stage=="mark")
	var at=point(Vector2(311.,399.))
	mouse(at)
	move_pointer(point(Vector2(896.,454.)))
	mouse(point(Vector2(896.,454.)),false)
	assert(table.rules.stop()==2)
	await snap("pick")
	if hardware:
		mouse(table.labels[11].get_center())
		mouse(table.labels[11].get_center(),false)
	else:tap(KEY_E)
	assert(table.stage=="run" and table.playing)
	await skip(97)
	await snap("run")
	tap(KEY_ESCAPE)
	assert(paused and not table.playing)
	var i=table.cursor
	await skip(6)
	assert(table.cursor==i)
	tap(KEY_ESCAPE)
	tap(KEY_RIGHT)
	assert(table.cursor==i+1)
	tap(KEY_Z)
	tap(KEY_Z)
	assert(table.stage=="line")
	tap(KEY_1)
	tap(KEY_E)
	tap(KEY_2)
	tap(KEY_E)
	assert(table.stage=="run" and table.rules.region()==0 and table.rules.stop()==1)
	await skip(134)
	await snap("roof")
	await skip(147)
	assert(not table.playing and table.touched)
	await snap("end")
	tap(KEY_SPACE)
	assert(table.playing and table.cursor==0)
	tap(KEY_E)
	tap(KEY_E)
	assert(not u.game and Road.check(g.read) and g.phase=="lastglass")
	var expected=day.later(g.read)
	assert(expected==day.NOTES[0][1])
	await talk()
	assert("thumbbook" not in g.offered())
	var data=g.saves.read_page("lastdesk")
	assert(data and data.read.rail_story==g.read.rail_story)
	g.free()
	await frames(3)
	spawn()
	g.saves.restore_data(g,data)
	assert(g.phase=="lastdesk" and not "thumbbook" in g.offered())
	assert(day.later(g.read)==expected)
	aim("lastdesk",Vector3(147.541,.0,-.841))
	tap(KEY_E)
	await talk()
	assert(g.phase=="lastglass")
	aim("lastglass",Vector3(146.72,.0,1.287))
	tap(KEY_E)
	assert(expected[0] in g.timeline or u.caption==expected[0].get_slice("|",1))
	await frames(6)
	assert(g.mist.open)
	tap(KEY_E)
	await talk()
	await skip(83)
	assert(u.final)
	var stack=u.stack
	assert(stack.pages[0].key=="leaves" and stack.pages[0].note==expected.slice(1))
	assert(stack.runner.road.record()==data.read.rail_story)
	tap(KEY_Z)
	await skip(64)
	tap(KEY_SPACE)
	var frame=stack.runner.current
	await skip(27)
	assert(not stack.runner.playing and stack.runner.current==frame)
	tap(KEY_DOWN)
	assert(stack.runner.current==frame+1)
	for j in range(23-stack.runner.current):tap(KEY_DOWN)
	await snap("album")
	if hardware:
		tap(KEY_P)
		await frames(6)
		assert(stack.last_path.begins_with("res://.test/") and FileAccess.file_exists(stack.last_path))
	tap(KEY_F)
	await skip(31)
	await snap("reply")
	assert(not stack.front and stack.pages[stack.focus].key=="leaves")
	print("TICKET_BOOK_PASS drag, edit, exit, pause, flip, keep, reload, window, album")
	await g.shutdown()

func test():
	root.size=Vector2i(1280,720)
	await travel()
