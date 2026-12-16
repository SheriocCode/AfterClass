extends SceneTree
const Game=preload("res://scripts/main.gd")
const Lane=preload("res://scripts/chapters/rain_walk.gd")
const Drops=Lane.Yard.WALK
const PREFIX="user://afterclass06_test_rain_"
const STAND={
	"eaves":[.271,2.417],"rain_home":[-.12,4.991],"rain_sign":[-.994,1.995],"rain_shelf":[.929,2.118],"rain_desk":[-1.784,2.711]}
var g
var u
var day
var table
var hardware=DisplayServer.get_name()!="headless"

func _initialize():call_deferred("test")

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	day=g.drizzle
	table=day.game

func key(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	g._input(e)

func mouse(point,down=true):
	var e=InputEventMouseButton.new()
	e.position=point
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	g._input(e)

func frames(n=7):
	for k in n:await process_frame

func snap(tag):
	if not hardware:return
	for i in 7:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/eaves_"+tag+".png")==OK)


func aim(id):
	if id in STAND:
		var foot=STAND[id]
		g.place(Lane.P+Vector3(foot[0],0.,foot[1]),g.spots[id][0])
	else:g.place(g.june.Here+Vector3(1.798,.0,-3.617),g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Cannot select "+id+" / "+g.active)

func tap(k):
	key(k)
	key(k,false)

func choose(id):
	assert(id in g.offered())
	aim(id)
	tap(KEY_E)
	assert(u.game or u.caption!="","Silent "+id)

func talk():
	for j in 74:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		tap(KEY_E)
	assert(false,"Unending dialogue")

func skip(n):
	for j in n:await physics_frame

func after(pos):
	for k in 1504:
		if table.point>=pos:return
		await physics_frame
	assert(false,"Stopped at "+str(table.point))

func phase(which,cap=212):
	for k in cap:
		if table.mode==which:return
		await physics_frame
	assert(false,"Not "+str(which)+" / "+str(table.mode))

func start_again(guest=true):
	var page=g.saves.read_page("eaves")
	assert(page.id=="eaves" and page.read.rain_sign)
	g.free()
	await frames(2)
	spawn()
	g.saves.restore_data(g,page,guest)
	assert(day.running and not g.june.running and g.phase=="eaves")
	assert(not g.read.has("rain_reply") and g.read.has("pouch_names"))

func reach_gate(second):
	await after(17.67)
	await snap("rows"+str(int(second)))
	await after(23.02)
	await snap("gate")
	await after(Drops.GATE)
	key(KEY_W,false)
	await talk()
	assert(u.options.size()==2 and not u.game)
	await snap("choice")
	tap(KEY_2 if second else KEY_1)
	await talk()
	assert(not day.running and not day.yard.root.visible and g.station.running)
	var arrival="mailbox" if second else "sendoff"
	assert(g.phase==arrival)
	assert(g.read.rain_reply==("mail" if second else "meet"))
	g.place(g.station.P+(Vector3(-2.732,.0,2.891) if second else Vector3(3.051,.0,-1.738)),g.spots[arrival][0])
	g.update_target()
	assert(g.active==arrival)
	tap(KEY_E)
	await talk()
	assert(u.game==g.station)
	for i in 120:
		if not u.game:break
		await physics_frame
	await talk()
	assert(not g.station.running and g.phase=="lastdesk")
	assert(not g.read.has("coach_case") and not g.read.has("coach_letter"))
	assert(g.read.rain_reply==("mail" if second else "meet"))
	assert(Drops.valid(g.read))
	assert(g.read.rain_beats==([1,0,1,2] if second else []))
	tap(KEY_B)
	var book=u.journal
	assert(book.opened and book.entries[book.cursor][5]=="rain")
	tap(KEY_R)
	var wet=book.wet_note
	if second:
		assert(wet.when==1)
		wet.tick(.43)
		assert(wet.when==2)
		await snap("book")
		tap(KEY_R)
	else:
		assert(wet.when<0)
		await snap("book_dry")
	tap(KEY_F)
	await frames(21)
	await snap("back"+str(int(second)))
	tap(KEY_B)
	assert(not book.opened and wet.when<0 and not paused)
	if not second:return
	assert(g.saves.read_page("lastdesk").read.rain_reply=="mail")
	g.play_lines("lastdesk")
	assert(Lane.LATER.mail[0] in g.timeline and Lane.LATER.meet[0] not in g.timeline)

func check_records():
	var trial=[]
	for skew in [-.118,.34,.846]:
		trial=[]
		Drops.pass_posts(trial,.0,Drops.GATE,skew,skew)
		assert(trial.size()==Drops.POSTS.size())
		var again=[]
		var d=.0
		for j in 1373:
			Drops.pass_posts(again,d,d+.0231,skew,skew)
			d+=.0231
		assert(trial==again and Drops.sleeves(trial)==(2 if skew<.0 else (1 if skew>.5 else 0)))
		assert(Drops.valid({"rain_path":trial,"rain_reply":"mail","rain_beats":[]}))
	var together=[]
	for point in Drops.POSTS:
		var center=Drops.beside(point)*.5-Drops.breeze(point)
		together.append(Drops.sign_of_rain(point,center))
	assert(together.count(0)==Drops.POSTS.size())
	for n in 81:
		var digits=[]
		var v=n
		for i in 4:
			digits.append(v%3)
			v=floori(v/3.)
		assert(Drops.valid({"rain_reply":"mail","rain_path":together,"rain_beats":digits}))
	assert(Drops.valid({}))
	for bad in [null,{},23,"",.0,true,[1],[-1,0,0,2],[0,1,2,3],[2,1,1,1.]]:
		assert(not Drops.valid({"rain_path":bad,"rain_reply":"mail","rain_beats":[]}))
		assert(not Drops.valid({"rain_path":together,"rain_reply":"mail","rain_beats":bad}))
		assert(not Drops.valid({"rain_reply":bad,"rain_path":together,"rain_beats":[]}))
	assert(not Drops.valid({"rain_reply":"meet"}))
	assert(not Drops.valid({"rain_path":together}))
	assert(not Drops.valid({"rain_beats":[]}))

func test():
	check_records()
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"raincheck")
	u.side_trip=false
	assert("rain_join" in g.offered() and day.yard.coat.is_visible_in_tree())
	aim("rain_join")
	await frames(15)
	await snap("join")
	choose("rain_join")
	await talk()
	assert(g.phase=="eaves" and day.running and not g.june.running)
	await frames(23)
	await snap("landing")
	tap(KEY_N)
	await frames(25)
	await snap("near")
	tap(KEY_ESCAPE)
	for id in ["rain_desk","rain_shelf","rain_sign"]:
		choose(id)
		await talk()
		assert(g.phase=="eaves" and id not in g.offered())
	g.place(Lane.P+Vector3(-1.147,0.,1.87),g.spots.rain_sign[0])
	g.update_target()
	assert(u.pocket.act(g,"names"))
	await talk()
	assert(g.read.pouch_names)
	g.saves.save(g)
	choose("eaves")
	await talk()
	assert(u.game==table)
	await snap("front")
	key(KEY_W)
	await after(1.85)
	tap(KEY_ESCAPE)
	await frames(6)
	assert(not table.keys and paused)
	tap(KEY_ESCAPE)
	assert(not paused)
	tap(KEY_C)
	assert(not u.game and not g.focusing and g.phase=="eaves")
	assert(not g.read.has("rain_reply") and not g.read.has("eaves"))
	choose("rain_home")
	await talk()
	assert(g.phase=="lastdesk" and not g.read.has("rain_reply"))
	var sig=FileAccess.get_sha256(PREFIX+"eaves.dat")
	await start_again()
	choose("eaves")
	await talk()
	tap(KEY_E)
	await after(8.01)
	await snap("past")
	await reach_gate(false)
	assert(g.read.rain_path.count(0)==Drops.POSTS.size())
	assert(FileAccess.get_sha256(PREFIX+"eaves.dat")==sig)
	await start_again(false)
	choose("eaves")
	await talk()
	key(KEY_D)
	key(KEY_W)
	await after(4.476)
	key(KEY_D,false)
	await snap("walk")
	await after(10.89)
	key(KEY_W,false)
	await phase(table.LISTEN)
	await skip(56)
	await snap("drips")
	tap(KEY_H)
	await phase(table.PLAY)
	if hardware:
		for size in [Vector2i(1024,768),Vector2i(1920,816),Vector2i(1280,720)]:
			root.size=size
			await frames(7)
			for i in 3:
				var place=g.eye.unproject_position(day.yard.parts["Pan"+str(i)].global_position+Vector3.UP*(day.yard.HEIGHT[i]-.167))
				assert(place.distance_to(table.slots[i])<u.size.y*.043)
				mouse(place)
				mouse(place,false)
				assert(table.notes==[i])
				tap(KEY_Z)
				var label=table.slots[i]-Vector2(.0,u.size.y*.153+9.)
				mouse(label)
				mouse(label,false)
				assert(table.notes==[i])
				tap(KEY_Z)
			await snap("porch"+str(size.x))
	tap(KEY_1)
	tap(KEY_Z)
	assert(table.notes.is_empty())
	for i in [1,0,1,2]:
		mouse(table.slots[i])
		mouse(table.slots[i],false)
		if table.notes.size()==3:await snap("my_turn")
	assert(table.mode==table.ECHO)
	await phase(table.AGAIN)
	await snap("return")
	tap(KEY_W)
	await phase(table.ROAD)
	key(KEY_W)
	await reach_gate(true)
	print("UMBRELLA_PASS 19 posts, 81 phrases, walk, cancel, shelter, mouse, echo, 2 promises, skip, saves")
	await g.shutdown()
