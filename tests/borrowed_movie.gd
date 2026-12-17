extends "res://tests/home_movie.gd"

# Three excerpts, using the same pocket and the same route across the aisle.
# Only the two ellipses change the date. We never set any of the read flags.
var origin
var press_point
var old_seat
var old_fov

func shade(to,ticks):
	var start=u.fade
	for i in ticks:
		u.fade=lerpf(start,to,smoothstep(.0,1.,(i+1.)/ticks))
		await physics_frame

func visit(day,prop):
	if day!="newmate" and u.fade<.999:await shade(1.,34)
	g.saves.restore(g,day)
	var offset=g.term.summer.THEN if day=="lastdesk" else Vector3.ZERO
	if day=="newmate":origin=g.eye.global_transform
	# Restoring Monday puts us just across the same aisle.
	assert((g.eye.global_position-offset).is_equal_approx(origin.origin))
	stamp(u.date_card)
	await skip(16)
	await shade(0.,36)
	await skip(111)
	await face(Vector3(-1.31,1.31,-.42)+offset,34)
	await driver.walk(-1.31+offset.x,-.42)
	if day=="newmate":old_seat=g.spots.newmate[0]
	await face(old_seat+offset,43)
	await skip(68)
	var desk=g.term.stamp.marks[0].global_position+offset
	await face(desk,42)
	await skip(70)
	assert(u.pocket.hot==prop,day+" expected "+prop+" got "+u.pocket.hot)
	stamp(prop)
	tap(KEY_R)
	assert(g.focusing and u.pocket.talking)
	if prop=="borrow":press_point=g.term.stamp.on_desk.global_position
	elif prop=="lend":
		assert(press_point.is_equal_approx(g.term.stamp.on_desk.global_position))
		assert(g.term.stamp.answers[0].is_visible_in_tree())
	else:
		assert((press_point+offset+Vector3.UP*.005).is_equal_approx(g.term.stamp.on_desk.global_position))
		assert(g.term.stamp.answers[1].is_visible_in_tree())
		assert(g.term.stamp.lid.cap.is_visible_in_tree() and g.term.stamp.lid.covered)
	if prop=="desk":
		for i in 2:
			stamp(u.caption)
			lines+=1
			await skip(141)
			tap(KEY_E)
		while g.term.stamp.lid.moving:await physics_frame
		assert(u.caption==g.term.stamp.ANSWER)
		await skip(69)
	await read_lines()
	assert(g.read.has("pouch_"+prop) and not g.focusing and not u.pocket.talking)
	await skip(30)
	await face(old_seat+offset,48)
	await skip(108 if day=="lastdesk" else 74)

# Carry the pencil through the cut just as we carried the stamped desk.
func answer():
	await face(g.spots.monday[0],38)
	await skip(36)
	g.update_target()
	assert(g.active=="monday")
	tap(KEY_E)
	for i in 15:
		if u.exchange:break
		assert(u.caption!="" and u.options.is_empty())
		stamp(u.caption)
		lines+=1
		await skip(clampi(51+u.caption.length()*7,118,212))
		tap(KEY_E)
	assert(u.exchange==g.spring.rows)
	stamp("first row")
	await skip(116)
	tap(KEY_R)
	await skip(35)
	tap(KEY_R)
	await skip(136)
	assert(g.spring.rows.count==2 and g.girl.turn_back>.94)
	stamp("third row")
	lines+=2
	tap(KEY_E)
	assert(u.caption.contains("星期六") and g.read.front_reply==2)
	stamp(u.caption)
	lines+=1
	await skip(176)
	# Ellipsis before the New Year scene. Leave the winter bookmark intact.
	await shade(1.,37)
	u.caption=""
	u.who=""
	g.timeline.clear()
	g.focusing=false
	g.eye.fov=old_fov

func test():
	if "--west" not in OS.get_cmdline_user_args():
		push_error("Record with a separate shelf.")
		quit(2)
		return
	root.size=Vector2i(1280,720)
	spawn()
	g.set_process_input(false)
	g.testing=false
	u.title=false
	u.fade=1.
	assert(g.preview_save and not g.score.can_write and g.saves.prefix==PREFIX)
	if OS.has_feature("movie"):assert(g.snd.audible and g.score.allowed)
	await visit("newmate","borrow")
	await visit("monday","lend")
	old_fov=g.eye.fov
	await answer()
	await visit("lastdesk","desk")
	tap(KEY_F)
	await skip(122)
	assert(u.game==g.afterphoto and g.afterphoto.old)
	tap(KEY_R)
	await skip(123)
	assert(not g.afterphoto.old)
	tap(KEY_F)
	await skip(71)
	assert(not u.game and not g.read.has("recent_to"))
	# Same person-sized patch of air. Hold before leaving the room.
	await face(g.term.summer.THEN+Vector3(-3.84,1.58,1.48),74)
	await skip(93)
	var gain=AudioServer.get_bus_volume_db(0)
	for j in 84:
		var t=float(j+1)/84.
		u.fade=smoothstep(.0,.93,t)
		if OS.has_feature("movie"):AudioServer.set_bus_volume_db(0,gain+linear_to_db(maxf(.0001,1.-t)))
		await physics_frame
	stamp("BORROWED_MOVIE_PASS")
	print("HOME_MOVIE_PASS ",lines," lines, ",Engine.get_frames_drawn()," frames, ",Engine.get_physics_frames()," ticks")
	await g.shutdown()
