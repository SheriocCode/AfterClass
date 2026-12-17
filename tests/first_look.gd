extends SceneTree
# Run against real Godot windows. Mouse hit regions are tested in the canvas
# coordinates supplied by _input, including expanded 4:3 and ultrawide layouts.
var g
var u
var c
func _initialize():call_deferred("run")
func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	g._input(e)
func press(at):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=at
	g._input(e)
func frame(id="",n=5):
	for i in n:await RenderingServer.frame_post_draw
	if id!="":
		var pic=root.get_texture().get_image()
		assert(pic.save_png("res://.test/first_"+id+".png")==OK)
func run():
	assert(DisplayServer.get_name()!="headless")
	assert(not ProjectSettings.get_setting("application/boot_splash/show_image",true))
	var app=ProjectSettings.get_setting("application/config/icon")
	for path in [app]:
		var art=Image.new()
		assert(art.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK)
		assert(art.get_width()>=256)
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.locked=false
	g.last_bus.install(g)
	u=g.ui
	c=u.pass_card
	assert(u.title and not g.score.can_write)
	var old=root.size
	for screen in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1024,768),Vector2i(1600,1000),Vector2i(1920,816)]:
		root.size=screen
		var tag=str(screen.x)
		await frame("title"+tag,14)
		assert(root.size==screen)
		var panel=Rect2(Vector2.ZERO,u.size)
		var rows=u.press.cover_items(u)
		assert(rows==[0,2])
		assert(panel.encloses(u.press.service_row(u)))
		for j in rows:
			assert(panel.encloses(u.press.row(u,j)) and not u.press.service_row(u).intersects(u.press.row(u,j)))
		assert(not u.press.row(u,2).intersects(u.press.row(u,0)))
		press(u.press.service_row(u).get_center())
		assert(c.reverse and 8 in c.shown(u))
		press(c.zone(u,8).get_center())
		assert(c.tuner.active and u.paused)
		await frame("radio"+tag,27)
		key(KEY_ESCAPE)
		assert(u.title and not c.tuner.active and u.paused)
		assert(u.paused and c.reverse and c.position>.98 and c.note=="乘车须知")
		await frame("settings"+tag,51)
		for p in [Vector2(-247,-311),Vector2(247,-311),Vector2(-247,311),Vector2(247,311)]:assert(panel.has_point(c.hinge(u)*p))
		press(c.hinge(u)*c.setting_zone(0).get_center())
		assert(not u.film)
		key(KEY_F6)
		key(KEY_F)
		await frame("",29)
		assert(u.film and not c.reverse)
		press(c.zone(u,0).get_center())
		assert(not paused)
		press(u.press.row(u,2).get_center())
		assert(u.album)
		key(KEY_7)
		for i in range(3):key(KEY_DOWN)
		await frame("map"+tag,18)
		assert(u.atlas.branch==3)
		key(KEY_ESCAPE)
		assert(not u.album)
		key(KEY_F8)
		key(KEY_F8)
		assert(u.title and not u.paused)
		key(KEY_ESCAPE)
		assert(u.paused and c.reverse)
		key(KEY_F8)
		key(KEY_F8)
		assert(u.paused and not c.tuner.active)
		key(KEY_ESCAPE)
		assert(not u.paused)
		print("RATIO_OK ",root.size," -> ",u.size)
	root.size=old
	u.press.cursor=0
	key(KEY_DOWN)
	key(KEY_E)
	assert(u.album and u.title and paused)
	key(KEY_ESCAPE)
	key(KEY_UP)
	assert(u.press.cursor==0)
	key(KEY_E)
	assert(not u.title)
	await frame("bus",76)
	print("FIRST_LOOK_PASS 5")
	await g.shutdown()
