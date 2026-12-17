extends SceneTree
# Reach each entry using the actual map input. Pinning a live walk must
# preserve both the player and the save. R and E must stay independent.
const Game=preload("res://scripts/main.gd")
const Trail=preload("res://scripts/chapters/paper_trail.gd")
var PREFIX="user://afterclass06_test_invite_%s_%s_"%[OS.get_process_id(),Time.get_ticks_usec()]
var photos=false
var g
var u
var a
var v
var count=0
var pins=0
func _initialize():call_deferred("run")

func key(k):
	for is_down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=k
		e.pressed=is_down
		current_scene._input(e)

func press(p,b=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=b
	e.position=current_scene.ui.atlas.takeoff(current_scene.ui)*p
	current_scene._input(e)

func frames(n=4):
	for j in n:await process_frame

func snap(name,n=15):
	if not photos:return
	for j in n:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/invite_"+name+".png")==OK)

func enter():
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix=PREFIX
	u=g.ui
	a=u.atlas
	v=a.invites

func retire():
	current_scene=null
	g.free()
	await process_frame

func choose(i,j,by_mouse):
	if Trail.family(i)!=Trail.family(v.group):
		if by_mouse:press(v.OTHER.get_center())
		else:key(KEY_TAB)
	if by_mouse:
		for step in Trail.PILES.size():
			if i==v.group:break
			var before=v.group
			press((v.PREV if i<before else v.NEXT).get_center())
			assert(v.group==before+signi(i-before))
		assert(v.group==i)
		press(v.row(j).get_center())
	else:
		for page in v.page_count():
			if i in v.piles():break
			key(KEY_PAGEDOWN)
		assert(i in v.piles() and v.piles().size()<=10)
		var index=v.piles().find(i)
		key(KEY_0 if index==9 else KEY_1+index)
		for n in j:key(KEY_DOWN)
	assert(v.group==i and v.leaf==j)
	assert(a.selected_id(u)==Trail.PILES[i].notes[j].entry)

func try_all():
	for i in Trail.PILES.size():
		var notes=Trail.PILES[i].notes
		for j in notes.size():
			var p=notes[j]
			enter()
			await frames(2)
			key(KEY_M)
			assert(u.album and paused,"Open map at %s, title=%s, album=%s, paused=%s, locked=%s"%[p.id,u.title,u.album,paused,g.locked])
			if count==0:await snap("index")
			if count%2:press((v.OPEN if a.paper_index(u) else a.slips.AREA).get_center())
			else:key(KEY_V)
			assert(v.active and v.available.is_empty())
			choose(i,j,count%2==0)
			await frames(2)
			if photos:await snap(p.id)
			if count%2:key(KEY_E)
			else:press(v.GO.get_center())
			await frames()
			assert(not v.active and not paused and g.phase==p.entry and u.side_trip and not u.title,p.id)
			assert(not g.read.has(p.when) or p.id in ["pods","chair"],"awarded before playing "+p.id)
			if p.spot!="":
				assert(u.pocket.pin.get("tag","")==p.get("via",p.spot),"missing live spot "+p.id+" / "+str(g.offered()))
				assert(u.pocket.pin.at.is_finite() and u.pocket.pin.day==g.phase,p.id)
				assert(u.pocket.pin.use==("route" if p.spot=="walkform" else ""))
				pins+=1
			else:assert(u.pocket.pin.is_empty(),p.id)
			g.saves.save(g)
			assert(g.saves.last_page=="")
			count+=1
			print("SLIP ",p.id," ",p.entry)
			await retire()

func walk():
	enter()
	g.saves.preview(g,"noontable")
	u.side_trip=false
	g.read.noon_count=5
	g.read.noon_voice="help"
	u.history=[["陈小满","你看那儿的光。"]]
	g.saves.save(g)
	var file=PREFIX+"noontable.dat"
	var digest=FileAccess.get_sha256(file)
	g.read.noon_count=3
	await frames(12)
	var origin=g.player.transform
	key(KEY_N)
	assert(a.near.active)
	var was=a.near.selected
	press(v.OPEN.get_center())
	assert(v.active and "seats" in v.available and "beads" in v.available)
	key(KEY_RIGHT)
	key(KEY_LEFT)
	key(KEY_UP)
	key(KEY_DOWN)
	assert(v.leaf==0)
	press(v.row(0).get_center(),MOUSE_BUTTON_WHEEL_DOWN)
	assert(v.leaf==1)
	press(v.row(1).get_center(),MOUSE_BUTTON_RIGHT)
	assert(not v.active and a.near.active and a.near.selected==was)
	key(KEY_V)
	choose(3,3,false)
	key(KEY_TAB)
	assert(Trail.family(v.group))
	var last=Trail.PILES.size()-1
	choose(last,1,true)
	var in_other=v.note().id
	assert(in_other==Trail.PILES[last].notes[1].id)
	press(v.OTHER.get_center())
	assert(v.group==3 and v.leaf==3)
	key(KEY_TAB)
	assert(v.note().id==in_other)
	choose(Trail.SCHOOL.size()+3,1,true)
	assert(v.note().id=="glints")
	key(KEY_TAB)
	assert(v.note().id=="beads")
	await snap("near")
	press(v.HERE.get_center())
	assert(not u.album and not paused and not u.side_trip and u.pocket.pin.tag=="counting")
	assert(g.player.transform.is_equal_approx(origin) and g.read.noon_count==3)
	await snap("bead_direction",26)
	key(KEY_G)
	var town=a.selected_id(u)
	key(KEY_V)
	key(KEY_ESCAPE)
	assert(a.county.active and not v.active and a.selected_id(u)==town)
	key(KEY_Z)
	key(KEY_V)
	assert(a.ink.active and not v.active)
	key(KEY_Z)
	key(KEY_V)
	choose(3,2,true)
	assert(a.selected_id(u) in a.saved)
	press(v.AGAIN.get_center())
	await frames()
	var p=current_scene
	assert(p!=g and p.origin==g and p.phase=="noontable" and p.read.noon_count==5 and p.ui.side_trip)
	assert(p.ui.pocket.pin.get("tag")=="stitching")
	p.saves.prefix=PREFIX
	p.saves.save(p)
	key(KEY_M)
	key(KEY_V)
	key(KEY_1)
	for i in 4:key(KEY_DOWN)
	key(KEY_E)
	await frames()
	p=current_scene
	assert(p.origin==g and p.ui.side_trip and p.phase=="terminal" and not p.read.has("noon_count"))
	assert(p.ui.pocket.pin.get("tag")=="terminal")
	await snap("pin",24)
	key(KEY_BACKSPACE)
	await frames()
	assert(current_scene==g and not paused and not g.locked and not u.side_trip)
	assert(g.read.noon_count==3 and u.pocket.pin.tag=="counting" and g.player.transform.is_equal_approx(origin))
	assert(not digest.is_empty() and FileAccess.get_sha256(file)==digest)
	key(KEY_M)
	key(KEY_TAB)
	key(KEY_V)
	key(KEY_M)
	assert(not u.album and not paused and not v.active)
	await retire()
	print("SLIP_WALK_PASS")

func run():
	photos=DisplayServer.get_name()!="headless"
	if "--turn-page" not in OS.get_cmdline_user_args():await try_all()
	await walk()
	await frames(3)
	print("INVITATIONS_PASS ",count," notes, ",pins," spots")
	quit(0)
