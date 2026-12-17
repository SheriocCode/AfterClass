extends SceneTree
# The marks in these tests never touch player files.
const Game=preload("res://scripts/main.gd")
const Ink=preload("res://scripts/ui/map_ink.gd")
const PREFIX="user://afterclass06_test_ink_"
var g
var u
var a
var pen
var c
var photos=false
func _initialize():call_deferred("run")

func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g._input(e)

func move(p):
	var e=InputEventMouseMotion.new()
	e.position=a.takeoff(u)*p
	e.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(e)

func point(p,state=true,num=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.position=a.takeoff(u)*p
	e.button_index=num
	e.pressed=state
	g._input(e)

func tap(p,num=MOUSE_BUTTON_LEFT):
	point(p,true,num)
	point(p,false,num)

func choose(id):
	assert(id in pen.tools)
	for j in pen.tools.size():
		if pen.tools[pen.which]==id:return
		key(KEY_RIGHT)
	assert(false)

func frame(times=10,name=""):
	for j in times:await process_frame
	if photos and name!="":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)

func init(page=""):
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	a=u.atlas
	pen=a.ink
	c=a.county
	if page!="":
		g.saves.preview(g,page)
		u.side_trip=false

func run():
	photos=DisplayServer.get_name()!="headless"
	init("apricot")
	var cards=[]
	for site in c.PLACES:
		pen.marks=[["blue",[site[2]]]]
		var message=pen.on_back(c)
		assert(message==site[5].post and not cards.has(message))
		cards.append(message)
	pen.marks.clear()
	assert(cards.size()==c.PLACES.size())
	var paper=[1,2,1, 2,3,2, 0,1,3]
	g.read.eve_paper=paper.duplicate()
	g.read.eve_petals=7
	g.read.duet=[1,4,3,6,-1,7,7,1]
	g.read.pouch_borrow=true
	var sketch=preload("res://scripts/play/charcoal.gd").new()
	sketch.suggest(false)
	g.read.charcoal=sketch.pixels.save_png_to_buffer()
	g.read.west_pin=true
	var film=PackedByteArray()
	film.resize(702*468)
	g.read.west_negative=film
	if photos:
		await frame(46)
		var shot=root.get_texture().get_image()
		var dimensions=shot.get_size()
		var safe=Vector2i(Vector2(320,180)*minf(dimensions.x/320.,dimensions.y/180.)*.713)
		var photo=shot.get_region(Rect2i((dimensions-safe)/2,safe))
		photo.resize(320,180,Image.INTERPOLATE_LANCZOS)
		var raw=photo.save_webp_to_buffer(true,.74)
		g.read.north_reel={"window":[raw],"minnows":[raw]}
		g.read.north_cut="window"
		g.read.north_alone=true
		g.read.north_muted=false
		photo.convert(Image.FORMAT_RGB8)
		photo.resize(540,360)
		g.read.class_print=photo.get_data()
		photo.resize(560,315)
		g.read.recent_pixels=photo.get_data()
	g.saves.save(g)
	assert(not g.saves.read_page("apricot").is_empty())
	var start=g.player.transform
	var saved=PREFIX+"apricot.dat"
	key(KEY_G)
	assert(c.active and c.home==9 and not pen.active)
	tap(Ink.OPEN.get_center())
	assert(pen.active and "west" not in pen.tools and "Key" in pen.tools)
	assert(pen.cut==paper and pen.tune==g.read.duet)
	if photos:assert(pen.textures.size()==4)
	var total=0
	for id in pen.tools:
		if id in pen.PENCIL:continue
		choose(id)
		tap(Vector2(503,288))
		total+=1
		assert(pen.marks.size()==total)
		await frame(2)
	for j in total:key(KEY_BACKSPACE)
	assert(pen.marks.is_empty())
	choose("blue")
	key(KEY_UP)
	assert(c.place==8)
	key(KEY_ENTER)
	assert(pen.marks.size()==1 and pen.marks[0][1].size()>4)
	key(KEY_RIGHT)
	var p=Vector2(462,211)
	point(p)
	for i in 713:
		var b=i*.009
		move(p+Vector2(82*(cos(b)-1.),41.*sin(b)+sin(i*.2)))
	point(p,false)
	assert(pen.marks.size()==2 and pen.marks[-1][1].size()<=Ink.SEGMENTS)
	tap(p,MOUSE_BUTTON_RIGHT)
	assert(pen.marks.size()==1)
	tap(Ink.UNDO.get_center())
	assert(pen.marks.size()==2)
	choose("paper")
	tap(Vector2(715,145))
	assert(Ink.valid(pen.marks) and pen.marks.size()==3)
	tap(Vector2(935,214))
	assert(pen.marks.size()==3 and pen.marks[-1][1][0]==Vector2(935,214))
	tap(Ink.UNDO.get_center())
	assert(pen.marks[-1][1][0]==Vector2(715,145))
	await frame(22,"pencil_flower")
	choose("keys")
	tap(Vector2(553,560))
	choose("sketch")
	tap(Vector2(225,536))
	choose("stamp")
	tap(Vector2(495,271))
	if photos:
		choose("summer")
		tap(Vector2(884,317))
		await frame(19,"pencil_camera")
	var original=pen.marks.duplicate(true)
	for j in c.PLACES.size():
		var pt=c.PLACES[j][2]
		tap(pt)
		var fixed=pen.marks[-1][1][0]
		for spot in c.PLACES:
			var extent=Vector2(spot[0].length()*14.,18)
			var caption=Rect2(spot[2]+spot[3]-Vector2(0,9)-extent,extent*2.)
			assert(not caption.intersects(Rect2(fixed-Vector2(47,36),Vector2(94,72))),"Photo at "+c.PLACES[j][0]+" hides "+spot[0])
		assert(pen.marks[-1][1][0]!=pt and Ink.valid(pen.marks))
		key(KEY_BACKSPACE)
	assert(pen.marks==original)
	tap(Ink.FINISH.get_center())
	assert(not pen.active and u.album and g.read.map_marks==original)
	await frame(32,"pencil_kept")
	key(KEY_M)
	assert(not u.album and not paused and not pen.ready)
	assert(g.read.map_marks==original and start.is_equal_approx(g.player.transform))
	var data=g.saves.read_page("apricot")
	assert(data.read.map_marks==original)
	# The overlay must not eat the original per-page progress or leak to guests.
	var digest=FileAccess.get_sha256(saved)
	var valid=PackedVector2Array([Vector2(252,168)])
	assert(not Ink.valid([["paper",valid],["paper",valid]]) and not Ink.valid([["paper",valid+valid]]))
	for odd in [["x",valid],["red",[]],["blue",PackedVector2Array([Vector2(NAN,-1)])],["blue",PackedVector2Array([Vector2(99,1100)])],["blue",PackedVector2Array()],{"blue":valid}]:
		assert(not Ink.valid([odd]))
	var longline=[]
	for j in Ink.LIMIT:longline.append(["chalk",valid])
	assert(Ink.valid(longline) and not Ink.valid(longline+[longline[0]]))
	data.read.map_marks=longline+[longline[0]]
	var check=PREFIX+"invalid.dat"
	assert(g.saves.Record.write(check,data,false))
	assert(g.saves.read_file(check,"apricot",false,false).is_empty())
	g.free()
	await frame(2)
	init()
	g.saves.pages=[{"id":"apricot","time":1.}]
	key(KEY_G)
	key(KEY_Z)
	tap(Ink.OPEN.get_center())
	assert(u.title and not pen.active and pen.marks==original)
	key(KEY_ESCAPE)
	g.saves.resume(g)
	assert(g.read.map_marks==original and g.phase=="apricot")
	u.side_trip=true
	key(KEY_G)
	key(KEY_Z)
	key(KEY_BACKSPACE)
	key(KEY_M)
	assert(not paused and not u.album and g.read.map_marks.size()==original.size()-1)
	assert(FileAccess.get_sha256(saved)==digest)
	g.free()
	await frame(2)
	init()
	g.saves.restore_data(g,g.saves.read_page("apricot"))
	g.north.leave(g)
	g.saves.restore(g,"lastdesk")
	g.transition("end")
	await frame(67)
	assert(u.final and u.stack.pages[-2].key=="county" and u.stack.ink.marks==original)
	assert(u.stack.pages[-2].note in cards)
	key(KEY_LEFT)
	key(KEY_LEFT)
	key(KEY_Z)
	await frame(37,"pencil_print")
	key(KEY_F)
	await frame(32,"pencil_reply")
	if photos:
		key(KEY_F)
		await frame(26)
		key(KEY_P)
		await frame(7)
		assert(u.stack.last_path.begins_with("res://.test/") and FileAccess.file_exists(u.stack.last_path))
		key(KEY_ESCAPE)
		for size in [Vector2i(1024,768),Vector2i(1920,816)]:
			root.size=size
			await frame(6)
			key(KEY_G)
			key(KEY_Z)
			assert(pen.active)
			choose("Key" if "Key" in pen.tools else "Film")
			var site=Vector2(126,593)
			tap(site)
			assert(pen.marks[-1][1][0].is_equal_approx(site))
			await frame(9,"ink"+str(size.x))
			key(KEY_M)
			assert(u.final and u.stack.ink.marks==g.read.map_marks)
	print("MAP_INK_PASS 56 x 224 / ",total," sources / album, guest and title")
	await g.shutdown()
