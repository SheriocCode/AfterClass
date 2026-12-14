extends SceneTree
# Check that the physical seating, the monthly exam and the visitors agree.
var g
var photos=false
func _initialize():call_deferred("run")

func view(name,at,aim,fov=55.):
	if not photos:return
	g.place(at,aim)
	g.ui.date_time=0.
	g.ui.hint_time=0.
	g.eye.fov=fov
	for i in 12:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)
	print("FRAME ",name)

func run():
	photos=DisplayServer.get_name()!="headless" and "--photos" in OS.get_cmdline_user_args()
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.locked=true
	g.term.scene(g,"newmate")
	await physics_frame
	await physics_frame
	var w=g.room
	var furniture=0
	var chairs=0
	var marks=g.term.desks.multimesh
	assert(marks.instance_count==48 and w.PLAN.size()*w.SEATS.size()==48)
	for o in w.get_children():
		if not o is MultiMeshInstance3D:continue
		if o.name in ["AshDesk","OakDesk","Deskmate"]:furniture+=o.multimesh.instance_count
		if o.name in ["AshChair","OakChair","Companion"]:chairs+=o.multimesh.instance_count
	assert(furniture==48 and chairs==48)
	for k in 48:
		var actual=marks.get_instance_transform(k).origin
		var at=w.seat_position(int(k/8),k%8)
		assert((actual-at-Vector3.UP*1.138).length()<.001)
	for person in w.parents:
		var matched=false
		for k in 48:
			if person.position.distance_to(w.chair_position(int(k/8),k%8))<.002:matched=true
		assert(matched)
	for x in [-1.19,1.19]:
		var start=Transform3D(Basis(),Vector3(x,.005,-3.59))
		assert(not g.player.test_move(start,Vector3(0,0,7.61)))
	for z in [-.42,.97]:
		var start=Transform3D(Basis(),Vector3(1.219,.005,z))
		assert(not g.player.test_move(start,Vector3(-4.388,0,0)))
	assert(w.month==9 and w.quarter.all(func(p):return p.visible))
	await view("desk_first",Vector3(-1.3,0,-.496),Vector3(-2.3,1.127,.468),57)
	await view("desk_all",Vector3(1.221,0,-3.456),Vector3(-.29,1.07,.926),66.)
	await view("desk_work",Vector3(-1.157,0,-.43),Vector3(-.126,.77,.161),48.)
	await view("desk_eye",Vector3(1.23,0,.979),Vector3(.418,.819,1.466),37.)
	await view("desk_pen",Vector3(-1.154,0,2.36),Vector3(-2.219,.82,1.566),46.)
	for field in ["newmate","duty","rank","girl"]:
		g.term.scene(g,field)
		var count=w.quarter.filter(func(b):return b.visible).size()
		assert(count=={"newmate":3,"duty":2,"rank":1,"girl":0}[field])
		await view("trees_"+field,Vector3(-2.331,-.188,1.012),Vector3(-9.,2.28,-.455),46.)
		if field=="rank":
			g.term.event(g,"ranks")
			await view("seat_labels",Vector3(-1.232,0,3.699),Vector3(.046,1.061,-1.891),58.)
			g.term.event(g,"unrank")
	g.stage_scene("spring_day")
	assert(w.month==4 and w.quarter[2].visible)
	await view("trees_april",Vector3(-2.331,-.188,1.012),Vector3(-9.,2.28,-.455),46.)
	print("SEATING_PASS ",furniture," + ",chairs," parents ",w.parents.size())
	await g.shutdown()
