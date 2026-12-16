extends "res://tests/byway.gd"
const Yard=preload("res://scripts/world/mill_yard.gd")
const Notes=preload("res://scripts/chapters/noodle_day.gd")
const P=Yard.ORIGIN
var mill
var seen=[]
var land

func walk(x,z):
	await driver.walk(P.x+x,z)

func enter(id):
	aim(id,g.player.position)
	tap(KEY_E)
	await talk()
	if id not in seen:seen.append(id)

func replay():
	var name=g.phase
	var prefix=g.saves.prefix
	var book=g.saves.read_page(name)
	assert(book and not g.saves.recovered)
	g.free()
	await process_frame
	spawn()
	g.saves.prefix=prefix
	g.saves.pages=[book]
	g.saves.resume(g)
	await skip(17)
	land=g.north.land.mill
	mill=g.mill.game
	assert(g.phase==name and not u.side_trip and land.gate.disabled and land.open==1.)

func garden():
	await walk(.757,-7.28)
	if not g.read.has("wrong_address"):
		assert(land.open==0. and not land.gate.disabled)
		g.place(g.player.position,P+Yard.GATE)
		g.update_target()
		assert(g.active=="wrong_address")
		u.atlas.invites.lead(g,"comma" if other else "handmill")
		assert(u.pocket.pin.tag=="wrong_address")
		await snap("red_gate")
		tap(KEY_E)
		await talk()
		await skip(55)
		assert(u.pocket.pin.tag==("mill_pool" if other else "mill_press"))
	assert(land.gate.disabled)
	g.place(g.player.position,P+Vector3(9.876,1.174,-7.475))
	await snap("red_open")
	await walk(3.866,-7.336)
	assert(Yard.inside(g.player.position))
	tap(KEY_N)
	assert(paused and u.atlas.near.active and "隔壁" in u.atlas.near.room_name)
	assert(u.atlas.near.slots.all(func(q):return q.id in Notes.TARGETS))
	assert(u.atlas.near.slots.size()==Notes.TARGETS.size())
	await snap("mill_map")
	tap(KEY_N)
	assert(not paused)
	tap(KEY_H)
	assert(u.hint==g.current_clue() and "红铁门" in u.hint)
	u.hint_time=.0
	g.place(g.player.position,P+Vector3(8.386,1.129,-8.256))
	await snap("mill_walk")
	await walk(6.165,-7.362)
	await skip(90)
	assert(g.girl.position.x>P.x+2.593)

func press():
	await walk(8.347,-7.162)
	g.place(g.player.position,P+Vector3(9.691,1.216,-7.403))
	await snap("mill_wide")
	await enter("mill_press")
	assert(u.game==mill and mill.state=="wind" and not g.girl.visible)
	await skip(16)
	await snap("mill_handle")
	if not other:
		key(KEY_D)
		await skip(55)
		tap(KEY_ESCAPE)
		var feed=mill.feed
		assert(feed>.445 and u.paused and mill.held==0)
		key(KEY_D,false)
		tap(KEY_ESCAPE)
		await skip(9)
		assert(not u.paused and is_equal_approx(mill.feed,feed))
		key(KEY_A)
		await skip(2)
		key(KEY_A,false)
		assert(mill.feed<feed)
		tap(KEY_E)
		assert(mill.count==1 and g.read.mill_fold)
		tap(KEY_X)
		assert(not u.game and not g.read.has("mill_press") and g.girl.visible)
		await replay()
		assert(g.read.mill_sets==1 and not g.read.has("mill_press"))
		if g.phase=="apricot":await walk(-.63,-5.446)
		else:await walk(.291,-5.692)
		await garden()
		await walk(8.381,-7.193)
		await enter("mill_press")
		assert(u.game==mill and mill.count==1)
		for i in 2:
			var at=mill.centre+Vector2.RIGHT*91.
			mouse(at)
			for k in 41:
				var e=InputEventMouseMotion.new()
				e.position=mill.centre+Vector2.from_angle(.248*(k+1))*91.
				g._input(e)
			mouse(at,false)
			assert(mill.feed>.966)
			await snap("mill_noodles")
			tap(KEY_SPACE)
	else:
		for i in 3:tap(KEY_F)
	await talk()
	assert(not u.game and u.options.size()==2)
	tap(KEY_1 if other else KEY_2)
	await talk()
	assert(g.read.mill_sets==3 and g.read.mill_share==("kid" if other else "two"))
	for j in 3:assert(land.parts["Sheaf"+str(j)].visible)
	g.place(g.player.position,P+Vector3(8.292,1.341,-11.666))
	await snap("mill_pole")

func pool():
	await walk(6.071,-9.003)
	g.place(g.player.position,P+Yard.WATER+Vector3(0,.326,-.314))
	await snap("mill_well")
	await enter("mill_pool")
	assert(u.game==mill and land.parts.GlassShrimp.visible)
	await skip(12)
	await snap("mill_basin")
	if not other:
		mouse(g.eye.unproject_position(P+Yard.WATER+Vector3(mill.shrimp.x,0,mill.shrimp.y)))
		await skip(58)
		assert(mill.dart==1)
		tap(KEY_X)
		assert(not g.read.has("mill_pool") and not u.game)
		await enter("mill_pool")
		key(KEY_A)
		await skip(88)
		key(KEY_A,false)
		await skip(91)
	else:
		tap(KEY_F)
		await skip(200)
	assert(mill.state=="seen" and not u.options,"Not seen "+str([mill.spoon,mill.shrimp,mill.calm]))
	await snap("mill_shrimp")
	tap(KEY_E)
	await talk()
	assert(not u.game and u.options)
	tap(KEY_2 if other else KEY_1)
	await talk()
	assert(g.read.mill_seen==("run" if other else "hold"))
	assert(not land.parts.GlassShrimp.visible and g.girl.visible)

func extra():
	await walk(4.638,-10.23)
	await enter("mill_bar")
	await enter("mill_squash")
	await walk(4.761,-8.733)
	await walk(7.49,-9.691)
	await walk(8.165,-10.331)
	await enter("mill_tag")
	if other:assert(u.history.any(func(entry):return "先把门打开" in entry[1]))
	await walk(8.184,-8.56)
	await enter("mill_flour")
	await walk(8.286,-6.434)
	await enter("mill_cup")
	await walk(8.827,-5.882)
	await enter("mill_towel")
	await walk(7.475,-6.793)
	await walk(5.716,-6.722)
	aim("mill_feed",g.player.position)
	var pos=g.player.position
	tap(KEY_E)
	await skip(134)
	await snap("chick")
	await talk()
	assert(g.player.position.is_equal_approx(pos) and g.girl.visible)
	await enter("mill_feed")
	await skip(81)
	g.place(g.player.position,P+Vector3(5.242,.467,-5.051))
	await snap("mill_hen")
	await walk(4.881,-5.854)
	await enter("mill_straw")
	await enter("mill_halter")

func test():
	root.size=Vector2i(1280,720)
	for invalid in [{"mill_sets":-1},{"mill_sets":.1},{"mill_sets":[]},{"mill_seen":"run"},{"mill_share":"kid"},{"mill_share":"branch"},{"mill_straw":"no"}]:assert(not Notes.valid(invalid))
	spawn()
	g.saves.preview(g,"apricot" if not other else "village")
	u.side_trip=false
	if other:g.read.yard_number=true
	g.saves.save(g)
	await skip(13)
	land=g.north.land.mill
	mill=g.mill.game
	for id in ["peep","peck","roller"]:
		assert(g.snd.bank[id].loop_mode==AudioStreamWAV.LOOP_DISABLED and g.snd.bank[id].get_length()<.8)
	if not other:await walk(-.612,-5.43)
	else:
		await walk(-.143,8.811)
		await walk(-.172,1.481)
		await walk(.424,-5.442)
	await garden()
	if other:
		await pool()
		await walk(7.049,-7.276)
	await press()
	if not other:await pool()
	await extra()
	assert(seen.size()==Notes.TARGETS.size() and Notes.valid(g.read))
	await walk(4.156,-7.276)
	await walk(.671,-7.331)
	assert(not Yard.inside(g.player.position))
	await walk(-.555,-5.416)
	if other:
		assert(g.phase=="village")
		await enter("village")
		assert(u.history.any(func(r):return "她还在隔壁收拾" in r[1]))
	assert(g.phase=="apricot")
	var pages=preload("res://scripts/chapters/riverside_notes.gd").make(g.read)
	assert(pages.filter(func(entry):return entry.key=="nextdoor").size()==2)
	await skip(89)
	await walk(-3.617,-5.386)
	await walk(-6.321,-5.559)
	await walk(-6.575,-6.812)
	await enter("video_call")
	assert(u.history.any(func(r):return "那三把面" in r[1]))
	tap(KEY_2)
	await talk()
	assert(g.saves.read_page("apricot").read.mill_sets==3)
	print("MILL_PASS ",other," ",g.read.mill_share," ",g.read.mill_seen," ",Notes.TARGETS.size()," spots")
	await g.shutdown()
