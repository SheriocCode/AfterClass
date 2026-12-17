extends SceneTree
const Game=preload("res://scripts/main.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
var screenshots=false
var failed=false
func _initialize():call_deferred("run")

func check(ok,reason):
	if ok or failed:return
	failed=true
	push_error("STATION_FAIL "+str(reason))
	quit(2)

func tap(g,k):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=k
		e.pressed=down
		g._input(e)

func mouse(g,pos,click=true):
	var e=InputEventMouseMotion.new()
	e.position=pos
	g._input(e)
	if click:
		var p=InputEventMouseButton.new()
		p.button_index=MOUSE_BUTTON_LEFT
		p.position=pos
		p.pressed=true
		g._input(p)

func make():
	var g=Game.new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.saves.prefix="user://afterclass06_test_layout_"
	return g

func yield_frames(n=5):
	for j in n:await process_frame

func snap(id):
	if not screenshots:return
	await yield_frames(14)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")

func verify_title():
	var total=0
	for i in Book.STOPS.size():
		var row=Book.STOPS[i]
		check(Book.CONTENTS[i][0]==row[0][0],str("entry ",i))
		for j in row.size():
			var expected=row[j][0]
			check(expected in Book.CHAPTERS[i].split(" "),str("mismatched grouping ",expected))
			check(expected=="stop" or Book.PAGES.has(expected),str("unknown page ",expected))
			var g=make()
			await yield_frames(2)
			var a=g.ui.atlas
			tap(g,KEY_M)
			check(g.ui.album and paused,"menu did not open")
			tap(g,KEY_0+i)
			for n in j:tap(g,KEY_DOWN)
			await yield_frames(3)
			check(g.ui.leaf==i and a.branch==j,str("wrong stop ",i,"/",j))
			if (i+j)%2:mouse(g,a.stub(g.ui)*a.row(j,a.sheet_at(g.ui)).get_center())
			else:tap(g,KEY_ENTER)
			await yield_frames(3)
			check(g.phase==expected and not paused and g.ui.side_trip and not g.ui.album and not g.ui.title,str("map route ",expected," ",g.phase))
			g.saves.save(g)
			check(g.saves.last_page=="","map preview wrote a page")
			if expected in ["apricot","village"]:check(g.north.running and g.north.land.unlocked==(expected=="apricot"),"village restored")
			if expected=="dorm":check(g.dorm.running and g.dorm.nodes.Kettle.visible,"dorm props")
			if expected=="breakfast":check(g.meal.running,"breakfast")
			if expected=="bags":check(g.night.running,"senior")
			if expected=="stand":check(g.pe.running and g.girl.visible,"the upper stand")
			total+=1
			print("STATION ",expected," ",total)
			g.queue_free()
			await yield_frames(2)
	print("ROUTE_BOOK_PASS ",total)

func test_preview():
	var g=make()
	current_scene=g
	g.saves.preview(g,"newmate")
	g.ui.side_trip=false
	g.read["cap"]=true
	g.read["ferry_port"]="bridge"
	g.read["ferry_hidden"]=true
	g.read["west_open"]=true
	g.saves.save(g)
	await yield_frames(4)
	var spot=g.player.transform
	var digest=FileAccess.get_sha256(g.saves.prefix+"newmate.dat")
	var a=g.ui.atlas
	tap(g,KEY_M)
	tap(g,KEY_7)
	tap(g,KEY_DOWN)
	tap(g,KEY_DOWN)
	var chosen=a.selected_id(g.ui)
	mouse(g,a.takeoff(g.ui)*a.PATH[2],false)
	mouse(g,a.stub(g.ui)*a.row(0,a.sheet_at(g.ui)).get_center(),false)
	check(a.selected_id(g.ui)==chosen and g.ui.leaf==7,"crossing a date changed the selection")
	await snap("fold_seven")
	var parts=a.divisions(g.ui,a.stops(g.ui))
	mouse(g,a.stub(g.ui)*a.ribbon(parts.size()-1,parts.size()).get_center())
	check(a.selected_id(g.ui)=="dorm","last fold opens at the September dormitory")
	var p=a.stub(g.ui)*a.row(a.nearest_stop(g.ui,"dorm"),a.sheet_at(g.ui)).get_center()
	mouse(g,p)
	await yield_frames()
	var d=current_scene
	check(d!=g and d.origin==g and d.dorm.running and d.ui.side_trip,"reading dormant room from desk")
	await snap("stop_preview")
	tap(d,KEY_M)
	tap(d,KEY_3)
	tap(d,KEY_DOWN)
	await snap("fold_three")
	tap(d,KEY_E)
	await yield_frames()
	var m=current_scene
	check(m!=g and m.origin==g and m.meal.running and m.ui.can_return,"second reading")
	tap(m,KEY_BACKSPACE)
	await yield_frames()
	check(current_scene==g and g.phase=="newmate" and g.player.transform.is_equal_approx(spot) and not g.locked,"return")
	check(FileAccess.get_sha256(g.saves.prefix+"newmate.dat")==digest,"mutated existing page")
	tap(g,KEY_M)
	await yield_frames(9)
	mouse(g,a.takeoff(g.ui)*a.zone(10).get_center())
	check(a.campus,"reverse by pointer")
	await snap("fold_west")
	mouse(g,a.takeoff(g.ui)*a.ROOM_XY[1])
	check(a.site==1 and a.campus and g.ui.album,"read the room before visiting")
	mouse(g,a.takeoff(g.ui)*a.ROOM_XY[1])
	check(g.west.active and not g.ui.album and not paused,"west entry by pointer")
	tap(g,KEY_M)
	tap(g,KEY_F)
	var was=g.ui.leaf
	mouse(g,a.takeoff(g.ui)*a.PATH[0],false)
	check(g.ui.leaf==was,"moving across a chapter turned the page")
	mouse(g,a.takeoff(g.ui)*a.PATH[0])
	check(g.ui.leaf==0 and not a.campus and a.branch==0,"return to stop")
	await snap("fold_current")
	tap(g,KEY_X)
	await yield_frames(2)
	check(not g.west.active and not g.ui.album and not paused,"return from west")
	print("STATION_RETURN_PASS")
	await g.shutdown()

func run():
	screenshots="--photos" in OS.get_cmdline_user_args()
	if not screenshots:await verify_title()
	await test_preview()
