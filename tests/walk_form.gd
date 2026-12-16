extends SceneTree
# Walk to the desk, try the physical form, keep only the chosen carbon dots.
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_carbon_"
var g
var u
var a
func _initialize():call_deferred("run")

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	current_scene._input(e)

func press(p):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=current_scene.ui.atlas.takeoff(current_scene.ui)*p
	e.pressed=true
	current_scene._input(e)

func frames(n=5):
	for j in n:await process_frame

func snap(name):
	if DisplayServer.get_name()=="headless":return
	for j in 11:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)

func spawn():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	a=u.atlas

const Way=preload("res://scripts/play/waybill.gd")
var w

# Count the actual advancing red line on the printed mesh. A changing
# animation clock alone would miss updating the wrong viewport.
func red_ink():
	if DisplayServer.get_name()=="headless":return -1
	var photo=w.form.view.get_texture().get_image()
	var count=0
	for y in range(66+280,66+598):
		for x in range(184+131,184+849):
			var col=photo.get_pixel(x,y)
			if col.r>col.g+.124 and col.r>col.b+.119:count+=1
	return count

func tap(point,drag=false):
	var ev=InputEventMouseMotion.new() if drag else InputEventMouseButton.new()
	if drag:ev.button_mask=MOUSE_BUTTON_MASK_LEFT
	else:
		ev.pressed=true
		ev.button_index=MOUSE_BUTTON_LEFT
	ev.position=w.form.center(u)*point
	g._input(ev)

func point(id,drag=false):tap(Way.PLACES[id][2],drag)

func approach():
	g.place(Vector3(-.13,0,-2.888),g.spots.walkform[0])
	g.update_target()
	assert(g.active=="walkform",g.active)
	assert(w.prop.visible and not g.read.has("pouch_route"))

func dialogue():
	for j in 20:
		if u.caption=="":break
		key(KEY_E)
	assert(u.caption=="")

func all_stops():
	var count=0
	for a1 in Way.CHOICES:
		for b1 in Way.CHOICES:
			if a1==0 and b1!=0 or a1!=0 and a1==b1:continue
			var shortlist=[]
			if a1!=0:shortlist.append(a1)
			if b1!=0:shortlist.append(b1)
			for bits in 1<<shortlist.size():
				var way=[shortlist.duplicate(),bits]
				assert(Way.valid(way))
				assert(Way.path(Way.sheet(way)).size()>5 and Way.path(Way.sheet(way,true)).size()>5)
				assert(Way.sheet(way)==[3]+shortlist+[0])
				var given=Way.sheet(way,true)
				for i in shortlist.size():
					assert((shortlist[i] in given)==bool(bits&(1<<i)))
				g.read.pouch_way=way
				g.timeline=["!focus"]
				Way.voice(g,"podium")
				var words=g.timeline[2]
				assert(words=="远然|"+Way.sentence(given,"，")+"。")
				if not shortlist.is_empty():assert(u.journal.Back.note("way",g.read).size()==4)
				count+=1
	for idea in [null,true,[],["one",0],[[],1],[[1],2],[[-1],0],[[1],-1],[[3],0],[[1,2,5],7],[[1,1],0],[[9],0],[[0],0],[[false],0]]:assert(not Way.valid(idea))
	g.timeline=[]
	g.read.erase("pouch_way")
	assert(count==133)
	return count

func run():
	spawn()
	w=g.route_form
	var count=all_stops()
	g.saves.preview(g,"duty")
	u.side_trip=false
	g.saves.save(g)
	await frames(8)
	key(KEY_N)
	assert(a.near.slots.filter(func(s):return s.id=="walkform").size()==1)
	await snap("carbon_near")
	key(KEY_ESCAPE)
	approach()
	await frames(7)
	await snap("carbon_prop")
	key(KEY_E)
	dialogue()
	assert(u.game==w and u.pocket.talking)
	await snap("carbon_top")
	key(KEY_LEFT)
	key(KEY_E)
	assert(w.at_stop and w.dots.is_empty() and w.her==.0)
	key(KEY_E)
	await frames(114)
	assert(w.lifted and w.sealed)
	await snap("carbon_direct")
	key(KEY_ESCAPE)
	assert(paused)
	key(KEY_ESCAPE)
	assert(not paused and u.game==w)
	key(KEY_Z)
	assert(w.dots.is_empty() and not w.at_stop)
	key(KEY_X)
	assert(not u.game and not u.pocket.talking and not g.read.has("pouch_route"))
	assert(not g.saves.read_page("duty").read.has("pouch_route"))
	approach()
	key(KEY_R)
	dialogue()
	assert(u.game==w)
	point(3)
	point(7,true)
	assert(w.copied==1 and w.dragging)
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	assert(not w.dragging)
	key(KEY_Z)
	assert(w.copied==0 and w.dots.is_empty())
	point(10)
	tap(w.SLIP.get_center())
	await frames(20)
	await snap("carbon_pull")
	assert(not w.under)
	point(1)
	assert(w.dots==[10,1] and w.copied==1 and Way.CHOICES[w.focus]==0)
	tap(w.FLIP.get_center())
	await frames(30)
	assert(w.lifted and not w.at_stop)
	key(KEY_E)
	await frames(26)
	key(KEY_ENTER)
	assert(w.at_stop)
	await frames(29)
	assert(w.her>.0 and w.her<.5)
	await snap("carbon_drawing")
	var first=red_ink()
	await frames(98)
	assert(w.her==1.)
	await snap("carbon_duo")
	if first>=0:
		var final_red=red_ink()
		print("PENCIL_TRACE ",first," -> ",final_red)
		assert(first>33 and final_red>first+55,"red line missing")
	key(KEY_F)
	await frames(9)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.test/carbon_turn.png")==OK)
	await frames(100)
	assert(w.pressed==3 and w.sealed)
	await snap("carbon_office")
	tap(w.HAND.get_center())
	assert(not u.game and u.pocket.talking and u.caption!="")
	dialogue()
	assert(not u.pocket.talking and not w.prop.visible and g.phase=="duty")
	assert(g.read.pouch_way==[[10,1],1])
	var record=g.saves.read_page("duty")
	assert(record.read.pouch_way==g.read.pouch_way and record.read.pouch_route)
	assert("walkform" not in g.offered())
	key(KEY_G)
	assert(a.county.active and a.now.has("pouch_way"))
	await snap("carbon_path")
	key(KEY_B)
	if u.album:key(KEY_ESCAPE)
	if not u.journal.opened:key(KEY_B)
	var book=u.journal
	assert(book.opened and book.entries[book.cursor][5]=="way")
	await snap("carbon_note")
	key(KEY_F)
	await frames(28)
	await snap("carbon_back")
	key(KEY_B)
	assert(not paused)
	g.free()
	await frames(3)
	spawn()
	w=g.route_form
	g.saves.restore_data(g,record)
	assert(g.read.pouch_way==[[10,1],1] and not w.prop.visible)
	g.set_phase("erase",false)
	assert("walkform" not in g.offered())
	g.play_lines("podium")
	assert(g.timeline[0].contains("西楼") and not g.timeline[0].contains("后街"))
	g.timeline=[]
	u.caption=""
	g.saves.restore(g,"lastdesk")
	g.transition("end")
	await frames(69)
	assert(u.final and u.stack.pages[-2].key=="county" and u.stack.state.way==record.read.pouch_way)
	key(KEY_LEFT)
	key(KEY_LEFT)
	key(KEY_Z)
	await frames(33)
	await snap("carbon_kept")
	g.free()
	await frames(3)
	spawn()
	w=g.route_form
	g.saves.preview(g,"duty")
	g.set_phase("erase")
	var hash_before=FileAccess.get_sha256(PREFIX+"duty.dat")
	approach()
	key(KEY_E)
	dialogue()
	assert(u.game==w)
	if DisplayServer.get_name()!="headless":
		for size in [Vector2i(1024,768),Vector2i(1920,816)]:
			root.size=size
			await frames(5)
			point(1)
			assert(w.dots==[1])
			await snap("carbon_size"+str(size.x))
			key(KEY_Z)
			assert(w.dots.is_empty())
		w.focus=0
	key(KEY_LEFT)
	key(KEY_E)
	key(KEY_E)
	await frames(106)
	key(KEY_E)
	dialogue()
	assert(g.read.pouch_way==[[],0] and not u.game and g.phase=="erase")
	assert(FileAccess.get_sha256(PREFIX+"duty.dat")==hash_before)
	g.place(Vector3(.0,0,-2.52),g.spots.erase[0])
	g.update_target()
	assert(g.active=="erase")
	print("CARBON_WAY_PASS ",count," combinations / desk, guest, school, keepsake")
	await g.shutdown()
