extends "res://tests/parcels.gd"
# Five side conversations, each played both ways. These are isolated
# scenes. They are never appended to the eight continuous histories.
var seen=[]
var start=0
var chosen=0
var pair=[]
var phase=""

func visit(place):
	if g:
		g.free()
		await process_frame
	spawn()
	await frames()
	if place=="homebus":
		g.last_bus.install(g)
		await jump(9)
	else:
		g.saves.preview(g,place)
	await skip(15)
	assert(g.phase==place and not u.game and u.caption=="" and not paused)

func reach(id):
	phase=g.phase
	start=u.history.size()
	aim(id,g.player.position)
	tap(KEY_E)
	await talk()

func answer():
	assert(u.options.size()==2)
	pair=u.options.duplicate()
	chosen=u.history.size()
	tap(KEY_2 if other else KEY_1)
	await talk()
	assert(u.history[chosen][1]==pair[int(other)])

func record(id):
	assert(not u.options and not u.game and u.caption=="")
	assert(chosen>start and u.history.size()>chosen+1 and id not in seen)
	var lines=[]
	for i in range(start,u.history.size()):
		var row=[phase,id,u.history[i][0],u.history[i][1]]
		if i==chosen:row.append(pair)
		lines.append(row)
	seen.append(id)
	print("SIDE_ROWS ",JSON.stringify(lines))

func twins():
	await visit("village")
	var pos=P+Vector3(5.228,g.north.land.height(10.126,5.228),10.126)
	g.place(pos,g.spots.ice_box[0])
	await skip(4)
	await reach("ice_box")
	await answer()
	assert(g.read.north_ice==("short" if other else "ice"))
	record("ice_box")

func next_door():
	await visit("apricot")
	await driver.walk(x-.613,-5.433)
	await driver.walk(x+.757,-7.28)
	await reach("wrong_address")
	await skip(56)
	assert(g.north.land.mill.gate.disabled)
	await driver.walk(x+3.866,-7.336)
	await driver.walk(x+6.165,-7.362)
	await skip(90)
	await driver.walk(x+8.347,-7.162)
	await reach("mill_press")
	var mill=g.mill.game
	assert(u.game==mill and mill.state=="wind")
	for i in 3:tap(KEY_F)
	await talk()
	await answer()
	assert(g.read.mill_sets==3 and g.read.mill_share==("two" if other else "kid"))
	record("mill_press")
	await driver.walk(x+6.071,-9.003)
	await reach("mill_pool")
	assert(u.game==mill)
	tap(KEY_F)
	await skip(206)
	assert(mill.state=="seen")
	tap(KEY_E)
	await talk()
	await answer()
	assert(g.read.mill_seen==("run" if other else "hold"))
	record("mill_pool")

func one_more_ride():
	await visit("homebus")
	await driver.walk(x-.846,8.861)
	await board("longstreet")
	var m=g.town.P.x
	await driver.walk(m-9.416,3.72)
	await driver.walk(m+.107,3.79)
	await driver.walk(m+9.344,4.515)
	await driver.walk(m+11.164,4.823)
	assert(not g.read.has("town_breeze") and g.read.husk_again=="longstreet")
	await reach("longstreet")
	await answer()
	if other:
		assert(u.game==g.town.ride)
		tap(KEY_F)
		await skip(150)
		tap(KEY_X)
		await talk()
		assert(g.read.town_breeze=="pair")
	else:assert(not g.read.has("town_breeze"))
	await skip(8)
	assert(g.phase=="homebus" and g.north.running and not g.town.lane.entered)
	assert(g.saves.read_page("homebus").read.husk_stories==["longstreet"])
	record("parcel_lift")

func tea_counter():
	await visit("mailbox" if other else "sendoff")
	g.place(g.station.P+Vector3(4.349,.0,3.526),g.spots.teastall[0])
	await reach("teastall")
	await answer()
	assert(g.read.coach_egg==("dark" if other else "pale"))
	record("teastall")

func test():
	await twins()
	await next_door()
	await one_more_ride()
	await tea_counter()
	assert(seen==["ice_box","mill_press","mill_pool","parcel_lift","teastall"])
	print("SIDE_READ_PASS ",int(other)+1," ",seen.size())
	await g.shutdown()
