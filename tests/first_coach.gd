extends SceneTree
const Game=preload("res://scripts/main.gd")
const Rule=preload("res://scripts/play/bag_tiles.gd")
const Mail=preload("res://scripts/play/local_stamps.gd")
const PREFIX="user://afterclass06_test_station_"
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
	day=g.station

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
	assert(root.get_texture().get_image().save_png("res://.test/station_"+tag+".png")==OK)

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


const POS={
	"sendoff":Vector3(3.03,.0,-1.61),"mailbox":Vector3(-2.748,.0,2.923),
	"pack_bag":Vector3(.659,.0,1.419),"weigh":Vector3(-5.146,.0,2.837),
	"teastall":Vector3(4.349,.0,3.526),"coach_seat":Vector3(1.33,.0,4.337),
	"coach_notice":Vector3(-6.536,.0,2.683)}

func play(id):
	assert(id in g.offered(),"Missing "+id)
	aim(id,day.P+POS[id])
	tap(KEY_E)
	await talk()

func finished(game):
	for i in 140:
		if u.game!=game:return
		await physics_frame
	assert(false,"Blocked on exit")

func receipt(early,later):
	var ubook=g.ui.journal
	var copy=g.read.duplicate(true)
	tap(KEY_B)
	assert(paused and ubook.opened)
	var current=ubook.entries[ubook.cursor][5]
	assert(current==("journey" if early else "addressed"))
	var story=ubook.Back.note(current,ubook.day_read)
	assert(story.size()==4)
	if later:assert(story[0]==("妈妈的字" if early else "两层纸"))
	else:assert(story[0]==("售票员的铅笔" if early else "邮筒旁边"))
	var stamp="ticket" if early else "mail"
	if not later:await snap(stamp)
	tap(KEY_R)
	await frames(21)
	assert(ubook.traveller.hold)
	if not later:await snap(stamp+"_lift")
	tap(KEY_F)
	assert(ubook.folded_back and not ubook.traveller.hold)
	if later:await snap(stamp+"_back")
	tap(KEY_B)
	assert(not paused and not ubook.opened and g.read==copy)

func travel(early):
	var id="sendoff" if early else "mailbox"
	aim(id,day.P+POS[id])
	tap(KEY_E)
	if early:
		assert(g.focusing and g.girl.visible and g.girl.position.z< -1.97)
		await snap("bye")
	await talk()
	assert(u.game==day)
	await skip(37)
	tap(KEY_E)
	await snap("road" if early else "in")
	await finished(day)
	await talk()
	assert(not day.running and not day.yard.root.visible and g.phase=="lastdesk")
	assert(not u.game and not g.focusing)
	var flag="coach_case" if early else "coach_letter"
	var replay=g.saves.read_page("lastdesk")
	assert(replay and replay.read[flag]==g.read[flag])
	await receipt(early,true)
	g.play_lines("lastdesk")
	await snap("later"+str(int(early)))
	if early:assert(day.AFTER_RIDE[day.bag.finished()-2] in g.timeline)
	else:assert(day.POSTAGE[g.read.coach_letter[1][0]] in g.timeline)
	await talk()

func check_book(early):
	var page=g.saves.read_page(g.phase)
	assert(page.read==g.read)
	var old=page.read.duplicate(true)
	g.free()
	await frames(2)
	spawn()
	g.saves.restore_data(g,page)
	assert(g.read==old and day.running and day.early==early)
	assert(day.bag.finished()>=2 if early else day.letter.rules.state()==g.read.coach_letter)
	assert(not ("pack_bag" if early else "weigh") in g.offered())
	await receipt(early,false)
	await travel(early)

func tea(early):
	await play("coach_notice")
	await play("coach_seat")
	await play("teastall")
	assert(u.options.size()==2)
	if not early:tap(KEY_DOWN)
	await snap("eggs"+str(int(early)))
	tap(KEY_E)
	await talk()
	assert(g.read.coach_egg==("pale" if early else "dark"))
	assert(not "teastall" in g.offered())

func move_pointer(p):
	var ev=InputEventMouseMotion.new()
	ev.position=p
	ev.relative=Vector2(1.,.0)
	g._input(ev)

func cases():
	g.saves.preview(g,"sendoff")
	u.side_trip=false
	assert(day.running and day.early)
	await skip(19)
	await snap("dawn")
	tap(KEY_N)
	await frames(5)
	assert(u.album)
	await snap("plan")
	tap(KEY_ESCAPE)
	assert(not u.album)
	await tea(true)
	await play("pack_bag")
	table=day.bag
	assert(u.game==table)
	await snap("case")
	tap(KEY_SPACE)
	assert(table.rules.state[0]==0)
	tap(KEY_Z)
	assert(table.rules.state[0]==-1)
	tap(KEY_2)
	tap(KEY_R)
	tap(KEY_RIGHT)
	tap(KEY_DOWN)
	tap(KEY_SPACE)
	assert(table.rules.state[1]==Rule.encode(Vector2i(1,1),1))
	tap(KEY_1)
	for i in 3:tap(KEY_LEFT)
	tap(KEY_SPACE)
	assert(table.rules.state[0]==-1)
	tap(KEY_ESCAPE)
	assert(paused)
	tap(KEY_F)
	assert(table.rules.state[0]==-1)
	tap(KEY_ESCAPE)
	tap(KEY_X)
	await talk()
	assert(not u.game and not g.focusing and not g.read.has("pack_bag"))
	await play("pack_bag")
	for sz in [Vector2i(1280,720),Vector2i(1024,768),Vector2i(1920,812)]:
		if not hardware and sz.x!=1280:continue
		root.size=sz
		await frames(6)
		var at=table.point(table.side(0))
		assert(table.which(at)==0)
		if hardware:
			for k in 6:assert(table.which(table.labels[k].get_center())==k)
			at=table.labels[0].get_center()
		mouse(at)
		var to=table.point(table.place(0,0))
		move_pointer(to)
		assert(table.moving and table.parts.Album.position.y>.15)
		if sz.x==1280:
			tap(KEY_ESCAPE)
			assert(paused and not table.dragging and table.parts.Album.position==table.side(0))
			tap(KEY_ESCAPE)
			mouse(at)
			move_pointer(to)
		await snap("holding"+str(sz.x))
		mouse(to,false)
		assert(table.rules.state[0]==0)
		for k in range(1,Rule.COUNT):
			assert(table.which(table.point(table.side(k)))==k)
		await snap("packed"+str(sz.x))
		tap(KEY_Z)
	root.size=Vector2i(1280,720)
	await frames(6)
	for i in 9:
		if table.finished()>=2:break
		tap(KEY_H)
	assert(table.finished()>=2)
	for i in range(2,6):
		tap(KEY_1+i)
		assert(table.finished()==i)
	tap(KEY_Z)
	tap(KEY_F)
	assert(table.finished()>=2)
	tap(KEY_3)
	await snap("out")
	tap(KEY_E)
	await skip(45)
	await snap("close")
	await finished(table)
	assert(day.ON_KNEES[0][1] in g.timeline)
	await talk()
	assert(g.read.coach_case and day.valid(g.read))
	var invalid=g.read.duplicate(true)
	invalid.coach_case[3]=-1
	assert(not day.valid(invalid))
	await check_book(true)

func post():
	g.saves.preview(g,"mailbox")
	u.side_trip=false
	assert(day.running and not day.early)
	await skip(19)
	await snap("dusk")
	tap(KEY_N)
	await frames(5)
	assert(u.album)
	await snap("post_plan")
	tap(KEY_ESCAPE)
	assert(not u.album)
	await tea(false)
	await play("weigh")
	table=day.letter
	assert(u.game==table)
	await skip(51)
	await snap("weight")
	tap(KEY_E)
	tap(KEY_3)
	tap(KEY_4)
	tap(KEY_4)
	tap(KEY_4)
	tap(KEY_4)
	tap(KEY_7)
	assert(table.rules.change_due()==8)
	tap(KEY_ESCAPE)
	assert(paused)
	tap(KEY_F)
	assert(table.rules.change_due()==8)
	tap(KEY_ESCAPE)
	tap(KEY_H)
	assert(table.rules.stamps.size()==3)
	tap(KEY_F)
	assert(table.rules.change_due()==0)
	tap(KEY_X)
	await talk()
	assert(not u.game and not g.focusing and not g.read.has("weigh"))
	await play("weigh")
	for sz in [Vector2i(1024,768),Vector2i(1920,812),Vector2i(1280,720)]:
		if not hardware and sz.x!=1280:continue
		root.size=sz
		await frames(6)
		if hardware:
			for k in 7:assert(table.which(table.labels[k].get_center())==k)
		for k in 3:
			var p=table.point(table.side(k))
			assert(table.which(p)==k)
			mouse(p)
			mouse(p,false)
		assert(table.rules.extra==7)
		for k in 4:
			var p=table.point(table.loose(k))
			assert(table.which(p)==3+k)
			if hardware:p=table.labels[k+3].get_center()
			mouse(p)
			mouse(p,false)
		await skip(36)
		assert(table.rules.stamps.size()==4)
		await snap("extras"+str(sz.x))
		for i in 4:
			var pt=g.eye.unproject_position(table.copies[0][i].global_position)
			assert(table.which(pt)==7)
			mouse(pt)
			mouse(pt,false)
		assert(table.rules.stamps.is_empty())
		for k in 3:tap(KEY_1+k)
		assert(not table.rules.extra)
	tap(KEY_1)
	tap(KEY_2)
	tap(KEY_5)
	tap(KEY_6)
	tap(KEY_7)
	assert(table.rules.state()==[3,[1,2,3]])
	await skip(47)
	await snap("full")
	tap(KEY_E)
	await skip(22)
	await snap("thump")
	tap(KEY_Z)
	assert(not table.dated.visible and table.post_timer<.0)
	tap(KEY_E)
	await skip(47)
	await snap("dated")
	await finished(table)
	await talk()
	assert(g.read.coach_letter==[3,[1,2,3]] and day.valid(g.read))
	var invalid=g.read.duplicate(true)
	invalid.coach_letter[0]=1
	assert(not day.valid(invalid))
	await check_book(false)

func test():
	root.size=Vector2i(1280,720)
	spawn()
	await cases()
	g.free()
	await frames(2)
	spawn()
	await post()
	print("FIRST_COACH_PASS 2 station visits, both tea eggs, 4 carry-ons, 3 enclosures, 4 stamps, rewind, pauses, 2 restores, departures")
	await g.shutdown()
