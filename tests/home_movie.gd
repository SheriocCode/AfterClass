extends "res://tests/byway.gd"
# One continuous run. Walk the same collision path as the route test, but
# turn the camera before walking and let each line sit at reading speed.
const Yard=preload("res://scripts/world/mill_yard.gd")
const P=Yard.ORIGIN
var lines=0

func stamp(id):
	print("REEL ",Engine.get_frames_drawn()," ",Engine.get_physics_frames()," ",id)

func face(point,minimum=32):
	var offset=point-(g.player.position+Vector3.UP*1.58)
	var start=g.player.rotation.y
	var end=atan2(-offset.x,-offset.z)
	var pitch=g.eye.rotation.x
	var next=atan2(offset.y,Vector2(offset.x,offset.z).length())
	var ticks=maxi(minimum,ceili(absf(angle_difference(start,end))*40.))
	for j in ticks:
		var t=smoothstep(.0,1.,(j+1.)/ticks)
		g.player.rotation.y=lerp_angle(start,end,t)
		g.eye.rotation.x=lerpf(pitch,next,t)
		await physics_frame

func stroll(x,z):
	var to=P+Vector3(x,0,z)
	to.y=1.58-g.player.position.distance_to(to)*.138
	await face(to,18)
	await driver.walk(to.x,to.z)

func read_lines():
	for i in 22:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		lines+=1
		stamp(u.caption)
		await skip(clampi(46+u.caption.length()*7,74,243))
		tap(KEY_E)
	assert(false,"Should have reached a choice or the yard")

func touch(id):
	await face(g.spots[id][0])
	await skip(42)
	g.update_target()
	assert(g.active==id,"Expected "+id+", got "+g.active)
	stamp(id)
	tap(KEY_E)
	await read_lines()

func reply(index):
	assert(u.options.size()==2)
	await skip(111)
	if u.picked!=index:tap(KEY_DOWN)
	await skip(63)
	assert(u.picked==index)
	tap(KEY_E)
	await read_lines()
	await skip(48)

func opening():return [KEY_5,"apricot"]

func test():
	if "--west" not in OS.get_cmdline_user_args():
		push_error("Record with an isolated shelf")
		quit(2)
		return
	root.size=Vector2i(1280,720)
	spawn()
	g.set_process_input(false)
	g.last_bus.install(g)
	await frames(6)
	assert(not g.score.can_write and u.title)
	if OS.has_feature("movie"):assert(g.snd.audible and g.score.allowed)
	await skip(121)
	tap(KEY_J)
	await skip(91)
	var first=opening()
	tap(first[0])
	await skip(98)
	tap(KEY_E)
	await after(first[1])
	g.set_process_input(false)
	assert(not g.score.can_write and not g.read.has("wrong_address"))
	await skip(106)
	await visit_yard()
	# A gentle handoff at the very end of the recording only.
	if OS.has_feature("movie"):
		var level=AudioServer.get_bus_volume_db(0)
		for j in 66:
			AudioServer.set_bus_volume_db(0,level+linear_to_db(maxf(.0001,1.-(j+1.)/66.)))
			await physics_frame
	print("HOME_MOVIE_PASS ",lines," lines, ",Engine.get_frames_drawn()," frames, ",Engine.get_physics_frames()," ticks")
	await g.shutdown()

func visit_yard():
	await stroll(-.613,-5.433)
	await stroll(.757,-7.28)
	await touch("wrong_address")
	await skip(73)
	assert(g.north.land.mill.gate.disabled)
	await face(P+Vector3(9.876,1.27,-7.47))
	await stroll(3.866,-7.336)
	await face(P+Vector3(8.386,1.129,-8.256))
	await skip(86)
	await stroll(6.165,-7.362)
	await skip(52)
	await stroll(8.347,-7.162)
	await touch("mill_press")
	var game=g.mill.game
	assert(u.game==game and game.state=="wind")
	stamp("press")
	await skip(82)
	for i in 3:
		key(KEY_D)
		await skip(106 if i!=1 else 68)
		key(KEY_D,false)
		assert(game.feed>.43)
		await skip(37)
		tap(KEY_SPACE)
		if i!=2:await skip(57)
	await read_lines()
	await reply(1)
	assert(g.read.mill_sets==3 and g.read.mill_share=="two")
	await face(P+Vector3(8.292,1.341,-11.666))
	await skip(104)
	await stroll(6.071,-9.003)
	await touch("mill_pool")
	assert(u.game==game and game.state=="skim")
	stamp("pool")
	await skip(62)
	key(KEY_A)
	await skip(98)
	key(KEY_A,false)
	await skip(119)
	assert(game.state=="seen","Spoon "+str(game.spoon)+" vs shrimp "+str(game.shrimp))
	stamp("shrimp")
	await skip(81)
	tap(KEY_E)
	await read_lines()
	await reply(0)
	assert(g.read.mill_seen=="hold" and g.read.mill_fold)
	await face(P+Vector3(8.292,1.341,-11.666))
	await skip(132)
