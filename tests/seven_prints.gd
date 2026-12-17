extends "res://tests/spring.gd"
# One blue exercise book, written in seven sittings. Make a second draft,
# leave, return, and take the first photo a second time with the wrong beat.
const Subjects=Cold.Story.THINGS
const Sleeve=Cold.Reply
var captured={}
var answered=[]

func malformed():
	var just={"tile_elbow":true,"pipe_kept":"bird","pipe_taps":[[5,0]]}
	assert(Cold.valid(just))
	var old={"pipe_kept":"cat","pipe_taps":[[2,0]]}
	for bad in [null,1,{},[1],[old,old],[just],[{"pipe_kept":"bird","pipe_taps":[]}],
			[old.merged({"pipe_print":1})],[old.merged({"pipe_later":"loft_roof"})],
			[old.merged({"pipe_earlier":[]})],[old.merged({"pipe_kept":"unknown"},true)]]:
		assert(not Cold.valid(just.merged({"pipe_earlier":bad})))
	for wrong in [null,1,"",{},{"look":Vector2(.1,INF),"hits":[]},{"look":Vector2.ZERO,"hits":[1]}]:
		assert(not Cold.valid(just.merged({"pipe_draft":wrong})))
	var good=just.merged({"pipe_earlier":[old],"pipe_draft":{"look":Vector2(.2,1.),"hits":[]}})
	assert(Cold.valid(good))
	old.pipe_later="loft_roof"
	assert(not Cold.valid(good) and Cold.valid(good.merged({"loft_roof":true})))

func at_stove():
	await stand()
	await start()
	var pipe=g.pantry.spring
	assert(pipe.land.root.visible and pipe.land.marks.size()==7)
	return pipe

func compose(i,how_many):
	var pipe=await at_stove()
	for n in range(i+1):tap(KEY_TAB)
	await skip(62)
	assert(pipe.land.nearest(pipe.aim_at)==i,Subjects[i])
	for j in how_many:
		tap(KEY_SPACE)
		await skip(8+j)

func verify_all(r):
	assert(Cold.valid(r))
	assert(Sleeve.shots(r).size()==captured.size())
	for name in captured:
		var shot=Sleeve.find_shot(r,name)
		assert(not shot.is_empty())
		assert(shot.pipe_taps==captured[name][0])
		assert(shot.has("pipe_later")==(name in answered))
		if hardware:assert(shot.pipe_print==captured[name][1])

func take(i,again=false):
	tap(KEY_E)
	await skip(29)
	await talk()
	await skip(5)
	var name=Subjects[i]
	assert(not g.read.has("pipe_draft") and g.read.pipe_kept==name)
	if not again:
		assert(name not in captured)
		captured[name]=[g.read.pipe_taps.duplicate(true),g.read.get("pipe_print",PackedByteArray()).duplicate()]
		if hardware:
			assert(captured[name][1].size()==3*Cold.SIZE*Cold.SIZE)
			for old in captured:
				if old!=name:assert(captured[old][1]!=captured[name][1],"Repeated photo from "+str(old))
	verify_all(g.read)
	verify_all(g.saves.read_page("apricot").read)
	assert(not g.saves.recovered)

func page(name):
	var book=family.sketch
	assert(book.pictures.size()==7 and book.subject()==name)
	assert(book.leaves[book.page].sub==Cold.TITLES[Subjects.find(name)])
	if hardware:assert(book.remembered and book.remembered.get_image().get_data()==captured[name][1])
	assert(family.invitation()==("" if name in answered else "halfstorey"))

func departure(pair):
	var door=g.loft.P+Vector3(1.396,.0,9.39)
	g.place(door,g.spots.halfstorey[0])
	await skip(6)
	aim("halfstorey",door)
	tap(KEY_E)
	var lines=[]
	for n in 26:
		if u.options:break
		lines.append(u.caption)
		tap(KEY_E)
	assert(u.options.size()==2 and "你左边，我右边。咱俩把车把分了。" in lines and "车给我。你也没戴手套。" not in lines)
	tap(KEY_2 if pair else KEY_1)
	var glove=false
	for n in 27:
		if paused:break
		lines.append(u.caption)
		if g.loft.land.wearing==1 and not glove:
			await skip(64)
			assert(g.girl.visible and not g.loft.land.waving.is_empty())
			if g.girl.rig:
				var model=g.loft.land.parts.MendedRight
				assert(model.visible and model.global_position.y>1.51 and model.global_position.distance_to(g.girl.global_position)<2.)
			assert(g.loft.land.parts.PatchLeft.visible and not g.loft.land.parts.PatchRight.visible)
			await snap("jan_wave")
			glove=true
		tap(KEY_E)
	assert(paused and family.tail and family.letters and glove!=pair)
	assert(not g.focusing and not g.loft.land.wearing and not g.loft.land.parts.PatchLeft.visible)
	assert(not g.loft.land.parts.MendedRight.visible and g.loft.land.waving.is_empty())
	assert(g.saves.read_page("halfstorey").read.loft_exit==("pair" if pair else "alone"))
	if pair:assert(lines.has("第二回有人上楼，她才把手套摘下来，给我垫在手底下。"))
	verify_all(g.read)
	tap(KEY_F)

func test():
	malformed()
	root.size=Vector2i(1280,720)
	spawn()
	g.last_bus.install(g)
	await frames()
	await jump(4)
	await compose(0,2)
	await take(0)
	await compose(1,3)
	var angle=g.pantry.spring.aim_at
	tap(KEY_X)
	await talk()
	assert(g.read.pipe_draft.look==angle and g.read.pipe_draft.hits.size()==3)
	verify_all(g.read)
	await jump(7)
	tap(KEY_J)
	tap(KEY_H)
	assert(family.corners[family.fold].id=="coldtube" and family.where()=="apricot")
	tap(KEY_E)
	await after("apricot")
	assert(u.pocket.pin.tag=="tile_elbow")
	var next=await at_stove()
	assert(next.aim_at==angle and next.hits.size()==3)
	await take(1)
	for i in range(2,7):
		await compose(i,i%4)
		await take(i)
	await compose(0,4)
	await take(0,true)
	var book=family.sketch
	tap(KEY_J)
	tap(KEY_F)
	page("cuff")
	tap(KEY_TAB)
	page("wind")
	var shift=InputEventKey.new()
	shift.shift_pressed=true
	shift.keycode=KEY_TAB
	shift.pressed=true
	g._input(shift)
	page("cuff")
	var idx=book.pictures.keys().find("kite")
	mouse(book.fit(u)*book.strip_hit(idx).get_center())
	page("kite")
	tap(KEY_C)
	assert(book.pictures.is_empty() and not book.remembered and family.invitation()=="")
	tap(KEY_C)
	page("kite")
	tap(KEY_Z)
	await frames(5)
	tap(KEY_X)
	await snap("jan_roll")
	if hardware:
		# The clickable film strip must also be on screen.
		var sheet=root.get_texture().get_image()
		for i in 7:
			var dark=0
			for col in [-25.,25.]:
				for row in [-15.,-9.,9.,15.]:
					var edge=book.fit(u)*(book.strip_hit(i).get_center()+Vector2(col,row))
					edge*=Vector2(sheet.get_size())/u.size
					assert(Rect2(Vector2.ZERO,Vector2(sheet.get_size())).has_point(edge))
					if sheet.get_pixelv(Vector2i(edge)).v<.58:dark+=1
			assert(dark>=4,"Missing contact strip at photo "+str(i))
	tap(KEY_ENTER)
	await after("halfstorey")
	await talk()
	assert(u.pocket.pin.tag=="loft_strip" and g.read.pipe_kept=="cuff")
	# First ignore the invitation and go to the roof instead.
	for name in ["cat","kite","wind","wheel","basin","bird","cuff"]:
		var id=Sleeve.WHERE[name][0]
		assert(id in g.offered())
		g.place(g.loft.P+WINTER[name],g.spots[id][0])
		await skip(6)
		aim(id,g.player.position)
		tap(KEY_E)
		await talk()
		await skip(5)
		answered.append(name)
		verify_all(g.read)
		verify_all(g.saves.read_page("halfstorey").read)
		assert(not g.saves.recovered and not g.focusing)
		if name=="cat":assert(u.pocket.pin.get("tag")=="loft_strip")
		tap(KEY_J)
		tap(KEY_F)
		book=family.sketch
		page(name)
		assert(book.leaves[book.page].rows.back()==Sleeve.WHERE[name][3])
		if name=="cat":
			mouse(book.fit(u)*book.strip_hit(book.pictures.keys().find("kite")).get_center())
			page("kite")
			tap(KEY_ENTER)
			await skip(6)
			assert(not paused and u.pocket.pin.tag=="loft_strip")
		else:
			if name=="cuff":await snap("jan_roll_done")
			tap(KEY_J)
			tap(KEY_J)
		assert(not paused)
	await jump(4)
	await compose(2,1)
	await take(2,true)
	await jump(10)
	await talk()
	verify_all(g.read)
	assert(g.loft.land.parts.FlyingChen.visible and g.loft.land.parts.NewMark1.visible)
	assert(not g.loft.land.parts.PocketGlove.visible and not g.loft.land.parts.SummerTicket.visible)
	await departure(false)
	await jump(10)
	await talk()
	await departure(true)
	print("SEVEN_PRINTS_PASS ",captured.size()," photos ",answered.size()," replies hardware=",hardware)
	await g.shutdown()
