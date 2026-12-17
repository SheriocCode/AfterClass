extends "res://tests/spring.gd"
# The camera is borrowed for a few lines, never for the rest of the landing.
# These checks use actual taps, including impatient taps between two cuts.
var through=[]
var others=[]
var seen_chen=false

func stay(key):
	var tag=Cold.Reply.WHERE[key][0]
	var spot=g.loft.P+WINTER[key]
	g.place(spot,g.spots[tag][0])
	await skip(7)
	aim(tag,g.player.position)
	var at=g.player.transform
	var eye=g.eye.transform
	var fov=g.eye.fov
	var room=g.loft.land
	var objects=room.parts
	var moving=room.odds
	tap(KEY_E)
	var count=0
	var caught=false
	while u.caption!="":
		count+=1
		assert(count<26)
		var action=moving.scene
		if action!="" and not action in others and not action in ["call","meal","roll","rattle","growth","write"]:
			others.append(action)
			var delay={"cloth":79,"echo":23,"send":85,"taste":21,"folded":18,"join":54,"shade":132}.get(action,23)
			await skip(delay)
			if action=="folded":
				assert(not moving.middle.visible)
			if action=="surname":seen_chen=objects.FlyingChen.visible and moving.middle.visible
			if action=="shade":
				assert(not u.margin_note.is_empty() and objects.CoatButton.visible)
				var before=objects.CoatButton.position
				tap(KEY_RIGHT)
				await skip(3)
				assert(objects.CoatButton.position.distance_to(before)>.001)
				tap(KEY_LEFT)
				await skip(3)
			if action=="send":assert(absf(objects.FlyingChen.position.y-.361)<.005)
			if action=="join":assert(objects.NewMark0.visible and objects.NewMark1.visible)
			if action=="taste":assert(objects.MothersBike.visible and objects.WorkersTin.visible and objects.FirstMouthful.visible)
			if action=="cloth":assert(not objects.ButtonCloth.visible)
			await snap("jan_"+action)
		if key=="basin" and "俩小孩儿" in u.caption:
			assert(g.focusing and not objects.ButtonCloth.visible)
			await snap("jan_carp")
		if key=="cuff" and g.focusing:
			var label="worn"+str(room.wearing) if room.wearing else ("pull" if room.pulling else "pocket")
			if not label in others:
				others.append(label)
				await skip(48)
				assert(objects.PocketGlove.visible==(room.wearing==0))
				assert(objects.PatchLeft.visible==(room.wearing>0))
				assert(objects.PatchRight.visible==(room.wearing==2))
				await snap("jan_"+label)
		if g.focusing:caught=true
		tap(KEY_E)
	await skip(5)
	assert(caught and not g.focusing and g.loft.pose.is_empty() and u.margin_note=="")
	assert(at.origin.distance_to(g.player.position)<.035 and fov==g.eye.fov and eye.basis.is_equal_approx(g.eye.transform.basis))
	assert(not objects.MothersBike.visible and not objects.PatchRight.visible and not objects.CoatButton.visible)
	assert(not objects.PocketGlove.visible)
	assert(objects.FlyingChen.visible==(key=="bird"))
	assert(g.read.get("pipe_later")==tag and Cold.valid(g.read))
	through.append(key)

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.last_bus.install(g)
	await frames()
	await jump(10)
	await talk()
	g.read.tile_elbow=true
	g.read.pipe_taps=[]
	for key in WINTER:
		g.read.erase("pipe_later")
		g.read.pipe_kept=key
		g.read.north_shift=key=="wind"
		g.loft.land.odds.reset(g)
		g.loft.land.cuffs(key=="cuff")
		await stay(key)
	assert(seen_chen and through.size()==7 and others.has("shade"))
	assert(g.loft.land.odds.day.text=="07  29")
	print("LANDING_VISIT_PASS ",through.size()," ",others)
	await g.shutdown()
