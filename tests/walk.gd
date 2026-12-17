extends RefCounted
func shot(g,name):
	for i in 6: await RenderingServer.frame_post_draw
	g.get_viewport().get_texture().get_image().save_png("res://.test/"+name+".png")
func run(g):
	# This camera walk takes its own input. A desktop mouse event between
	# the frame capture and use() must not change its target.
	g.set_process_input(false)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.test"))
	if not g.saves.pages.is_empty(): await shot(g,"resume")
	g.ui.resume_label=""
	await shot(g,"title")
	g.ui.album=true
	await shot(g,"album")
	g.ui.album=false
	g.ui.title=false
	g.ui.dot=false
	await shot(g,"carriage")
	await campaign(g,[["stop",101.478,3.76],["alight",101.183,3.794]])
	g.place(Vector3(99.65,0,.69),Vector3(101.12,1.538,3.63))
	g.ui.dot=false
	await shot(g,"route7")
	g.place(Vector3(100.653,0,1.35),g.spots.bus[0])
	await shot(g,"station")
	await campaign(g,[["bus",97.53,.37],["notice",104.2,-3.48],["newmate",-1.22,-.42],["looseleaf",-1.194,-.411],["blink",-.72,-3.08],["duty",1.23,3.91],["erase",1.18,-3.13],["soda",314.106,4.447],["caps",309.72,-.446],["terminal",3002.278,2.236],["send_17",3000.416,-3.633],["proof",-1.182,-.437],["griddle",674.27,-4.066],["hairpin",673.884,-.873],["breakfast",688.27,-1.256],["rank",-1.22,-3.28],["findname",-1.22,-.42],["slip",258.79,-.42],["extension",262.106,-.462],["ride",99.49,-.17],["palace",217.15,-23.917],["paper",224.837,-29.367],["study",220.023,-31.276],["racks",222.928,-23.791],["dub",1900.,-.14],["dub_gate",1900.31,2.198],["snack",103,.18]])
	await shot(g,"sun")
	g.place(Vector3(-1.396,0,-.428),Vector3(-2.125,1.091,.524))
	g.girl.speaking=true
	g.eye.fov=49.
	for i in 28: await RenderingServer.frame_post_draw
	await shot(g,"model")
	if "--poses" in OS.get_cmdline_user_args():
		g.girl.speaking=false
		g.place(Vector3(-2.04,0,-.60),Vector3(-2.1,1.005,.405))
		g.eye.fov=51.
		await settle(g)
		await shot(g,"desk")
		g.room.book.hide()
		g.girl.hold_item=""
		g.girl.stand(true)
		g.girl.position=Vector3(3.64,0,-2.92)
		g.girl.rotation.y=1.6
		g.girl.following=false
		g.place(Vector3(5.39,0,-3.36),Vector3(3.64,.91,-2.92))
		g.eye.fov=62.
		await settle(g)
		await shot(g,"doorway")
		g.dusk()
		g.girl.stand(false)
		g.girl.position=Vector3(-2.1,0,.575)
		g.girl.rotation.y=PI
		g.girl.following=true
		g.girl.hold_item="tin"
		g.room.tin.show()
		g.phase="tin"
		g.play_lines("tin")
		await settle(g)
		await shot(g,"handoff")
		g.use()
		await settle(g)
		await shot(g,"received")
		await g.shutdown()
		return
	g.girl.speaking=false
	g.place(Vector3(-1.64,0,-.21),Vector3(-2.113,1.116,.48))
	g.eye.fov=39.
	g.girl.speaking=true
	for i in 24: await RenderingServer.frame_post_draw
	await shot(g,"portrait")
	g.girl.speaking=false
	g.eye.fov=66
	if "--model" in OS.get_cmdline_user_args():
		await g.shutdown()
		return
	g.place(Vector3(2.06,0,-3.81),Vector3(-1.9,1.27,1.15))
	await shot(g,"back")
	g.ui.dot=true
	for item in [["girl", -1.23,-.35],["book",-1.19,-.35],["drawer",-1.27,-.35],["orange",-3.47,1.14],["podium",-1.3,-3.44],["door",3.18,-3.68],["window",5.35,.2],["four",5.21,9.1],["five",5.2,17.4],["home",5.2,19.46],["receipt",60,-8.82],["return",5.59,-3.67],["tin",-1.23,-.35],["peel",-3.46,1.14],["exit",3.12,-3.68],["father",30.588,2.213],["saddle",30.635,-1.191],["gate",30,-5.61],["monday",-1.23,-.42]]:
		var id=item[0]
		if id=="monday":
			await shot(g,"empty")
		if id=="four":
			g.place(Vector3(5.45,0,.45),Vector3(5.09,1.45,18.))
			g.ui.dot=false
			await shot(g,"hall")
			g.ui.dot=true
		if id=="five":
			g.place(Vector3(5.2,0,9.12),Vector3(6.65,1.919,10.12))
			g.ambience(.016)
			g.place(Vector3(4.57,0,8.83),Vector3(6.65,1.906,10.09))
			g.ui.dot=false
			await shot(g,"paint")
			g.ui.dot=true
		if id=="receipt":
			await playground(g)
			assert(g.phase=="roll" and g.ui.caption=="" and not g.locked)
			g.ui.dot=false
			await shot(g,"yard")
			for stop in [["roll",-1.56],["rewind",3.23]]:
				g.ui.dot=true
				if stop[0]=="rewind":
					g.place(Vector3(60,0,-1.56),Vector3(60,1.5,4.17))
					await settle(g)
					await settle(g)
					await shot(g,"names")
				var stance=Vector3(60,0,stop[1])
				var target=stop[0]
				g.place(stance,g.spots[target][0])
				g.update_target()
				await shot(g,target)
				g.place(stance,g.spots[target][0])
				g.update_target()
				print("YARD_CAMERA ",target," ",g.phase," ",g.active," ",g.offered())
				assert(g.active==target,"Cannot face "+target+" during "+g.phase)
				g.use()
				if g.touch.mode=="tape":
					g.touch.turn(g,.473)
					await shot(g,"original")
					g.touch.input(g,null,KEY_E)
					while g.touch.mode!="": await g.get_tree().physics_frame
				while g.locked or g.ui.caption!="":
					if g.locked:
						await g.get_tree().physics_frame
						continue
					if g.ui.caption.begins_with("放学后"):
						await settle(g)
						await shot(g,"exam")
					g.use()
				assert(g.phase=="receipt" and (g.heard if target=="rewind" else g.room.called))
			g.ui.dot=false
			g.place(Vector3(60,0,3.22),Vector3(60,4.15,-14.72))
			await shot(g,"aisle")
			g.ui.dot=true
		if id in ["saddle","gate"]:
			g.place(Vector3(item[1],0,item[2]),g.spots[id][0])
			for n in 360:
				await g.get_tree().physics_frame
				if n==121 and id=="saddle":
					var restore=g.player.position
					g.place(Vector3(30.178,0,.841),Vector3(31.254,1.101,-1.066))
					await shot(g,"footsteps")
					g.place(restore,g.spots[id][0])
				if g.snow.stopped:break
			assert(g.snow.stopped)
		if id=="father":
			g.ui.dot=false
			await shot(g,"snow")
			g.ui.dot=true
		g.place(Vector3(item[1],0,item[2]),g.spots[id][0])
		g.update_target()
		print(id," : ",g.phase," / ",g.active)
		assert(g.active==id)
		g.use()
		for i in 60:
			while g.locked: await g.get_tree().process_frame
			if g.mist.open:
				await shot(g,id+"_mist")
				g.mist.leave()
				continue
			if (g.ui.caption=="" and not g.snow.tying) or g.ui.final: break
			if g.ui.caption.contains("玻璃。给你安"):
				await settle(g)
				await shot(g,"frost")
			if g.snow.tying:
				g.snow.pull=.762
				await shot(g,"tuck")
				g.snow.input(null,KEY_E)
				while g.snow.tying:await g.get_tree().physics_frame
				await shot(g,"pad")
				continue
			if id=="monday" and i==0: await settle(g)
			if g.ui.options.size() and id=="door":g.ui.picked=1
			if g.ui.options.size() and id=="receipt": await shot(g,"choice")
			if id=="return" and i==2:
				g.place(Vector3(3.24,0,-1.34),Vector3(3.65,1.23,-2.92))
				await shot(g,"stand")
				g.hold_view(Vector3(5.98,0,-3.48),Vector3(4.14,1.45,-3.78))
			if id=="father" and i==6: await shot(g,"recall")
			if id=="father" and g.dad.offering and g.ui.who=="远然":
				await settle(g)
				await shot(g,"warm")
			if id=="book" and i in [0,1,4]: await shot(g,"page"+str(g.notebook.current))
			if i==0 or (i==1 and id in ["book","return"]): await shot(g,id)
			g.use()
	await campaign(g,[["northyard",2302.214,-3.863],["snowcut",2299.527,1.087],["nightline",2300.741,-.945],["firelight",2302.219,-.973],["yardmeal",2302.16,-3.977],["midnight",2299.46,1.182],["exhibit",1.213,3.941],["stapler",1.224,-3.08],["take_watch",2601.82,-1.622],["watchdesk",3400.08,.537],["noontable",2601.82,-1.622],["village",1709.19,-5.354],["apricot",1709.517,-14.612],["hill",1714.763,-42.047],["oldfair",4420.61,-19.58],["longstreet",3810.73,4.826],["backhill",4070.996,-6.734],["homebus",1708.96,14.64],["studio",6788.02,2.948],["peachyard",7039.471,3.156],["dorm",712.,2.392],["moonoven",6323.32,3.401],["halfstorey",5771.396,9.389],["stand",1248.655,3.73],["bags",580.,-9.11],["swipe",579.423,9.324],["walkout",579.42,9.361],["camera",103.47,3.43],["goodbye",102.09,.71],["blackrag",2100.067,-3.377],["rain_join",2101.854,-3.579],["eaves",3300.231,2.229],["sendoff",3603.026,-1.741],["lastdesk",147.54,-1.08],["lastglass",146.47,1.79],["reopen",2598.248,-.961]])
	assert(g.ui.final and g.truth and g.phase=="reopen")
	assert(g.read.get("rain_reply")=="meet")
	print("STORY_OK ",g.phase," ",g.read.rain_reply)
	await shot(g,"end")
	await g.shutdown()

func settle(g):
	for i in 55: await g.get_tree().process_frame

func playground(g):
	await campaign(g,[["player",309.683,-.476]])
	g.park.swap(g,1)
	g.place(Vector3(307.615,0,-4.243),g.spots.satchel[0]+Vector3(0,.617,0))
	await shot(g,"side_b")
	await campaign(g,[["satchel",307.132,-6.614]])
	g.place(Vector3(306.652,0,-7.368),g.spots.answer[0])
	g.park.swap(g,0)
	await shot(g,"side_a")
	await campaign(g,[["answer",306.661,-7.414]])
func paper_and_cap(g):
	var v=g.ui.game
	if v==g.town.ride:
		v.input(g,null,KEY_F,false)
		for j in 343:await g.get_tree().physics_frame
		await shot(g,"soap")
		v.input(g,null,KEY_X,false)
		assert(not g.ui.game and g.read.town_breeze=="pair")
		return
	if v==g.supper.window:
		await shot(g,"from_bus" if not v.sailing else "on_our_way")
		if not v.sailing:v.input(g,null,KEY_F,false)
		for i in 263:
			if not g.ui.game:break
			await g.get_tree().physics_frame
		assert(not g.ui.game)
		return
	if v==g.magazine.game:
		await shot(g,"cat_begin")
		for i in 12:
			if v.rules.prize()>=0:break
			v.input(g,null,KEY_H,false)
			v.input(g,null,KEY_SPACE,false)
			for j in 540:
				if v.writing<0 and (v.rules.prize()>=0 or not v.rules.turn):break
				await g.get_tree().physics_frame
		assert(v.rules.prize()>=0)
		await shot(g,"cat_signed")
		v.input(g,null,KEY_E,false)
		return
	if v==g.station:
		for i in 140:
			if not g.ui.game:break
			if i==36:await shot(g,"driving_away")
			await g.get_tree().physics_frame
		assert(not g.ui.game)
		return
	if v==g.drizzle.game:
		v.input(g,null,KEY_E,false)
		for frame in 1422:
			if not g.ui.game:break
			if frame==147:await shot(g,"sharing")
			if frame==716:await shot(g,"names_rain")
			await g.get_tree().physics_frame
		assert(not g.ui.game)
		return
	if v==g.clocks.game:
		v.input(g,null,KEY_F,false)
		for j in 116:await g.get_tree().physics_frame
		await shot(g,"watch_pair")
		for j in 131:
			if v.dial:break
			await g.get_tree().physics_frame
		assert(v.dial)
		v.input(g,null,KEY_RIGHT,false)
		await shot(g,"watch_together")
		v.input(g,null,KEY_E,false)
		return
	if v==g.lab.sample:
		v.input(g,null,KEY_DOWN,false)
		v.input(g,null,KEY_DOWN,false)
		await shot(g,"form_rows")
		v.input(g,null,KEY_E,false)
		return
	if v==g.lab.game:
		for d in v.Way.solve(v.page,v.p):v.input(g,null,v.KEYS[d][0],false)
		await settle(g)
		await shot(g,"keycaps")
		v.input(g,null,KEY_E,false)
		for d in v.Way.solve(v.page,v.p,true):v.input(g,null,v.KEYS[d][0],false)
		v.input(g,null,KEY_E,false)
		return
	if v==g.eve.scissors:
		v.input(g,null,KEY_F,false)
		for i in 28:await g.get_tree().physics_frame
		await shot(g,"red_paper")
		v.input(g,null,KEY_E,false)
		return
	if v==g.june.duster:
		await shot(g,"wishes")
		v.input(g,null,KEY_E,false)
		while not v.help.is_empty():await g.get_tree().physics_frame
		await shot(g,"chalk_under")
		v.input(g,null,KEY_E,false)
		return
	if v==g.booth.keys:
		v.input(g,null,KEY_TAB,false)
		await shot(g,"two_hands")
		v.input(g,null,KEY_E,false)
		return
	if v==g.north.games:
		if v.mode=="edit":
			while g.north.film.stage!="edit":await g.get_tree().physics_frame
			await shot(g,"hill_film")
			v.input(g,null,KEY_E,false)
		while g.ui.game:await g.get_tree().physics_frame
		return
	if v==g.morning:
		for i in 2:
			v.input(g,null,KEY_SPACE,false)
			await shot(g,"clue"+str(i))
			v.input(g,null,KEY_SPACE,false)
			v.input(g,null,KEY_E,false)
			while v.mode!="answer": await g.get_tree().physics_frame
		v.input(g,null,KEY_3,false)
		for i in 93:await g.get_tree().physics_frame
		await shot(g,"loop_sheet")
		v.input(g,null,KEY_E,false)
		await shot(g,"cleared")
	elif v==g.park.lids and v.mode=="knock":
		v.input(g,null,KEY_SPACE,false)
		assert(v.knocks==1 and v.mode=="knock")
		await shot(g,"child_reply")
		v.input(g,null,KEY_E,false)
		assert(v.mode=="arrived")
		print("YARD_ANSWER_OK ",v.knocks)
	elif v==g.night:
		v.input(g,null,KEY_E,false)
		for j in 10:await g.get_tree().physics_frame
		await shot(g,"calling")
	else:
		await shot(g,"game")
		v.input(g,null,KEY_E,false)
	for j in 560:
		if not g.ui.game:return
		await g.get_tree().physics_frame
	assert(not g.ui.game,"Unfinished action in "+g.phase+" at "+v.get_script().resource_path)

func campaign(g,items):
	for item in items:
		var id=item[0]
		print("CHAPTER ",id," / ",g.phase)
		assert(g.phase==id or (id=="rain_join" and g.phase=="raincheck") or (id=="take_watch" and g.phase=="noontable") or g.phase=="breakfast" and id in ["griddle","hairpin"])
		if id=="lastdesk":
			g.afterphoto.begin(g)
			await shot(g,"class_feed")
			g.afterphoto.expose(g)
			while g.afterphoto.pushing:await g.get_tree().process_frame
			assert(g.afterphoto.frozen)
			g.afterphoto.finish(g,0)
			if DisplayServer.get_name()!="headless":assert(g.read.recent_pixels.size()==529200)
		g.ui.dot=false
		if id=="ride": g.place(Vector3(100.87,0,1.95),Vector3(100.06,1.14,-1.32))
		if id=="findname": g.place(Vector3(-1.22,0,-3.28),Vector3(.1,1.13,1.27))
		g.ui.date_time=0.
		await shot(g,id+"_view")
		g.place(Vector3(item[1],.554 if id in ["stop","alight"] else (9.9 if id=="hill" else 2.7 if id=="oldfair" else g.pe.Ground.TOP if id=="stand" else 0.),item[2]),g.spots[id][0])
		g.update_target()
		assert(g.active==id)
		g.use()
		for i in 50:
			while g.locked: await g.get_tree().process_frame
			if g.ui.game:
				await paper_and_cap(g)
				continue
			if g.report.dialing:
				g.report.controls(g,null,KEY_0,false)
				g.report.controls(g,null,KEY_3,false)
				await shot(g,"phone")
				g.report.controls(g,null,KEY_7,false)
				continue
			if g.touch.mode!="":
				g.touch.input(g,null,KEY_E)
				for n in 42: await g.get_tree().physics_frame
				await shot(g,"chalk")
				while g.touch.mode!="": await g.get_tree().physics_frame
				continue
			if g.graduation.aiming:
				await settle(g)
				await shot(g,"finding")
				g.graduation.input(g,null,KEY_E,false)
				continue
			if g.saturday.mounted:
				var sat=g.saturday
				sat.travelled=16.
				sat.pace=3.6
				sat.position_rider(g,1.)
				await shot(g,"climb" if sat.back else "bicycle")
				if sat.back:
					sat.controls(g,null,KEY_F,false)
					sat.turn=12.37
				sat.travelled=44.98
				sat.pedal(g,.02)
				continue
			if g.saturday.sketch.drawing:
				var page=g.saturday.sketch
				page.input(g,null,KEY_SPACE)
				await shot(g,"trial")
				page.input(g,null,KEY_E)
				continue
			if g.mist.open:
				await shot(g,"trace")
				g.mist.leave()
				continue
			if id=="goodbye" and not g.ui.final and g.ui.caption=="" and g.phase=="goodbye" and not g.read.has("goodbye"):
				assert(g.read.photo_timer and g.active=="goodbye")
				await shot(g,"gate_talk")
				g.use()
				continue
			if g.ui.caption=="" or g.ui.final: break
			if id=="goodbye" and i==2:
				await settle(g)
				await shot(g,"gate_copies")
			if i==0 or (id=="rank" and i==3): await shot(g,id+str(i))
			if id=="looseleaf" and i==7: await shot(g,"taller")
			if id=="exhibit" and i==2: await shot(g,"april")
			if id in ["lastglass","blackrag"] and (g.ui.caption.contains("有个蓝边碗") or g.ui.caption.contains("粉笔头扔了")):
				await settle(g)
				await shot(g,id+"_bowl")
			if id=="stapler" and i==3:
				await settle(g)
				await shot(g,"spring")
			if id=="lastdesk" and g.ui.caption.begins_with("王杰那天"):
				assert(g.read.has("class_print") and g.graduation.on_desk.visible)
				assert(g.graduation.picture.get_image().get_data()==g.read.class_print)
				await settle(g)
				await shot(g,"snapshot")
			if id=="lastdesk" and (g.ui.caption.contains("两条鱼旁边") or g.ui.caption.contains("旁边，有个很小")):
				await settle(g)
				await shot(g,"ticket")
			if id in ["snack","send_17"] and g.ui.options.size()>0: g.ui.picked=1
			g.use()
		g.ui.dot=true
