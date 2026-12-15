extends SceneTree
const Game=preload("res://scripts/main.gd")
const Lab=preload("res://scripts/world/terminal_room.gd")
const Way=preload("res://scripts/play/two_doors.gd")
const PREFIX="user://afterclass06_test_pc17_"
const STAND={
	"terminal":[2.051,2.239],"send_17":[.518,-3.641],"lab_retry":[2.108,2.26],
	"lab_shoes":[1.377,4.394],"lab_log":[-1.371,-3.582],"lab_print":[1.591,-3.629],
	"lab_clock":[3.71,-3.879],"lab_leaf":[-4.581,-.965],"lab_names":[-1.191,4.077]}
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
	day=g.lab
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
	assert(root.get_texture().get_image().save_png("res://.test/pc17_"+tag+".png")==OK)


func dialogue():
	for i in 41:
		if u.game or u.caption=="" or not u.options.is_empty():return
		key(KEY_E)
	assert(false,"unending scene")

func go(id):
	var foot=STAND[id]
	g.place(Lab.HERE+Vector3(foot[0],0.,foot[1]),g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Cannot select "+id+" / "+g.active)
	key(KEY_E)
	assert(u.game or u.caption!="","Silent "+id)

func resume(guest):
	var data=g.saves.read_page("send_17")
	g.free()
	await frames(2)
	spawn()
	g.saves.restore_data(g,data,guest)
	assert(g.phase=="send_17" and day.room.form and day.room.node.visible and not g.room.visible)
	assert(Way.result(g.read)=="bell" and g.read.lab_space==-4)
	await frames(3)

func help_once():
	key(KEY_F)
	assert(table.picture.hint>=0)
	key(KEY_F)
	await frames(6)
	key(KEY_ESCAPE)
	var mid=table.p
	await frames(28)
	assert(paused and table.p==mid and not table.hand)
	key(KEY_ESCAPE)
	assert(u.game==table and not paused and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)
	key(KEY_F)
	if not table.hand:key(KEY_F)
	for i in 490:
		if not table.hand:break
		await physics_frame
	assert(Way.lit(table.page,table.p)==3)

func walk_mouse():
	var q=Way.go(table.page,table.p,0)
	var target=table.picture.cell(0,q.x)
	var pos=table.draw_at_screen(g,target)
	assert(table.pixel_at(g,pos).distance_to(target)<.5)
	move(pos)
	assert(table.picture.hop==0)
	mouse(pos)
	mouse(pos,false)
	assert(table.p==q)

func finish(id):
	var dest=id=="pair" or id=="windows"
	go("send_17")
	dialogue()
	assert(u.options.size()==2 and g.phase=="send_17")
	await snap("under")
	key(KEY_2 if dest else KEY_1)
	for i in 29:
		if g.locked:break
		if u.caption.contains("演示一下") or u.caption.contains("窗户，往") or u.caption.contains("叫《两个人"):
			await frames(42)
			await snap("show_"+id)
		key(KEY_E)
	assert(g.locked)
	for i in 85:
		if not g.locked:break
		await physics_frame
	assert(not g.locked)
	dialogue()
	assert(g.phase=="proof" and not day.running and not day.room.node.visible)
	assert(Way.screen(g.read)==id and g.room.visible)
	g.pending="proof"
	g.play_lines("girl")
	assert(g.timeline.any(func(v):return v is String and v.contains({"private":"盆蒜","windows":"袜子","pair":"目送我"}[id])))

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"terminal")
	u.side_trip=false
	g.saves.save(g)
	await frames(23)
	await snap("front")
	key(KEY_N)
	await frames(14)
	await snap("near")
	key(KEY_ESCAPE)
	var pt=STAND.lab_print
	g.place(Lab.HERE+Vector3(pt[0],0.,pt[1]),g.spots.lab_print[0])
	g.update_target()
	key(KEY_R)
	assert(u.pocket.talking and g.read.pouch_cover)
	dialogue()
	for id in ["lab_shoes","lab_leaf","lab_print","lab_log","lab_clock"]:
		go(id)
		dialogue()
		assert(g.read.has(id) and g.phase=="terminal")
	go("terminal")
	await snap("pair")
	dialogue()
	assert(u.game==table)
	await frames(13)
	await snap("road")
	walk_mouse()
	key(KEY_Z)
	assert(table.p==Way.start(0))
	key(KEY_RIGHT)
	button(KEY_R)
	assert(table.p==Way.start(0))
	await help_once()
	await frames(13)
	await snap("both")
	button(KEY_E)
	assert(table.page==1)
	key(KEY_Z)
	assert(table.page==0 and table.picture.lights==3)
	key(KEY_E)
	for d in Way.solve(1,table.p,true):key(table.KEYS[d][0])
	assert(table.picture.lights==3 and Way.lit(1,table.picture.from)==0)
	await frames(15)
	await snap("bell")
	key(KEY_E)
	assert(not u.game and Way.result(g.read)=="bell")
	for i in 37:
		if u.game==day.sample:
			for j in 6:key(KEY_DOWN)
			assert(day.sample.amount==4)
			await snap("four")
			key(KEY_ESCAPE)
			key(KEY_E)
			key(KEY_ESCAPE)
			assert(day.sample.amount==4 and u.game==day.sample)
			key(KEY_Z)
			key(KEY_E)
			assert(g.read.lab_space==3)
		if u.caption=="":break
		if u.who=="屏幕" and u.caption=="家庭住址。":
			await frames(57)
			await snap("form")
		if u.caption.contains("两边都写"):
			await frames(48)
			await snap("rows")
		key(KEY_E)
	assert(g.phase=="send_17" and g.saves.read_page(g.phase).read.lab_keys==g.read.lab_keys)
	go("lab_names")
	dialogue()
	assert(u.game==day.sample and day.sample.amount==3)
	key(KEY_SPACE)
	for i in 5:mouse(day.sample.foot(u,1).get_center())
	await snap("wide")
	key(KEY_E)
	assert(g.read.lab_space==-4)
	dialogue()
	assert(not g.focusing and g.read.lab_names)
	key(KEY_B)
	var notebook=u.journal
	assert(notebook.opened and notebook.entries[notebook.cursor][5]=="keyboard")
	key(KEY_R)
	for i in 97:
		if notebook.trace.n==3:break
		await process_frame
	assert(notebook.trace.time>=.0 and notebook.trace.n==3 and notebook.trace.page==0)
	await snap("log")
	key(KEY_F)
	await frames(19)
	await snap("overleaf")
	key(KEY_B)
	var digest=FileAccess.get_sha256(PREFIX+"send_17.dat")
	await resume(true)
	if hardware:
		for size in [Vector2i(1024,768),Vector2i(1920,816)]:
			root.size=size
			await frames()
			go("lab_retry")
			dialogue()
			walk_mouse()
			await frames(17)
			await snap("road"+str(size.x))
			button(KEY_X)
			dialogue()
			assert(not u.game and Way.result(g.read)=="lend")
		root.size=Vector2i(1280,720)
	go("lab_retry")
	dialogue()
	for k in [KEY_W,KEY_W,KEY_W,KEY_W,KEY_W,KEY_D,KEY_D]:key(k)
	assert(table.picture.lights==1)
	button(KEY_E)
	dialogue()
	assert(Way.result(g.read)=="bowl")
	await finish("windows")
	assert(FileAccess.get_sha256(PREFIX+"send_17.dat")==digest)
	await resume(true)
	await finish("private")
	await resume(false)
	await finish("pair")
	print("COMPUTER_PASS keyboard, mouse, alternate gates, handoff, replay, guest, three projections")
	await g.shutdown()
