extends SceneTree
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_garden_"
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
	day=g.garden
	table=day.game
	lane=g.north.land.beds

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
	assert(root.get_texture().get_image().save_png("res://.test/garden_"+tag+".png")==OK)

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
	"patch_glory":[-7.408,-2.28],"patch_crate":[-3.662,-3.21],"patch_sack":[-5.39,-1.957],
	"patch_vine":[-10.04,.183],"patch_tomatoes":[-7.314,.161],"patch_cabbage":[-4.625,.177],
	"patch_basket":[-8.72,.134],"patch_tins":[-10.586,.212],"patch_current":[-6.006,.343],"patch_knot":[.398,4.837]}

func begin(id):
	print("GARDEN ",id)
	var here=day.P+Vector3(POS[id][0],.0,POS[id][1])
	g.place(here,g.spots[id][0])
	await skip(5)
	assert(id in g.offered(),"Missing "+id)
	aim(id,g.player.position)
	tap(KEY_E)

func play(id):
	await begin(id)
	await talk()

func drag(shift):
	var p=table.pnts[table.chosen]
	mouse(p)
	var e=InputEventMouseMotion.new()
	e.position=p+shift
	e.relative=shift
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(e)
	mouse(e.position,false)

func sample(crop,way):
	var tag=table.STOPS[crop]
	await play(tag)
	assert(u.game==table and table.mode=="feel" and table.chosen==1)
	await skip(9)
	await snap(tag)
	if crop==0:
		motion_miss()
		key(KEY_E)
		await skip(32)
		var tilt=table.twist
		assert(tilt>.0 and tilt<1.)
		tap(KEY_ESCAPE)
		assert(paused and not table.held)
		key(KEY_E,false)
		tap(KEY_ESCAPE)
		await skip(9)
		assert(is_equal_approx(tilt,table.twist))
		tap(KEY_X)
		await talk()
		assert(not g.read.has(tag) and not u.game and g.girl.visible and not g.focusing)
		await play(tag)
	if way==0:
		tap(KEY_LEFT)
		drag(Vector2(-u.size.y*.28,0.))
	elif way==1:
		tap(KEY_E)
		await skip(23)
		await snap("blush")
		key(KEY_SPACE)
		await skip(81)
		key(KEY_SPACE,false)
	else:
		for i in 3:
			var p=table.pnts[i]
			mouse(p)
			mouse(p,false)
			assert(table.chosen==i and table.note==table.NOTES[crop][i])
			if i==1:await snap("knock")
			await skip(5)
		tap(KEY_F)
	assert(table.mode=="take" and table.chosen==way)
	await skip(65)
	assert(table.mode=="here")
	await snap("took"+str(crop))
	tap(KEY_E)
	await talk()
	assert(g.read[lane.KEYS[crop]]==way and not u.game)
	assert(lane.fruit[crop][way].transform.is_equal_approx(lane.dest(crop)))

func motion_miss():
	mouse(Vector2.ZERO)
	mouse(Vector2.ZERO,false)
	assert(not table.held and table.note=="")

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"apricot")
	u.side_trip=false
	await skip(25)
	assert(g.phase=="apricot" and g.north.land.unlocked and not lane.knot.visible)
	u.hint_time=.0
	u.date_time=.0
	await begin("patch_crate")
	await snap("egg")
	await talk()
	await begin("patch_glory")
	await snap("bell")
	await talk()
	await play("patch_sack")
	await play("patch_current")
	g.place(day.P+Vector3(-6.252,.0,.162),g.spots.patch_cabbage[0])
	tap(KEY_N)
	await frames()
	assert(u.album and u.atlas.near.active)
	await snap("beds")
	tap(KEY_ESCAPE)
	await sample(1,1)
	await sample(0,0)
	await sample(2,2)
	assert(g.read.patch_sound)
	await play("patch_basket")
	assert("patch_knot" not in g.offered())
	await begin("patch_tins")
	await snap("tins")
	await talk()
	var wire=day.phone
	assert(u.game==wire and wire.phase=="draw")
	tap(KEY_SPACE)
	assert(wire.miss and wire.count==0)
	await snap("loose")
	mouse(Vector2(685.,359.))
	var move=InputEventMouseMotion.new()
	move.relative=Vector2(229.,.0)
	move.position=Vector2(914.,359.)
	g._input(move)
	mouse(move.position,false)
	await skip(29)
	tap(KEY_ESCAPE)
	assert(paused and wire.phase=="listen" and wire.tick==1)
	tap(KEY_ESCAPE)
	await skip(68)
	assert(wire.phase=="say" and wire.tick==2)
	await snap("hear")
	for i in 2:
		mouse(Vector2(945.,408.))
		mouse(Vector2(945.,408.),false)
		await skip(5)
	assert(wire.count==2)
	tap(KEY_ENTER)
	await snap("echo")
	await skip(176)
	await talk()
	assert(not u.game and g.read.patch_taps==2 and not wire.group.visible and lane.parts.TelephoneLine.visible)
	assert(u.options.size()==2)
	tap(KEY_2)
	await talk()
	assert(g.read.patch_note=="keep" and lane.parts.Handkerchief.visible and not lane.knot.visible)
	await begin("patch_knot")
	await snap("thread")
	await talk()
	assert(lane.knot.visible)
	for id in POS:assert(id in g.read)
	var saved=g.saves.read_page("apricot")
	assert(saved.read.patch_knot and saved.read.patch_leaf==2)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[saved]
	g.saves.resume(g)
	await skip(27)
	assert(lane.knot.visible and lane.parts.Handkerchief.visible and not lane.parts.BrownPacket.visible)
	for k in 3:assert(lane.fruit[k][g.read[lane.KEYS[k]]].transform.is_equal_approx(lane.dest(k)))
	for bad in [{"patch_curl":true},{"patch_red":3},{"patch_leaf":-1},{"patch_taps":4},{"patch_knot":true},{"patch_sound":1},{"patch_note":"hold"}]:assert(not table.valid(bad))
	print("GARDEN_PASS ",POS.size()," places, mouse/keyboard, pause, leave, basket, promise, restore")
	await g.shutdown()
