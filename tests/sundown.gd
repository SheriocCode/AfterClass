extends SceneTree
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_sundown_"
var g
var u
var day
var table
var lane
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
	day=g.supper
	table=day.game
	lane=g.north.land.supper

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
	assert(root.get_texture().get_image().save_png("res://.test/sundown_"+tag+".png")==OK)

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
	"husk_step":[-.772,-5.337],"husk_grate":[-4.454,-8.179],"husk_pipe":[-4.485,-7.358],
	"husk_seeds":[-4.456,-6.901],"husk_sheet":[-6.093,-7.765],"husk_dial":[-7.771,-7.143],
	"husk_heads":[-8.554,-4.692],"husk_ledge":[-.173,3.673],"husk_crate":[-1.291,12.674],"homebus":[-1.041,14.69]}

func begin(id):
	print("SUNDOWN ",id)
	var here=day.P+Vector3(POS[id][0],.0,POS[id][1])
	g.place(here,g.spots[id][0])
	await skip(5)
	assert(id in g.offered(),"Missing "+id)
	aim(id,g.player.position)
	tap(KEY_E)

func play(id):
	await begin(id)
	await talk()

func stroke(at):
	return g.eye.unproject_position(day.P+lane.CENTRE+Vector3(-at.y,.0,at.x))

func slide(at):
	var e=InputEventMouseMotion.new()
	e.position=stroke(at)
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(e)

func peek(id,tag):
	await begin(id)
	for i in 18:
		if g.focusing:break
		assert(u.caption!="")
		tap(KEY_E)
	await snap(tag)
	await talk()
	assert(not g.focusing and g.girl.visible and lane.root.visible)

func seeds():
	await play("husk_seeds")
	assert(u.game==table and table.code=="etch")
	await skip(8)
	await snap("etch")
	tap(KEY_E)
	assert(lane.bowl>0)
	tap(KEY_BACKSPACE)
	assert(lane.bowl==0 and lane.flyers.is_empty())
	key(KEY_RIGHT)
	key(KEY_E)
	await skip(38)
	tap(KEY_ESCAPE)
	assert(paused and not table.holding)
	var n=lane.bowl
	key(KEY_RIGHT,false)
	key(KEY_E,false)
	tap(KEY_ESCAPE)
	await skip(31)
	assert(n==lane.bowl and lane.flyers.is_empty())
	tap(KEY_X)
	await talk()
	assert(not g.read.has("husk_seeds") and lane.bowl==0 and not g.read.has("husk_trace"))
	await play("husk_seeds")
	for x in [-.072,.072]:
		var eye=Vector2(x,-.076)
		mouse(stroke(eye))
		slide(eye+Vector2(0,.035))
		mouse(stroke(eye),false)
		await skip(12)
	mouse(stroke(Vector2(-.122,.02)))
	for j in 19:
		var t=j/18.
		slide(Vector2(lerpf(-.122,.122,t),.02+.085*sin(t*PI)))
		await skip(2)
	mouse(stroke(Vector2(.122,.02)),false)
	assert(lane.bowl>13)
	await snap("face")
	tap(KEY_F)
	assert(table.code=="print")
	await snap("print")
	tap(KEY_X)
	assert(table.code=="etch")
	tap(KEY_F)
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2 if "--second" in OS.get_cmdline_user_args() else KEY_1)
	assert(lane.rubbing_card.visible)
	await snap("photo")
	await talk()
	assert(table.valid(g.read) and lane.bowl==g.read.husk_trace.count(1))
	assert(not table.valid({"husk_trace":PackedByteArray([0])}))
	assert(not table.valid({"husk_to":"none"}))
	assert(lane.paper.visible==(g.read.husk_to=="her"))
	var page=g.saves.read_page("homebus")
	assert(page.read.husk_trace==g.read.husk_trace)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[page]
	g.saves.resume(g)
	await skip(22)
	assert(g.phase=="homebus" and lane.hidden==page.read.husk_trace and "husk_seeds" not in g.offered())
	assert(g.girl.visible and lane.paper.visible==(g.read.husk_to=="her"))

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"homebus")
	u.side_trip=false
	await skip(27)
	assert(g.north.running and not lane.hidden.is_empty())
	await snap("return")
	await peek("husk_step","step")
	await peek("husk_grate","grate")
	await play("husk_pipe")
	await seeds()
	assert("husk_heads" not in g.offered() and "husk_dial" not in g.offered())
	await play("husk_sheet")
	g.read["sprouts"]=true
	g.read["video_call"]=true
	await play("husk_dial")
	await play("husk_heads")
	tap(KEY_N)
	await frames()
	assert(u.album and u.atlas.near.active)
	await snap("map")
	tap(KEY_ESCAPE)
	await play("husk_ledge")
	await peek("husk_crate","basket")
	await begin("homebus")
	assert(g.focusing and g.phase=="homebus")
	await snap("board")
	await talk()
	var v=g.supper.window
	assert(u.game==v and not v.sailing and v.pane.is_visible_in_tree() and v.shutter.is_visible_in_tree())
	await skip(23)
	await snap("shut")
	mouse(v.grip)
	var e=InputEventMouseMotion.new()
	e.position=Vector2(387,318)
	e.relative=Vector2(-158,2)
	g._input(e)
	await skip(12)
	tap(KEY_ESCAPE)
	assert(paused and not v.held and v.target>.17)
	var old=v.target
	tap(KEY_ESCAPE)
	await skip(18)
	assert(v.target==old)
	if g.read.husk_to=="home":tap(KEY_F)
	else:key(KEY_LEFT)
	await skip(99)
	key(KEY_LEFT,false)
	assert(g.read.husk_wave==("both" if g.read.husk_to=="home" else "me"))
	await snap("wave")
	await skip(93)
	await talk()
	assert(u.game==v and v.sailing)
	await skip(145)
	await snap("moving")
	await skip(83)
	await talk()
	assert(not v.in_seat)
	assert(g.phase=="studio" and not g.north.running)
	aim("studio",g.studio.P+Vector3(-1.96,.0,2.897))
	tap(KEY_E)
	await talk()
	assert(g.phase=="peachyard")
	aim("peachyard",g.peach.P+Vector3(-.466,.0,3.232))
	tap(KEY_E)
	await talk()
	assert(g.dorm.running and g.phase=="dorm" and not g.north.running and not lane.root.visible)
	for k in POS:assert(g.read.has(k))
	u.stack.collect(g)
	assert(u.stack.pages.any(func(p):return p.key=="rubbing" and p.texture.get_width()==384))
	assert(g.ui.history.any(func(row):return row[1].contains("我也把腰弯下去")))
	print("SUNDOWN_PASS ",POS.size()," places, rubbed ",g.read.husk_trace.count(1)," seeds, ",g.read.husk_to)
	await g.shutdown()
