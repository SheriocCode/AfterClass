extends SceneTree
var g
func _initialize(): call_deferred("run")
func view(name,at,look,fov=55):
	g.place(at,look)
	g.ui.date_time=0
	g.ui.hint_time=0
	g.eye.fov=fov
	for i in 23: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
	print("FRAME ",name)
func shot_echo(place):
	for j in 52:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/echo_"+place+".png")
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.locked=true
	g.term.scene(g,"camera")
	await view("body",Vector3(104.02,0,2.856),Vector3(104,1.522,2.36),34.)
	g.term.scene(g,"lastdesk")
	await view("desks",Vector3(149.63,0,-1.31),Vector3(147.58,.932,.186),50.)
	g.term.scene(g,"rank")
	g.term.event(g,"ranks")
	await view("seating",Vector3(-1.161,0,-3.35),Vector3(.05,1.159,.63))
	g.term.event(g,"unrank")
	g.term.scene(g,"girl")
	g.stage_scene("meeting")
	g.phase="window"
	g.cue("watch")
	await view("parents",g.player.position,Vector3(-2.78,1.26,.23),37.)
	for n in g.room.parents:n.hide()
	for n in g.room.copies:n.show()
	for place in ["four","five"]:
		g.phase=place
		g.cue("watch")
		g.ambience(.016)
		await shot_echo(place)
	g.phase="home"
	await view("home402",Vector3(5.19,0,18.42),Vector3(5.36,1.483,20.85),68.)
	g.stage_scene("yard")
	await view("court",Vector3(60,0,5.94),Vector3(60.,4.17,-14.6),58.)
	await view("gate402",Vector3(60,0,-8.643),Vector3(60.,5.39,-14.6),84.)
	await view("desk7",Vector3(59.624,0,-1.75),Vector3(58.69,1.132,-2.39),39.)
	g.room.call_names(g.snd)
	g.room.tape_light.show()
	g.place(Vector3(59.53,0,-2.101),Vector3(60.628,1.262,3.563))
	g.room.face_cards(g.player.position)
	for i in 97: await process_frame
	await view("testimony",Vector3(59.53,0,-2.101),Vector3(60.628,1.262,3.563),55.)
	g.place(Vector3(60.863,0,-1.79),Vector3(57.97,1.764,3.873))
	g.room.face_cards(g.player.position)
	await view("rollcall",g.player.position,Vector3(57.97,1.764,3.873),45.)
	g.stage_scene("cut")
	g.stage_scene("outside")
	await view("snow_gate",Vector3(30.34,0,3.956),Vector3(30,1.24,-5.18))
	print("CLOSEUPS_OK")
	await g.shutdown()
