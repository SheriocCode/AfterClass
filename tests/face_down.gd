extends SceneTree
var g
var r
var photos=false
var failed=false
func _initialize():call_deferred("run")
func check(ok,why):
	if ok or failed:return
	failed=true
	push_error("TURN_FAIL "+str(why))
	quit(2)
func tap(code):
	for held in [true,false]:button(code,held)
func button(code,down):
	var ev
	if code<0:
		ev=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT if code==-1 else MOUSE_BUTTON_RIGHT
	else:
		ev=InputEventKey.new()
		ev.keycode=code
	ev.pressed=down
	g._input(ev)
func wait_frames(n):
	for j in n:await physics_frame
func snap(name):
	if not photos:return
	await RenderingServer.frame_post_draw
	var screen=root.get_texture().get_image()
	check(screen.save_png("res://.test/"+name+".png")==OK,"capture")
	print("FRAME ",name)

func talk():
	for j in 27:
		if g.ui.caption=="":break
		tap(KEY_E)
	await wait_frames(4)
	check(g.ui.caption=="","speech unfinished")

func point(k):
	var at=g.room.seat_position(int(k/8),k%8)
	var left=1.21 if k%8>3 else -1.21
	g.place(Vector3(left,0,at.z-.712),at+Vector3.UP*1.138)
	await wait_frames(4)
	check(g.active==r.TAG and r.focus==k,str("missed seat ",k," ",r.focus," ",g.active))

func pass_one(k,id,peek,hold):
	await point(k)
	await snap("pass_"+id)
	if hold:button(KEY_E,true)
	else:tap(KEY_F)
	await wait_frames(52)
	check(r.mode=="press" and r.press>.38,"pressure")
	await snap("pass_half_"+id)
	await wait_frames(91)
	if hold:button(KEY_E,false)
	check(r.mode=="letter" and g.ui.game==r,"no letter")
	await snap("pass_cover_"+id)
	if peek:
		tap(-2 if hold else KEY_F)
		await wait_frames(12)
		await snap("pass_opening_"+id)
		await wait_frames(41)
		check(r.looked,"never looked")
		await snap("pass_inside_"+id)
		tap(KEY_F)
		await wait_frames(37)
	else:
		tap(KEY_ESCAPE)
		await wait_frames(5)
		check(paused and r.mode=="letter" and not r.looked,"pause at fold")
		tap(KEY_ESCAPE)
	tap(-1 if hold else KEY_E)
	await wait_frames(49)
	check(g.ui.game==null and g.ui.caption!="","finish letter")
	await snap("pass_speak_"+id)
	await talk()
	check(g.phase=="findname","continued involuntarily")
	tap(KEY_B)
	await wait_frames(21)
	check(g.ui.journal.entries.any(func(row):return row[5]=="carbon"),"journal")
	var j=g.ui.journal
	for n in j.entries.size():
		if j.entries[n][5]=="carbon":j.select(n)
	await wait_frames(36)
	await snap("pass_memo_"+id)
	tap(KEY_B)
	await wait_frames(7)

func run():
	photos=DisplayServer.get_name()!="headless" and "--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.prefix="user://afterclass06_test_grades_"
	g.saves.preview(g,"rank")
	g.ui.side_trip=false
	g.saves.save(g)
	r=g.results
	g.place(Vector3(-1.22,0,-3.28),g.spots.rank[0])
	await wait_frames(4)
	check(g.active=="rank","rank entry")
	tap(KEY_E)
	await talk()
	check(g.phase=="findname" and r.running,"ranks missing")
	await point(5)
	button(-1,true)
	await wait_frames(34)
	button(-1,false)
	await wait_frames(24)
	check(g.ui.game==null and not g.read.has("covered"),"release")
	button(KEY_E,true)
	await wait_frames(27)
	tap(KEY_ESCAPE)
	button(KEY_E,false)
	await wait_frames(16)
	check(paused and g.ui.game==r,"pause while pressing")
	tap(KEY_ESCAPE)
	await wait_frames(26)
	check(not paused and g.ui.game==null and not g.read.has("covered"),"resume")
	await pass_one(5,"wang",true,true)
	check(g.read.covered==4 and g.read.opened==4,"wang")
	tap(KEY_X)
	await wait_frames(9)
	check(g.west.active and g.ui.game==null,"side trip")
	tap(KEY_X)
	await wait_frames(8)
	check(not g.west.active and r.running and r.passing==4,"back from side trip")
	await pass_one(10,"li",false,false)
	check(g.read.covered==6 and g.read.opened==4 and g.saves.read_page("rank").read.covered==6,"li")
	await pass_one(1,"tian",true,false)
	check(g.read.covered==7 and g.read.opened==5,"tian")
	for k in 48:
		check(r.covered(k)==(k!=16),str("wrong card ",k))
		if photos:check((r.display.get_instance_custom_data(k).g>.92)==(k!=16),str("wrong card ",k))
	g.place(Vector3(-1.21,0,-3.137),Vector3(.1,1.14,1.47))
	await wait_frames(8)
	await snap("pass_alone")
	var saved=g.saves.read_page("rank")
	check(saved.read.opened==5 and saved.read.covered==7,"lost notes")
	g.place(Vector3(-1.21,0,-.42),g.spots.findname[0])
	await wait_frames(5)
	check(g.active=="findname","ordinary route blocked")
	tap(KEY_E)
	check(not r.running and not g.term.desks.visible,"ranks stuck")
	check(g.timeline.any(func(line):return str(line).contains("你手心折的")),"lost echo")
	g.timeline=["!afterword"]
	r.recall(g,"monday")
	check(g.timeline.any(func(line):return str(line).contains("面和得比我软")),"missing unopened echo")
	g.timeline=[]
	r.recall(g,"parcel")
	check(g.timeline.any(func(line):return str(line).contains("第四遍")),"parcel")
	g.timeline=[]
	r.recall(g,"camera")
	check(g.timeline.any(func(line):return str(line).contains("招牌拍全")),"camera")
	if not failed:print("TURN_PASS ",saved.read.covered," ",saved.read.opened)
	await g.shutdown()
