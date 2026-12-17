extends "res://tests/town.gd"
const Room=preload("res://scripts/world/blue_room.gd")
const O=Room.ORIGIN
const LOC={
	"tile_fan":[.231,-2.941],"tile_jar":[-2.384,-3.213],"tile_noodles":[-2.873,-1.779],"tile_clock":[.722,-3.276],
	"tile_crock":[-2.978,-2.062],"tile_hat":[-3.19,-1.94],"tile_bowl":[3.284,-1.36],"tile_elbow":[3.309,-1.218],
	"tile_seeds":[2.479,-1.148],"tile_tv":[1.723,-3.467],"tile_bed":[2.861,-3.451]}
var room
var cook

func prepare():
	spawn()
	g.saves.prefix="user://afterclass06_test_pantry_"
	g.saves.preview(g,"apricot")
	u.side_trip=false
	await skip(15)
	room=g.north.land.blue
	cook=g.pantry.game
	assert(g.phase=="apricot" and room.parts and not g.ui.album)

func begin(id):
	var p=LOC[id]
	aim(id,O+Vector3(p[0],.0,p[1]))
	await frames(4)
	tap(KEY_E)
	await talk()

func move_to(p):
	var event=InputEventMouseMotion.new()
	event.position=p
	g._input(event)

func test():
	root.size=Vector2i(1280,720)
	await prepare()
	assert(room.threads.size()==12)
	g.place(O+Vector3(.0,-.235,2.016),O+Vector3(.0,1.2,.0))
	await skip(15)
	await snap("threshold")
	g.place(O+Vector3(.0,.0,.061),O+Vector3(.3,1.112,-2.541))
	await skip(15)
	assert(room.silk>.314 and not g.offered().has("tile_fan"))
	g.place(O+Vector3(.086,.0,-1.583),O+Vector3(3.76,1.126,-2.805))
	await skip(14)
	await snap("interior")
	tap(KEY_N)
	await frames()
	assert(u.atlas.near.active and u.atlas.near.room_name=="北巷    奶奶家")
	for id in LOC:assert(u.atlas.near.slots.any(func(s):return s.id==id),id)
	assert(u.atlas.near.slots.size()==LOC.size()+2)
	await snap("kitchen_map")
	tap(KEY_ESCAPE)
	for j in 4:
		await begin("tile_fan")
		assert(g.read.tile_speed==(j+1)%3)
	await skip(48)
	await snap("fan")
	await begin("tile_bowl")
	assert(u.game==cook)
	tap(KEY_X)
	assert(not g.focusing and not u.game and not g.read.has("tile_bowl"))
	await begin("tile_bowl")
	await snap("raw")
	if hardware:
		var centre=cook.centre
		var point=centre+Vector2(95.,.0)
		mouse(point)
		for j in 128:
			move_to(centre+Vector2.from_angle(.161*j)*95.)
			if j%6==0:await skip(1)
		mouse(point,false)
	else:
		key(KEY_E)
		await skip(171)
		key(KEY_E,false)
	assert(cook.mode=="cover")
	await skip(54)
	await snap("lid")
	tap(KEY_ESCAPE)
	assert(paused)
	var t=cook.phase
	await frames(7)
	assert(cook.phase==t)
	tap(KEY_ESCAPE)
	tap(KEY_F)
	await skip(6)
	tap(KEY_E)
	await skip(44)
	assert(cook.mode=="choose")
	await snap("holes")
	if hardware:
		mouse(cook.spots[2])
		mouse(cook.spots[2],false)
	else:
		tap(KEY_LEFT)
		tap(KEY_E)
	await skip(39)
	await snap("first")
	await skip(38)
	await talk()
	assert(g.read.tile_first==("sister" if hardware else "rim") and g.read.tile_foam==hardware)
	await begin("tile_crock")
	assert(cook.mode=="water")
	await snap("glare")
	tap(KEY_X)
	assert(not g.read.has("tile_crock") and not u.game)
	await begin("tile_crock")
	if hardware:mouse(cook.spots[4])
	else:key(KEY_E)
	await skip(34)
	await snap("breath")
	await skip(88)
	if hardware:mouse(cook.cursor,false)
	else:key(KEY_E,false)
	await talk()
	assert(g.read.tile_coin==("white" if hardware else "gold"))
	for id in ["tile_jar","tile_noodles","tile_clock","tile_hat","tile_seeds","tile_tv","tile_bed"]:await begin(id)
	await begin("tile_elbow")
	assert(u.game==g.pantry.spring)
	tap(KEY_E)
	await skip(31)
	await talk()
	assert(g.read.pipe_kept=="cuff" and g.read.pipe_taps.is_empty())
	for id in LOC:assert(g.read.has(id))
	assert(g.read.tile_flour and u.history.filter(func(entry):return entry[1].contains("一笸箩面条")).size()==1)
	assert(not cook.valid({"tile_foam":3}) and not cook.valid({"tile_first":"bad"}) and not cook.valid({"tile_speed":9}))
	var page=g.saves.read_page("apricot")
	assert(page.read.tile_first==g.read.tile_first and page.read.tile_coin==g.read.tile_coin)
	g.free()
	await process_frame
	spawn()
	g.saves.prefix="user://afterclass06_test_pantry_"
	g.saves.pages=[page]
	g.saves.resume(g)
	await frames()
	room=g.north.land.blue
	assert(not room.parts.Steamer.visible and g.read.tile_speed==1)
	g.place(O+Vector3(-.106,.0,-2.25),O+Vector3(-4.219,.884,-1.671))
	await skip(18)
	await snap("western")
	print("BLUE_ROOM_PASS ",LOC.size()," items, ",g.read.tile_first," and ",g.read.tile_coin," stored, cancel and restart")
	await g.shutdown()
