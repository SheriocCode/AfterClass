extends RefCounted
func shot(g,name):
	for i in 6: await RenderingServer.frame_post_draw
	g.get_viewport().get_texture().get_image().save_png("res://.test/"+name+".png")
func run(g):
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.test"))
	g.ui.resume_label=""
	await shot(g,"title")
	g.ui.title=false
	g.ui.dot=false
	await shot(g,"station")
	await campaign(g,[["bus",97.53,.37],["notice",104.2,-3.48],["newmate",-1.22,-.42],["duty",1.23,3.91],["rank",-1.22,-3.28],["findname",-1.22,-.42],["ride",99.49,-.17],["snack",103,.18]])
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
	for item in [["girl", -1.23,-.35],["book",-1.19,-.35],["drawer",-1.27,-.35],["orange",-3.47,1.14],["podium",-1.3,-3.44],["door",3.18,-3.68],["window",5.35,.2],["four",5.21,9.1],["five",5.2,17.4],["home",5.2,19.46],["receipt",60,-8.82],["return",5.59,-3.67],["tin",-1.23,-.35],["peel",-3.46,1.14],["exit",3.12,-3.68],["father",30.52,-2.14],["gate",30,-5.61],["monday",-1.23,-.42]]:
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
			g.ui.dot=false
			await shot(g,"yard")
			for stop in [["roll",-1.56],["rewind",3.23]]:
				g.ui.dot=true
				if stop[0]=="rewind":
					g.place(Vector3(60,0,-1.56),Vector3(60,1.5,4.17))
					await settle(g)
					await settle(g)
					await shot(g,"names")
				g.place(Vector3(60,0,stop[1]),g.spots[stop[0]][0])
				g.update_target()
				assert(g.active==stop[0])
				await shot(g,stop[0])
				g.use()
				while g.ui.caption!="":
					if g.ui.caption.begins_with("放学后"):
						await settle(g)
						await shot(g,"exam")
					g.use()
			g.ui.dot=false
			g.place(Vector3(60,0,3.22),Vector3(60,4.15,-14.72))
			await shot(g,"aisle")
			g.ui.dot=true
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
			if g.ui.caption=="" or g.ui.final: break
			if g.ui.caption.contains("玻璃。给你安"):
				await settle(g)
				await shot(g,"frost")
			if id=="monday" and i==0: await settle(g)
			if g.ui.options.size() and id=="receipt": await shot(g,"choice")
			if id=="return" and i==2:
				g.place(Vector3(3.24,0,-1.34),Vector3(3.65,1.23,-2.92))
				await shot(g,"stand")
				g.hold_view(Vector3(5.98,0,-3.48),Vector3(4.14,1.45,-3.78))
			if id=="father" and i==6: await shot(g,"recall")
			if id=="father" and g.dad.offering and g.ui.who=="周远":
				await settle(g)
				await shot(g,"warm")
			if i==0 or (i==1 and id in ["book","return"]): await shot(g,id)
			g.use()
	await campaign(g,[["camera",103.47,3.43],["goodbye",102.09,.71],["lastdesk",147.54,-1.08],["lastglass",146.47,1.79]])
	print("STORY_OK ",g.phase)
	assert(g.ui.final and g.truth)
	await shot(g,"end")
	await g.shutdown()

func settle(g):
	for i in 55: await g.get_tree().process_frame

func campaign(g,items):
	for item in items:
		var id=item[0]
		print("CHAPTER ",id," / ",g.phase)
		assert(g.phase==id)
		g.ui.dot=false
		if id=="ride": g.place(Vector3(100.87,0,1.95),Vector3(100.06,1.14,-1.32))
		if id=="findname": g.place(Vector3(-1.22,0,-3.28),Vector3(.1,1.13,1.27))
		g.ui.date_time=0.
		await shot(g,id+"_view")
		g.place(Vector3(item[1],0,item[2]),g.spots[id][0])
		g.update_target()
		assert(g.active==id)
		g.use()
		for i in 50:
			while g.locked: await g.get_tree().process_frame
			if g.mist.open:
				await shot(g,"trace")
				g.mist.leave()
				continue
			if g.ui.caption=="" or g.ui.final: break
			if i==0 or (id=="rank" and i==3): await shot(g,id+str(i))
			if id=="lastdesk" and i==3:
				await settle(g)
				await shot(g,"ticket")
			if id=="snack" and g.ui.options.size()>0: g.ui.picked=1
			g.use()
		g.ui.dot=true
