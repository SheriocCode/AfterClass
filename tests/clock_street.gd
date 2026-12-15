extends SceneTree
const Game=preload("res://scripts/main.gd")
const Lane=preload("res://scripts/chapters/clock_street.gd")
const Shop=Lane.Shop
const Beat=Shop.Beat
const PREFIX="user://afterclass06_test_strike_"
const STAND={
	"watchdesk":[.257,.146],
	"clock_door":[2.194,1.693],"clock_tag":[1.717,-.224],
	"clock_radio":[.13,1.134],"clock_cards":[1.329,.154],
	"clock_school":[2.103,-1.114],"clock_other":[-.804,1.096],"clock_rack":[-1.912,-.217]}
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
	day=g.clocks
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

func move(p,delta=Vector2.ZERO):
	var e=InputEventMouseMotion.new()
	e.position=p
	e.relative=delta
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(e)


func button(k):
	var row=table.controls()
	for i in row.size():
		if row[i][0]==k:
			var pos=table.seat(u,i,row.size()).get_center()
			mouse(pos)
			mouse(pos,false)
			return
	assert(false,"No "+str(k))

func frames(n=7):
	for k in n:await process_frame

func snap(tag):
	if not hardware:return
	for i in 7:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/strike_"+tag+".png")==OK)


func aim(id):
	if id in STAND:
		var foot=STAND[id]
		g.place(Shop.HERE+Vector3(foot[0],0.,foot[1]),g.spots[id][0])
	else:g.place(Lane.Market.HERE+Vector3(1.82,0.,-1.622),g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Cannot select "+id+" / "+g.active)

func go(id):
	aim(id)
	key(KEY_E)
	assert(u.game or u.caption!="","Silent "+id)

func dialogue():
	for i in 73:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		if u.who=="校内广播" and day.running and day.room.same:
			await snap("silence")
		key(KEY_E)
	assert(false,"Unending scene")

func wait_dial():
	for k in 240:
		if table.dial:return
		await physics_frame
	assert(false,"dial did not open")

func skip(n):
	for j in n:await physics_frame

func resume(guest):
	var data=g.saves.read_page("watchdesk")
	assert(data.id=="watchdesk")
	g.free()
	await frames(3)
	spawn()
	g.saves.restore_data(g,data,guest)
	assert(day.running and not g.market.running and g.phase=="watchdesk")
	assert(not g.read.has("watch_time") and g.read.has("clock_rack"))

func pin(value,down):
	var angle=value*TAU/60.
	var pt=g.eye.unproject_position(Shop.HERE+Shop.DIAL+Vector3(sin(angle),cos(angle),.0)*.166)
	if down:mouse(pt)
	else:
		move(pt)
		mouse(pt,false)

func slider(height,down):
	var pt=Shop.DIAL
	pt.y=Beat.HEIGHT-Beat.length_m(height)
	var p=g.eye.unproject_position(Shop.HERE+pt)
	if down:mouse(p)
	else:
		move(p)
		mouse(p,false)

func memory(id):
	var data=g.read.duplicate(true)
	g.free()
	await frames(2)
	spawn()
	g.read=data
	g.read.noon_voice="help"
	g.saves.preview(g,"reopen")
	assert(g.market.running and not day.running and g.market.shop.parts.Dinner.visible and g.market.shop.parts.Winder.visible)
	key(KEY_B)
	assert(u.journal.clock_stub.back(g.read)==u.journal.clock_stub.RESPONSES[id])
	key(KEY_B)
	assert("clock_then" in g.offered())
	go("clock_then")
	assert(g.focusing)
	key(KEY_E)
	assert(u.caption==Lane.JUNE[id][0].get_slice("|",1))
	await snap("red"+str(id))
	await dialogue()
	assert("clock_then" not in g.offered() and not g.focusing and g.phase=="reopen")
	assert(not day.later(g.read).is_empty())

func ready_again():
	go("watchdesk")
	await dialogue()
	assert(u.game==table and g.focusing and not g.girl.visible)

func verify_result(value):
	var i=Beat.TIMES.find(value)
	assert(i!=-1 and g.read.watch_time==value)
	assert(g.phase=="noontable" and g.market.running and not day.running)
	assert(not day.room.node.visible and g.market.shop.node.visible and g.girl.visible)
	assert(g.market.shop.seats==g.read.noon_seats and g.read.noon_count==5 and g.read.noon_stitch.size()==37)
	assert("take_watch" not in g.offered() and "clock_then" not in g.offered())
	assert(is_equal_approx(g.market.shop.parts.Dinner.rotation.z,-value*TAU/60.))
	assert(g.market.shop.parts.Dinner.visible and not g.focusing and g.read.has("clock_rack"))
	key(KEY_B)
	var j=u.journal
	assert(j.opened and j.entries[j.cursor][5]=="clock")
	key(KEY_R)
	await frames(5)
	assert(j.clock_stub.at>=.0)
	await snap("stub"+str(i))
	key(KEY_F)
	await frames(25)
	await snap("back"+str(i))
	key(KEY_B)
	assert(not j.opened and j.clock_stub.at<.0)
	go("noontable")
	await dialogue()
	assert(u.options.size()==2)
	key(KEY_DOWN)
	key(KEY_E)
	assert(u.caption==Lane.SALE[i][0].get_slice("|",1))
	await snap("time"+str(i))
	await dialogue()
	if u.options:
		key(KEY_1)
		await dialogue()
	assert(not g.market.running and not day.running and not g.focusing and g.phase in ["dorm","village"])
	await memory(i)

func test():
	for i in Beat.SLOTS:
		assert(Beat.compare_beats(i)==signi(Beat.MIDDLE-i))
		assert(Beat.passed(.0,i)==0 and Beat.enough(2.66,i) and not Beat.enough(1.8,i))
	for q in [null,"15",true,1,15.,60,[],{}]:assert(not Beat.valid({"watch_time":q}))
	for v in Beat.TIMES:assert(Beat.valid({"watch_time":v}))
	assert(Beat.valid({}))
	root.size=Vector2i(1280,720)
	spawn()
	var trace=PackedByteArray()
	trace.resize(37)
	trace.fill(100)
	assert(g.market.Work.valid_stitch(trace))
	g.read={"noon_seats":[5,0,3,4],"noon_count":5,"noon_stitch":trace,"lab_clock":true,"lab_keys":[],"lab_copy":"give"}
	g.saves.preview(g,"noontable")
	u.side_trip=false
	g.saves.save(g)
	await frames(17)
	assert("take_watch" in g.offered())
	aim("take_watch")
	await snap("first")
	go("take_watch")
	await dialogue()
	assert(day.running and not g.market.running and g.phase=="watchdesk")
	await frames(16)
	await snap("bench")
	assert(day.room.parts.Washing.visible and not day.room.parts.Drawing.visible)
	key(KEY_N)
	await frames(21)
	await snap("near")
	key(KEY_ESCAPE)
	aim("clock_tag")
	key(KEY_R)
	assert(u.pocket.talking and g.read.has("pouch_tag"))
	await dialogue()
	for id in ["clock_rack","clock_school","clock_tag","clock_radio","clock_cards","clock_other"]:
		go(id)
		await dialogue()
		assert(not day.room.same and day.room.parts.Owners.visible and not day.room.parts.AllDue.visible)
		assert(g.phase=="watchdesk" and id in g.read)
	assert(g.saves.read_page("watchdesk").read.has("clock_school"))
	await ready_again()
	await skip(191)
	assert(not table.measuring and not table.passed)
	await snap("fast")
	key(KEY_DOWN)
	button(KEY_UP)
	key(KEY_Z)
	assert(table.slot==1)
	slider(1,true)
	slider(6,false)
	assert(table.slot==6 and not table.dragging)
	await skip(185)
	assert(not table.measuring and not table.passed)
	await snap("slow")
	button(KEY_X)
	assert(not u.game and not g.read.has("watch_time") and day.running and g.phase=="watchdesk")
	go("clock_door")
	await dialogue()
	assert(not day.running and g.phase=="noontable" and g.market.shop.seats==[5,0,3,4])
	go("take_watch")
	await dialogue()
	assert(day.running)
	var digest=FileAccess.get_sha256(PREFIX+"watchdesk.dat")
	var digest2=FileAccess.get_sha256(PREFIX+"noontable.dat")
	await resume(true)
	await ready_again()
	slider(0,true)
	assert(table.dragging)
	key(KEY_ESCAPE)
	assert(paused and not table.dragging)
	var keep=table.duration
	await frames(7)
	assert(table.duration==keep)
	key(KEY_ESCAPE)
	assert(not paused and u.game==table)
	slider(0,true)
	slider(3,false)
	assert(table.slot==3)
	await skip(123)
	await snap("match")
	await wait_dial()
	pin(0,true)
	pin(-9,false)
	assert(table.alarm==-9)
	button(KEY_E)
	assert(table.alarm==-15 and u.game==table)
	key(KEY_SPACE)
	await snap("early")
	button(KEY_E)
	await dialogue()
	await verify_result(-15)
	assert(FileAccess.get_sha256(PREFIX+"watchdesk.dat")==digest)
	assert(FileAccess.get_sha256(PREFIX+"noontable.dat")==digest2)
	await resume(true)
	await ready_again()
	button(KEY_F)
	await wait_dial()
	button(KEY_RIGHT)
	button(KEY_LEFT)
	assert(table.alarm==0)
	await snap("noon")
	button(KEY_E)
	await dialogue()
	await verify_result(0)
	await resume(false)
	await ready_again()
	for k in 3:key(KEY_S)
	await wait_dial()
	if hardware:
		for size in [Vector2i(1024,768),Vector2i(1920,816)]:
			root.size=size
			await frames(8)
			pin(-15,true)
			pin(15,false)
			assert(table.alarm==15)
			await snap("alarm"+str(size.x))
			key(KEY_Z)
		root.size=Vector2i(1280,720)
		await frames(7)
	pin(-15,true)
	pin(15,false)
	key(KEY_SPACE)
	await snap("late")
	key(KEY_E)
	await dialogue()
	var home=g.saves.read_page("noontable")
	assert(home.read.watch_time==15 and not g.saves.read_page("watchdesk").read.has("watch_time"))
	await verify_result(15)
	print("CLOCK_PASS weights, mouse, retry, journal, shared meal, 3 replays, school signal")
	await g.shutdown()
