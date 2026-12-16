extends SceneTree
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_receivers_"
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
	assert(root.get_texture().get_image().save_png("res://.test/receiver_"+tag+".png")==OK)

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

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"apricot")
	await skip(18)
	u.hint_time=.0
	u.date_time=.0
	for answer in [0,1,3,2,-1]:
		g.read.erase("patch_tins")
		g.read.erase("patch_knot")
		g.read.erase("patch_note")
		await begin("patch_tins")
		if answer==0:await snap("tins")
		await talk()
		var line=day.phone
		assert(line.group.visible and not lane.parts.TelephoneLine.visible)
		if answer<0:
			tap(KEY_F)
		else:
			if answer==0:await snap("low")
			key(KEY_D)
			await skip(134)
			key(KEY_D,false)
			assert(line.phase=="say")
			if answer==0:
				await snap("high")
				assert(g.girl.rig.receiver==lane.parts.PeachTin0)
				var eyes=[g.player.transform,g.eye.transform,g.eye.fov]
				g.hold_view(day.P+Vector3(-9.033,-.081,.937),day.P+line.START,37.)
				await snap("wrists")
				g.player.transform=eyes[0]
				g.eye.transform=eyes[1]
				g.eye.fov=eyes[2]
			for k in answer:
				tap(KEY_E)
				await skip(9)
			if answer!=2:tap(KEY_ENTER)
			await skip(280)
		await talk()
		assert(g.girl.rig.receiver==null)
		assert(not u.game and g.read.patch_taps==maxi(answer,0))
		assert(lane.parts.TelephoneLine.visible and not line.group.visible)
		assert(not g.focusing and g.girl.visible and u.options)
		tap(KEY_1)
		await talk()
		assert(g.read.patch_note=="post")
	print("PEACH_PASS from silence through three and shortcut")
	await g.shutdown()
