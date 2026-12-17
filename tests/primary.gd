extends "res://tests/byway.gd"
# The chosen main bookmark stays available in both covers, including a
# title departure where the first SceneTree has already been released.
var checks={}

func write_page(id,read,age):
	var data=g.saves.snapshot(g)
	data.id=id
	data.read=read
	data.time-=age
	g.saves.write_data(g,data)
	var path=g.saves.prefix+id+".dat"
	assert(FileAccess.file_exists(path))
	checks[path]=FileAccess.get_sha256(path)

func clean():
	for path in checks:
		assert(FileAccess.get_sha256(path)==checks[path] and not FileAccess.file_exists(path+".bak"))

func map_buttons():
	var sheet=family.sketch
	var basis=sheet.fit(u)
	assert(family.opened and not family.letters and family.primary.bean_call=="mum")
	assert(not family.EXTRA.intersects(family.COVER) and not family.EXTRA.intersects(family.PAGE))
	mouse(basis*family.COVER.get_center())
	assert(family.cover==1 and not family.letters)
	mouse(basis*family.EXTRA.get_center())
	assert(family.viewing and family.letters and sheet.current_leaf()=="dawn")
	assert(sheet.source.bean_call=="mum" and not family.memory.has("bean_call"))
	await snap("primary_page")
	mouse(basis*family.STUB.get_center())
	assert(not family.viewing and family.letters and sheet.current_leaf()=="empty")
	tap(KEY_F)
	mouse(basis*family.PAGE.get_center())
	assert(not family.viewing and family.letters and family.cover==1)
	tap(KEY_F)
	mouse(basis*family.COVER.get_center())
	assert(family.cover==0 and not family.letters)
	clean()

func test():
	spawn()
	g.last_bus.install(g)
	await frames(9)
	assert(g.saves.prefix==PREFIX and not g.ui.side_trip)
	write_page("longstreet",{"bean_lesson":true,"bean_call":"mum"},0.)
	write_page("beanmorning",{"bean_call":"name","bean_towel":true},86400.)
	write_page("bus",{},172800.)
	g.preview_save=false
	g.saves.scan(g,false)
	assert(g.saves.pages.size()==3 and g.saves.pages[0].id=="longstreet")
	tap(KEY_J)
	for s in ([Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)] if hardware else [root.size]):
		if hardware:root.size=s
		await frames(5)
		await snap("primary_"+str(s.x))
		await map_buttons()
	tap(KEY_J)
	tap(KEY_RIGHT)
	assert(u.title and g.saves.pages[g.saves.index].id=="beanmorning")
	tap(KEY_J)
	tap(KEY_B)
	assert(family.viewing and family.sketch.source.bean_call=="name" and family.chosen=="beanmorning")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	tap(KEY_RIGHT)
	tap(KEY_J)
	tap(KEY_B)
	assert(not family.viewing and not family.letters and family.primary.is_empty())
	tap(KEY_J)
	tap(KEY_LEFT)
	await jump(7)
	assert(not g.origin and family.chosen=="beanmorning")
	for n in 2:
		tap(KEY_J)
		tap(KEY_B)
		assert(family.viewing and family.sketch.source.bean_call=="name" and not g.read.has("bean_call"))
		tap(KEY_F)
		if not n:
			tap(KEY_C)
			tap(KEY_8)
			tap(KEY_E)
			await frames(9)
			bind_scene()
			assert(family.active and not family.opened and g.saves.prefix==PREFIX+"bei_red_")
			assert(family.chosen=="beanmorning" and not g.origin)
		else:tap(KEY_ESCAPE)
		clean()
	print("PRIMARY_PASS three pages, two books")
	await g.shutdown()
