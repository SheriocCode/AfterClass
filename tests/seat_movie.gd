extends "res://tests/gate_movie.gd"

# Three moments on the same route. Each cut starts from an actual stop
# saved by --seat-takes. No player files, invented choices or hidden HUD.
var played=0

func cut(end):
	var start=u.fade
	var ticks=14 if photos else 46
	for i in ticks:
		u.fade=lerpf(start,end,smoothstep(.0,1.,(i+1.)/ticks))
		await physics_frame

func turn_page(day):
	var qa="user://afterclass06_test_story_%x_window_"%ProjectSettings.globalize_path("res://").hash()
	var data=g.saves.read_file(qa+day+".dat",day,false,false)
	if data.is_empty() or data.history.size()<=played:
		push_error("Need --route --porter --seat-takes at "+day)
		quit(2)
		return
	played=data.history.size()
	stamp(day+" "+str(played))
	if g.dorm.running:g.dorm.leave(g)
	if day=="lastglass":
		# There is no new button or new public bookmark at the window.
		var classroom=data.duplicate()
		classroom.id="lastdesk"
		g.saves.restore_data(g,classroom,true)
		g.pending=day
		g.set_phase(day,false)
		g.place(Vector3(146.47,0,-1.08),Vector3(147.72,.951,.194))
	else:g.saves.restore_data(g,data,true)
	await skip(7)
	assert(g.phase==day and g.ui.history==data.history and g.read==data.read and u.side_trip)
	assert(g.saves.prefix==PREFIX and not g.score.can_write)

func test():
	if "--west" not in OS.get_cmdline_user_args():
		push_error("Use the test shelf")
		quit(2)
		return
	root.size=Vector2i(1280,720)
	spawn()
	g.set_process_input(false)
	g.last_bus.install(g)
	u.fade=1.
	await frames(6)
	if OS.has_feature("movie"):assert(g.snd.audible and g.score.allowed)
	await turn_page("dorm")
	await face(g.spots.theatre[0],18)
	await cut(.0)
	await wait_here(147)
	assert(g.ui.pocket.hot=="coin" and not g.dorm.stub.visible)
	await aim("dorm_ticket",55)
	await wait_here(52)
	assert(g.ui.pocket.hot=="")
	await save_frame("write")
	tap(KEY_E)
	await read_lines()
	assert(g.dorm.stub.visible and g.read.has("dorm_ticket") and not g.focusing)
	await wait_here(80)
	await cut(1.)
	await turn_page("goodbye")
	assert(g.graduation.stub.visible and g.ui.looking_at_face() and not g.read.has("gate_boat"))
	await cut(.0)
	await wait_here(145)
	driver.key(KEY_D)
	await skip(28)
	driver.key(KEY_D,false)
	await skip(12)
	await move_to(g.spots.gate_boat[0].x,.061)
	await aim("gate_boat")
	tap(KEY_E)
	await read_lines()
	assert(g.ui.history.any(func(row):return row[1].contains("操场上有两个你")))
	await face(g.spots.goodbye[0],74)
	await wait_here(74)
	await cut(1.)
	await turn_page("lastglass")
	assert(g.read.has("gate_boat") and g.read.has("dorm_ticket"))
	await cut(.0)
	await wait_here(132)
	await move_to(146.47,1.79)
	await aim("lastglass")
	tap(KEY_E)
	await skip(83)
	var steam=g.mist.sill
	assert(steam.open and steam.chosen(1).id=="hoop" and steam.selected==-1)
	var glass=steam.panes[1].material_override
	assert(glass.get_shader_parameter("offset_glass")>.99)
	var middle=hash(g.mist.marks.get_data())
	await save_frame("double")
	await wait_here(105)
	tap(KEY_RIGHT)
	stamp(steam.chosen(1).line)
	await skip(107)
	assert(steam.selected==1 and glass.get_shader_parameter("offset_glass")<.01)
	await save_frame("one")
	await wait_here(154)
	tap(KEY_F)
	await skip(72)
	assert(g.read.sill_pair[1]=="hoop" and hash(g.mist.marks.get_data())==middle)
	assert(steam.Lines.valid(g.read) and not FileAccess.file_exists(PREFIX+"lastdesk.dat"))
	var level=AudioServer.get_bus_volume_db(0)
	for j in 84:
		u.fade=smoothstep(.0,1.,(j+1.)/84.)
		if OS.has_feature("movie"):AudioServer.set_bus_volume_db(0,level+linear_to_db(maxf(.0001,1.-(j+1.)/84.)))
		await physics_frame
	print("SEAT_MOVIE_PASS 3 visits ",g.read.sill_pair)
	print("HOME_MOVIE_PASS ",lines," lines, ",Engine.get_frames_drawn()," frames, ",Engine.get_physics_frames()," ticks")
	await g.shutdown()
