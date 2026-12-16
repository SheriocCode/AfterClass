extends SceneTree
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_longstreet_"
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
	day=g.town
	table=day.game
	lane=day.lane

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
	assert(root.get_texture().get_image().save_png("res://.test/longstreet_"+tag+".png")==OK)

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
	"town_bench":[-7.29,1.741],"town_vat":[-8.17,-2.725],"town_steam":[-10.789,-4.373],"town_bowl":[-9.383,-1.688],
	"town_mould":[-2.598,-1.381],"town_oven":[-4.59,-4.03],"town_tray":[-.914,-3.02],
	"town_crate":[5.039,-1.281],"town_board":[8.441,-1.034],"town_cactus":[9.289,-1.151],
	"town_flags":[4.151,-6.497],"town_wait":[5.666,-5.346],"town_doctor":[6.575,-5.253],"town_drawers":[8.12,-6.121],
	"longstreet":[11.106,4.633]}

func play(id):
	print("TOWN LOOK ",id)
	assert(id in g.offered(),"Missing "+id)
	aim(id,day.P+Vector3(POS[id][0],.0,POS[id][1]))
	tap(KEY_E)
	await talk()

func stop_clock():
	var before=table.clock
	tap(KEY_ESCAPE)
	assert(paused)
	tap(KEY_X)
	tap(KEY_SPACE)
	await frames()
	assert(table.clock==before)
	tap(KEY_ESCAPE)
	assert(u.game==table and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE)

func bowl():
	await play("town_bowl")
	assert(u.game==table and table.mode=="drip")
	await skip(26)
	await stop_clock()
	key(KEY_A)
	await skip(79)
	key(KEY_A,false)
	assert(table.missed>0 and table.count==0)
	tap(KEY_X)
	await talk()
	assert(not u.game and not g.read.has("town_music") and g.girl.visible and not g.focusing)
	await play("town_bowl")
	for j in 482:
		await physics_frame
		if table.stage=="fall":
			var pt=g.eye.unproject_position(lane.bead.global_position)
			mouse(pt)
			if hardware and table.count==1 and table.clock<.03:await snap("china")
		if table.stage=="both":break
	assert(table.count==3 and table.missed==0 and not table.helped)
	await skip(23)
	tap(KEY_E)
	await talk()
	assert(g.read.town_music=="clear" and not lane.stop_swing)
	await play("town_bowl")
	tap(KEY_F)
	await skip(392)
	assert(table.count==3)
	tap(KEY_E)
	await talk()
	assert(g.read.town_music=="two" and lane.parts.MilkInside.visible)

func print_pair():
	await play("town_mould")
	assert(table.mode=="press" and u.game==table)
	await stop_clock()
	mouse(g.eye.unproject_position(lane.ready_marks[2].global_position))
	assert(table.first==2)
	tap(KEY_F)
	await snap("wood")
	for j in 2:
		tap(KEY_E)
		await skip(52)
		assert(table.stage=="knock")
		if j==0:await snap("knock")
		tap(KEY_SPACE)
		await skip(11)
		tap(KEY_SPACE)
		await skip(48)
	assert(table.stage=="both")
	tap(KEY_Z)
	tap(KEY_X)
	await talk()
	assert(not g.read.has("town_cake") and not lane.parts.NewCake.visible)
	await play("town_mould")
	tap(KEY_D)
	tap(KEY_F)
	tap(KEY_F)
	for j in 2:
		tap(KEY_E)
		await skip(55)
		assert(table.stage=="knock")
		tap(KEY_SPACE)
		tap(KEY_SPACE)
		await skip(68)
	assert(table.stage=="both" and lane.seals[1].visible and table.partner[3].visible)
	await snap("pair")
	tap(KEY_E)
	await talk()
	assert(not u.game and g.read.town_cake==1 and g.read.town_turn==2)
	assert(not g.focusing and lane.seals[1].visible and table.partner[3].visible)

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.read["north_shift"]=true
	g.saves.preview(g,"longstreet")
	u.side_trip=false
	await skip(23)
	assert(lane.entered and g.phase=="longstreet" and u.date_card.contains("29 日"))
	await snap("arrive")
	tap(KEY_N)
	await frames(4)
	assert(u.album and u.atlas.near.active)
	assert(u.atlas.near.day=="2001.07.29" and u.atlas.near.slots.size()>=POS.size())
	await snap("plan")
	tap(KEY_ESCAPE)
	assert(not paused)
	g.place(day.P+Vector3(3.786,0.,.504),g.spots.town_crate[0])
	g.update_target()
	assert(g.active!="town_crate")
	for id in ["town_bench","town_vat","town_steam"]:await play(id)
	await bowl()
	await print_pair()
	for id in ["town_tray","town_oven","town_crate","town_board","town_drawers","town_wait","town_doctor"]:await play(id)
	await play("town_flags")
	assert(u.game==day.flags)
	for i in 3:
		tap(KEY_F if i!=2 else KEY_E)
		await skip(223)
		tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_1)
	await talk()
	assert(g.read.town_heels==4 and g.read.town_steps=="brick" and not g.focusing)
	await play("town_cactus")
	assert(u.options.size()==2)
	await snap("flower")
	tap(KEY_2)
	await talk()
	assert(g.read.town_reply=="pin" and not g.focusing)
	await skip(45)
	assert(is_zero_approx(lane.parts.ClothFlower.rotation.z))
	await play("longstreet")
	tap(KEY_2)
	await talk()
	assert(g.phase=="longstreet" and lane.entered)
	for k in day.TARGETS:assert(k=="longstreet" or g.read.has(k))
	var saved=g.saves.read_page("longstreet")
	assert(saved.read.town_heels==4 and saved.read.town_steps=="brick")
	assert(saved.read.town_reply=="pin" and saved.read.town_music=="two" and saved.read.town_cake==1)
	assert(not table.valid({"town_cake":-1,"town_turn":1}) and not table.valid({"town_reply":true}))
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[saved]
	g.saves.resume(g)
	assert(lane.entered and table.partner[3].visible and lane.seals[1].visible and g.read.town_reply=="pin")
	await play("longstreet")
	tap(KEY_1)
	await talk()
	assert(u.game==day.ride and day.ride.road.on_road)
	tap(KEY_X)
	await talk()
	assert(g.read.town_breeze=="quiet" and not day.ride.road.on_road)
	assert(not lane.entered and g.phase=="backhill")
	print("LONGSTREET_PASS ",POS.size()," points, two kitchens, private and public, back to tricycle, objects restored")
	await g.shutdown()
