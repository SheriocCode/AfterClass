extends "res://tests/home_movie.gd"

# First play --route --porter on this checkout. Borrow its camera bookmark,
# never the player's shelf, and never set a history flag for the camera.
var photos="--photos" in OS.get_cmdline_user_args()
var returned=false
var at=0

func wait_here(n):
	await skip(mini(n,19) if photos else n)

func save_frame(tag):
	if photos:
		await snap("gate_"+tag)

func read_gate():
	for i in 40:
		while g.locked:await physics_frame
		if u.caption=="" or u.game or u.options:return
		var text=u.caption
		stamp(text)
		lines+=1
		await wait_here(clampi(50+text.length()*7,86,263))
		if text.contains("相机自己"):
			assert(g.read.has("photo_timer"))
			at=lines
			await save_frame("sound")
		if text=="那给我洗两张。":
			assert(lines==at+2 and at>0 and u.history[-2][1]=="嗯。")
			returned=true
			await save_frame("copies")
		if text.contains("操场上有两个你"):
			assert(g.graduation.stub.is_visible_in_tree())
			await save_frame("two")
		if text=="小满！":
			assert(g.player.position.z>4.)
			await save_frame("call")
		if text=="我们都没问，该寄到哪里。":
			await wait_here(73)
			return
		tap(KEY_E)
	assert(false,"Waiting at the gate")

func aim(key,n=44):
	await face(g.spots[key][0],n)
	await wait_here(36)
	g.update_target()
	assert(g.active==key,"Expected "+key+", got "+g.active)

func move_to(x,z):
	var point=Vector3(x,1.27,z)
	point.y=1.58-g.player.position.distance_to(point)*.173
	await face(point,31)
	await driver.walk(x,z)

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
	assert(not g.score.can_write)
	if OS.has_feature("movie"):assert(g.snd.audible and g.score.allowed)
	g.saves.prefix="user://afterclass06_test_story_%x_"%ProjectSettings.globalize_path("res://").hash()
	var data=g.saves.read_page("camera")
	g.saves.prefix=PREFIX
	if data.is_empty() or not data.read.has("photo_spoken") or not data.read.has("dorm_ticket"):
		push_error("Play --route --porter on this checkout first")
		quit(2)
		return
	g.saves.restore_data(g,data,true)
	assert(u.side_trip and g.phase=="camera")
	await wait_here(133)
	await move_to(103.47,3.43)
	await aim("camera")
	tap(KEY_E)
	await read_gate()
	assert(g.graduation.aiming)
	await wait_here(58)
	tap(KEY_UP)
	driver.key(KEY_A)
	await skip(13)
	driver.key(KEY_A,false)
	await wait_here(107)
	await save_frame("finder")
	tap(KEY_E)
	await skip(5)
	await read_gate()
	assert(g.phase=="goodbye" and g.read.class_print.size()==583200)
	await move_to(102.09,3.39)
	await move_to(102.09,.71)
	await aim("goodbye")
	tap(KEY_E)
	await read_gate()
	assert(returned and g.phase=="goodbye" and g.active=="goodbye" and u.looking_at_face())
	await wait_here(86)
	await save_frame("stay")
	# A small step to the right, keeping her in view.
	driver.key(KEY_D)
	await skip(28)
	driver.key(KEY_D,false)
	await skip(12)
	assert(g.player.position.z>.42)
	for k in ["gate_boat","gate_jar","gate_passes"]:
		assert(k in g.offered())
		var x=g.spots[k][0].x
		await move_to(x,.061)
		await aim(k)
		assert(not u.looking_at_face())
		tap(KEY_E)
		await wait_here(31)
		await save_frame(k.trim_prefix("gate_"))
		await read_gate()
		assert(k not in g.offered() and g.read.has(k))
		await wait_here(34)
	await move_to(103.31,.54)
	await move_to(102.09,.71)
	await aim("goodbye")
	tap(KEY_E)
	await read_gate()
	assert(returned and u.caption=="我们都没问，该寄到哪里。" and g.saves.prefix==PREFIX)
	var volume=AudioServer.get_bus_volume_db(0)
	for j in 66:
		u.fade=smoothstep(.0,1.,(j+1.)/66.)
		if OS.has_feature("movie"):
			AudioServer.set_bus_volume_db(0,volume+linear_to_db(maxf(.0001,1.-(j+1.)/66.)))
		await physics_frame
	print("GATE_MOVIE_PASS ",at," ",data.history.size())
	print("HOME_MOVIE_PASS ",lines," lines, ",Engine.get_frames_drawn()," frames, ",Engine.get_physics_frames()," ticks")
	await g.shutdown()
