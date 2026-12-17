extends "res://tests/home_movie.gd"
# A complete walk in from the bus. No time skips, phase jumps or external audio.
# Use the real entry scene, but an empty, process-specific test shelf.
func along(x,z):
	var p=g.player.position
	var at=Vector3(x,p.y+1.43,z)
	if Vector2(p.x-x,p.z-z).length()>.19:
		await face(at,24)
		await driver.walk(x,z)
	stamp(g.player.position)

func test():
	if "--west" not in OS.get_cmdline_user_args():
		push_error("Record with a separate shelf.")
		quit(2)
		return
	root.size=Vector2i(1280,720)
	var start=load("res://scenes/main.tscn").instantiate()
	root.add_child(start)
	current_scene=start
	while current_scene==start:await process_frame
	bind_scene()
	g.set_process_input(false)
	g.testing=true
	g.preview_save=true
	g.saves.scan(g,true)
	g.saves.prefix=PREFIX
	assert(g.ui.title and not g.score.can_write and g.saves.pages.is_empty())
	if OS.has_feature("movie"):assert(g.snd.audible and g.score.allowed)
	await skip(237)
	var eye=g.eye.global_transform
	tap(KEY_E)
	g.testing=false
	assert(not u.title and g.phase=="stop" and eye.is_equal_approx(g.eye.global_transform))
	stamp("下一站，县中。")
	await skip(183)
	await along(101.472,3.778)
	await touch("stop")
	assert(g.phase=="alight")
	await skip(49)
	await touch("alight")
	assert(g.phase=="bus")
	# A focus change to the editor during offline capture must not leave
	# the pause sheet up. Player-driven windows retain normal auto-pause.
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(not paused and not u.paused)
	await skip(86)
	await along(97.53,.37)
	await touch("bus")
	assert(g.phase=="notice" and not g.handset.raised)
	await skip(54)
	await along(104.2,.37)
	await along(104.2,-3.48)
	await touch("notice")
	assert(g.phase=="newmate")
	await skip(88)
	var fan=g.term.summer
	await face(fan.MOTORS[0],56)
	await skip(61)
	await along(-1.22,-.42)
	await along(-1.22,-3.638)
	await along(-2.566,-3.638)
	await touch("fall_switch")
	assert(g.read.has("fan_tip") and fan.setting==2)
	await skip(193)
	await along(-1.22,-3.638)
	await along(-1.22,-.42)
	await touch("newmate")
	assert(g.phase=="looseleaf")
	await touch("looseleaf")
	assert(g.phase=="blink" and g.sunny.running and not u.paused)
	await face(g.spots.newmate[0],52)
	await skip(57)
	await face(g.spots.seat[0],46)
	await skip(64)
	assert(u.pocket.hot=="borrow")
	tap(KEY_R)
	await read_lines()
	assert(g.read.has("pouch_borrow") and g.phase=="blink" and not g.focusing)
	await face(g.spots.newmate[0],58)
	await skip(77)
	if OS.has_feature("movie"):
		var gain=AudioServer.get_bus_volume_db(0)
		for j in 60:
			AudioServer.set_bus_volume_db(0,gain+linear_to_db(maxf(.0001,1.-(j+1.)/60.)))
			await physics_frame
	stamp("FIRST_DAY_MOVIE_PASS")
	print("HOME_MOVIE_PASS ",lines," lines, ",Engine.get_frames_drawn()," frames, ",Engine.get_physics_frames()," ticks")
	await g.shutdown()
