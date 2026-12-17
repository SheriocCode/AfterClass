extends "res://tests/home_movie.gd"
# A single visit. The shutter, print and light travel through the same notebook.
# No screenshots are fed back in, and the decisions use normal player inputs.

func opening():return [KEY_K,"studio"]

func path_to(points,origin):
	for p in points:
		var to=origin+Vector3(p[0],0.,p[1])
		var lift=1.584-minf(.32,to.distance_to(g.player.position)*.101)
		await face(to+Vector3.UP*lift,18)
		await driver.walk(to.x,to.z)
		await skip(3)

func portrait():
	var base=g.studio.P
	await path_to([[-.277,.635]],base)
	await touch("photo_camera")
	assert(u.game==g.studio.camera)
	await skip(82)
	tap(KEY_F)
	await skip(71)
	key(KEY_D)
	await skip(14)
	key(KEY_D,false)
	await skip(90)
	tap(KEY_SPACE)
	for i in 104:
		if not u.game:break
		await physics_frame
	assert(not u.game)
	await read_lines()
	assert(g.read.photo_roll.size()==1 and g.read.photo_roll[0].pose[0])
	await path_to([[.04,2.873],[2.664,2.627],[4.41,1.914],[4.41,.301],[2.461,.311],[2.464,-1.724],[3.112,-2.625],[3.878,-2.611]],base)
	await touch("photo_tray")
	var lab=g.studio.wet
	assert(u.game==lab)
	await skip(93)
	tap(KEY_SPACE)
	for t in 818:
		if lab.visible():break
		await physics_frame
	assert(lab.visible())
	await skip(112)
	tap(KEY_E)
	await read_lines()
	assert(g.read.photo_keep==0)
	await path_to([[4.116,-2.411]],base)
	await touch("photo_clip")
	await reply(0)
	assert(g.read.photo_for=="door")

func sample():
	await portrait()
	var base=g.studio.P
	await path_to([[2.456,-1.657],[2.47,.309],[4.405,.306],[4.402,1.789],[2.068,2.441],[.413,2.661],[-1.957,2.935]],base)
	await touch("studio")
	assert(g.phase=="peachyard")

func two_spoons():
	var base=g.peach.P
	await path_to([[-.129,3.336],[-.39,-2.677]],base)
	await touch("peach_curtain")
	await path_to([[-1.862,-2.564]],base)
	await touch("peach_album")
	await reply(1)
	assert(g.read.peach_name=="mum" and g.read.peach_photo)
	await path_to([[-2.66,-2.667]],base)
	await touch("peach_mug")
	await path_to([[-.702,-1.888],[-.59,.531],[1.424,1.034]],base)
	await touch("peach_bowls")
	await skip(104)
	tap(KEY_SPACE)
	await skip(56)
	tap(KEY_UP)
	await skip(57)
	tap(KEY_SPACE)
	await skip(84)
	tap(KEY_E)
	await read_lines()
	assert(g.read.peach_served=="apron")
	await path_to([[-.423,.584],[-.313,-1.371]],base)
	await touch("peach_jar")
	await path_to([[-.54,.524],[-.494,3.293]],base)
	await touch("peachyard")
	assert(g.read.peach_jar and family.tail and family.invitation()=="dorm")

func upstairs():
	await skip(175)
	tap(KEY_ENTER)
	await after("dorm")
	g.set_process_input(false)
	await read_lines()
	var x=g.dorm.HERE.x
	await path_to([[712.802-x,.073]],Vector3(x,0.,0.))
	await touch("jar_light")
	assert(u.game==g.dorm.water)
	await skip(102)
	for j in 3:
		tap(KEY_TAB)
		await skip(84)
		tap(KEY_SPACE)
		await skip(154)
	await skip(58)
	tap(KEY_E)
	await read_lines()
	assert(g.read.jar_seen=="whale" and g.read.jar_mask==7)
	await skip(82)
	tap(KEY_J)
	await skip(117)
	tap(KEY_F)
	await skip(200)
	assert(family.letters and family.sketch.current_leaf()=="lamp")

func visit_yard():
	await read_lines()
	await sample()
	await two_spoons()
	await upstairs()
	print("STUDIO_MOVIE_PASS ",g.read.peach_name," ",g.read.jar_seen)
