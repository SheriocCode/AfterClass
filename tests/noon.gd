extends SceneTree
# Exercise the objects through the actual target picker and keyboard/mouse
# handlers. Use a dedicated save slot even when run outside the release suite.
const Game=preload("res://scripts/main.gd")
const Work=preload("res://scripts/play/noon_work.gd")
const Shop=preload("res://scripts/world/market.gd")
const PREFIX="user://afterclass06_test_may_"
const STAND={
	"stitching":[-1.851,-1.12],"sit_four":[-.073,1.864],"counting":[2.027,-.372],
	"fifth_bowl":[1.843,-1.512],"shift_book":[2.225,1.832],"lunch_tin":[-2.367,1.167],
	"mending":[-2.231,-1.235],"latch":[-.872,-2.071],"little_apron":[2.369,1.318],
	"her_hands":[-.356,-2.059],"noontable":[1.816,-1.682],
	"reopen":[-1.779,-.92],"seam_today":[.714,1.799],"seats_today":[.014,1.81],
	"sign_today":[1.816,-1.682],"beads_today":[2.027,-.372],"window_today":[-.832,-2.048]}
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
	day=g.market
	table=day.table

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

func move(p,delta=Vector2.ZERO):
	var e=InputEventMouseMotion.new()
	e.position=p
	e.relative=delta
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(e)

func button(i):
	var count=table.hand.controls(table).size()
	var p=table.hand.foot(u,count,i).get_center()
	mouse(p)
	mouse(p,false)

func frames(n=7):
	for k in n:await process_frame

func snap(tag):
	if not hardware:return
	for i in 7:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/noon_"+tag+".png")==OK)

func dialogue():
	for k in 21:
		if u.caption=="" or u.options or u.final:return
		key(KEY_E)
	assert(false,"unending conversation")

func go(id,hand=false):
	var foot=STAND[id]
	g.place(Shop.HERE+Vector3(foot[0],0.,foot[1]),g.spots[id][0])
	g.update_target()
	assert(g.active==id,"expected "+id+" got "+g.active)
	key(KEY_R if hand else KEY_E)
	assert(u.game or u.pocket.talking or u.caption!="",id)

func enter(id):
	go(id)
	dialogue()
	assert(u.game==table)

func poses():
	for id in ["her_hands","mending","lunch_tin","little_apron","shift_book","fifth_bowl"]:
		go(id)
		if id in ["her_hands","shift_book","fifth_bowl"]:
			await frames(34)
			await snap(id)
		if id=="fifth_bowl":
			assert(day.shop.fifth.flip==1.)
			key(KEY_E)
			await frames(33)
			assert(day.shop.fifth.flip==.0)
			await snap("lip")
		dialogue()
		assert(g.read.has(id) and not g.focusing and g.phase=="noontable",id)
	go("latch",true)
	dialogue()
	assert(g.read.pouch_wedge)
	go("latch")
	dialogue()

func stools():
	enter("sit_four")
	assert(table.mode=="chairs" and table.draft==Work.START)
	await frames()
	await snap("seats")
	key(KEY_RIGHT)
	key(KEY_SPACE)
	key(KEY_RIGHT)
	key(KEY_SPACE)
	key(KEY_X)
	assert(day.shop.seats==Work.START and not g.read.has("noon_seats"))
	assert(not g.saves.read_page(g.phase).read.has("noon_seats"))
	enter("sit_four")
	key(KEY_F)
	await frames(49)
	assert(table.echo and day.shop.pale[1].visible)
	await snap("roll")
	key(KEY_Z)
	assert(table.saw and not table.echo and table.draft==Work.START)
	key(KEY_LEFT)
	key(KEY_SPACE)
	assert(table.picked==2)
	await frames(18)
	await snap("hold")
	key(KEY_Z)
	for pair in [[3,5],[1,0],[1,4]]:
		mouse(table.pins[pair[0]])
		move(table.pins[pair[1]])
		mouse(table.pins[pair[1]],false)
		await frames(9)
	assert(table.draft==[5,0,3,4] and not table.echo and table.picked<0)
	assert(Work.needs(table.draft)==[true,true,true])
	await snap("table")
	button(3)
	dialogue()
	assert(g.read.noon_seats==[5,0,3,4] and g.read.noon_rank)
	assert(not g.focusing and not u.game and not day.shop.pale[1].visible)
	enter("sit_four")
	key(KEY_F)
	key(KEY_X)
	assert(g.read.noon_seats==[5,0,3,4] and day.shop.seats==g.read.noon_seats)

func beads():
	enter("counting")
	await frames()
	assert(table.mode=="beads" and table.count==0)
	for i in table.pins:assert(u.get_rect().has_point(i))
	mouse(table.pins[0])
	assert(table.count==4)
	await frames(20)
	await snap("beads")
	key(KEY_E)
	dialogue()
	assert(g.read.noon_count==4 and u.history.any(func(l):return l[1].contains("香菜")))
	enter("counting")
	key(KEY_SPACE)
	key(KEY_UP)
	assert(table.count==9)
	button(1)
	assert(table.count==0)
	mouse(table.pins[4])
	assert(table.count==5)
	await frames(16)
	mouse(table.pins[3])
	assert(table.count==6)
	key(KEY_ENTER)
	dialogue()
	assert(g.read.noon_count==6 and u.history.any(func(l):return l[1].contains("手洗洗")))
	enter("counting")
	key(KEY_DOWN)
	await frames(20)
	await snap("abacus")
	button(2)
	dialogue()
	assert(g.read.noon_count==5)

func sewing():
	enter("stitching")
	var s=table.cloth
	assert(table.mode=="sew")
	mouse(u.size*.5)
	move(u.size*.57,Vector2(-82.,.0))
	await frames(100)
	mouse(u.size*.5,false)
	key(KEY_ESCAPE)
	var pause_at=s.trace.size()
	await frames(6)
	assert(paused and not s.foot and not s.assist and not s.mouse and s.trace.size()==pause_at and pause_at>2)
	key(KEY_ESCAPE)
	assert(not paused and u.game==table)
	await snap("machine")
	key(KEY_Z)
	await frames(70)
	assert(s.trace.size()==0 and not s.unpick)
	key(KEY_X)
	assert(not g.read.has("noon_stitch") and not day.shop.drawer.visible)
	enter("stitching")
	key(KEY_SPACE)
	key(KEY_A)
	await frames(28)
	key(KEY_A,false)
	await frames(541)
	key(KEY_SPACE,false)
	assert(s.finished() and s.result()=="spoons")
	await snap("left")
	key(KEY_E)
	dialogue()
	var first=g.read.noon_stitch.duplicate()
	assert(Work.pocket(g.read)=="spoons" and day.shop.drawer.visible)
	enter("stitching")
	button(0)
	await frames(351)
	await snap("together")
	await frames(223)
	assert(s.finished() and s.result()=="page")
	key(KEY_Z)
	await frames(90)
	key(KEY_SPACE)
	await frames(578)
	key(KEY_SPACE,false)
	assert(s.finished() and s.result()=="fold")
	button(2)
	assert(g.read.noon_stitch==first)
	enter("stitching")
	key(KEY_F)
	await frames(600)
	assert(s.finished() and s.result()=="page")
	await snap("right")
	button(1)
	dialogue()
	assert(g.read.noon_stitch!=first and g.saves.read_page(g.phase).read.noon_stitch==g.read.noon_stitch)
	assert(Work.pocket(g.read)=="page" and day.shop.drawer.visible)
	g.place(Shop.HERE+Vector3(.45,.0,2.166),Shop.HERE+day.shop.drawer.position)
	await frames()
	await snap("new_seam")

func again():
	var data=g.saves.read_page("noontable")
	assert(data.read.noon_seats==[5,0,3,4] and data.read.pouch_wedge and data.read.noon_count==5)
	var key_before=FileAccess.get_sha256(PREFIX+"noontable.dat")
	g.free()
	await frames(2)
	spawn()
	g.saves.restore_data(g,data,true)
	enter("sit_four")
	key(KEY_F)
	key(KEY_E)
	dialogue()
	assert(day.shop.seats==Work.LEDGER and data.read.noon_seats==[5,0,3,4])
	assert(FileAccess.get_sha256(PREFIX+"noontable.dat")==key_before)
	g.saves.restore_data(g,data)
	await frames()
	assert(not u.side_trip and day.shop.seats==[5,0,3,4] and day.shop.drawer.visible and g.read.noon_count==5)
	if hardware:
		for size in [Vector2i(1024,768),Vector2i(1920,816)]:
			root.size=size
			await frames()
			enter("sit_four")
			await frames(5)
			await snap("seats"+str(size.x))
			button(4)
			assert(not u.game)
			enter("counting")
			await snap("beads"+str(size.x))
			button(3)
			assert(not u.game and g.read.noon_count==5)
		root.size=Vector2i(1280,720)
		await frames()
	key(KEY_B)
	assert(u.journal.opened)
	var idx=-1
	for i in u.journal.entries.size():
		if u.journal.entries[i][5]=="lunch":idx=i
	assert(idx>=0)
	u.journal.select(idx)
	await frames(31)
	await snap("book")
	key(KEY_F)
	await frames(25)
	await snap("back")
	key(KEY_B)
	assert(not u.journal.opened)
	go("noontable")
	dialogue()
	assert(u.options and u.options.size()==2)
	await frames(48)
	await snap("chalk")
	key(KEY_2)
	assert(Work.result(g.read)=="post")
	await frames(46)
	await snap("chalk_post")
	var kept=g.read.duplicate(true)
	g.free()
	await frames()
	spawn()
	g.read=kept
	g.saves.preview(g,"reopen")
	u.side_trip=false
	g.saves.save(g)
	await frames(44)
	await snap("coming_back")
	assert(day.adult and day.shop.drawer.visible and day.shop.seats==[5,0,3,4])
	go("sign_today",true)
	dialogue()
	assert(g.read.pouch_market_note)
	for id in ["window_today","beads_today","seats_today","seam_today","sign_today"]:
		go(id)
		if id in ["sign_today","seam_today"]:await snap(id)
		dialogue()
		assert(g.phase=="reopen")
	go("reopen")
	await frames(31)
	await snap("log")
	dialogue()
	assert(u.options and u.history.any(func(l):return l[1].contains("画的是一只没跟上车的手")))
	key(KEY_1)
	await frames(44)
	await snap("again")
	dialogue()
	await frames(5)
	assert(g.ui.final and g.read.noon_after=="stay" and u.history.any(func(l):return l[1].contains("还是长一公分")))
	var marks=u.stack
	assert(marks.pages.any(func(p):return p.key=="ledger"))
	for j in marks.pages.size():
		if marks.pages[marks.focus].key=="ledger":break
		key(KEY_RIGHT)
		await frames(34)
	assert(marks.pages[marks.focus].key=="ledger")
	key(KEY_Z)
	await frames(65)
	await snap("print")
	key(KEY_F)
	await frames(34)
	await snap("address")
	assert(marks.state.noon.noon_stitch==g.read.noon_stitch)
	g.free()
	await frames()
	spawn()
	g.saves.preview(g,"reopen")
	assert(Work.result(g.read)=="guest" and not day.shop.drawer.visible and "seam_today" not in g.offered())
	go("reopen")
	dialogue()
	assert(u.options and u.history.any(func(l):return l[1].contains("这是食品站的旧账房")))
	key(KEY_2)
	dialogue()
	await frames(5)
	assert(g.read.noon_after=="pass" and not g.read.has("noon_voice") and u.final)

func test():
	spawn()
	g.saves.preview(g,"noontable")
	u.side_trip=false
	g.saves.save(g)
	await frames(21)
	await snap("front")
	key(KEY_N)
	await frames(18)
	await snap("near")
	key(KEY_ESCAPE)
	await poses()
	await stools()
	await beads()
	await sewing()
	await again()
	print("NOON_PASS touch, chair echo, bead click, pedal, adult, guest")
	await g.shutdown()
