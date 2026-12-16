extends SceneTree
const Game=preload("res://scripts/main.gd")
const Pattern=preload("res://scripts/play/rosette.gd")
var g
var u
var eve
var game
var positions={
	"eve_glue":Vector2(-1.864,-.611),"eve_sweet":Vector2(-1.106,1.263),"eve_dinner":Vector2(1.707,.861),"eve_clock":Vector2(1.326,1.144),
	"eve_tv":Vector2(-.417,.953),"eve_envelope":Vector2(-1.553,-.311),"eve_glass":Vector2(.182,-1.115),
	"snowcut":Vector2(-.491,1.179),"nightline":Vector2(.657,-.857),"firelight":Vector2(2.185,-1.211)}
func _initialize():call_deferred("run")
func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._input(e)

func mouse(p,but,down=true):
	var e=InputEventMouseButton.new()
	e.position=u.size*.5+p
	e.button_index=but
	e.pressed=down
	g._input(e)

func aim(id):
	var p=positions[id]
	g.place(eve.HERE+Vector3(p.x,0.,p.y),g.spots[id][0])
	g.update_target()
	assert(g.active==id,id+" blocked by "+g.active)

func snap(name,h=9):
	if DisplayServer.get_name()=="headless":return
	for i in h:await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://.test/"+name+".png")==OK)

func talk(id):
	aim(id)
	key(KEY_E)
	for i in 23:
		if u.game or u.caption=="":break
		key(KEY_E)
	assert(g.read.has(id),id)

func after():
	for j in 18:
		if u.caption=="" or g.locked:break
		key(KEY_E)
	while g.locked:await physics_frame

func spawn(id):
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.set_process_input(false)
	g.saves.prefix="user://afterclass06_test_petal_"
	u=g.ui
	u.history=[]
	eve=g.eve
	game=eve.scissors
	g.saves.preview(g,id)
	u.hint_time=0.
	u.date_time=0.

func run():
	assert(not Pattern.valid([2]) and not Pattern.valid([.1,0,0,0,0,0,0,0,0]) and not Pattern.valid("000000000"))
	for t in range(64):
		var p=Pattern.ZERO.duplicate()
		for i in 9:p[i]=(t+i*(t/4)+i*i*(t/16))%4
		assert(Pattern.valid(p) and Pattern.flower(p,.2).get_surface_count()==1)
	spawn("snowcut")
	await snap("eve_paste",39)
	key(KEY_N)
	await snap("eve_map")
	key(KEY_N)
	for id in ["eve_clock","eve_tv","eve_glue","eve_envelope","eve_sweet","eve_dinner"]:
		aim(id)
		await snap(id)
		talk(id)
	talk("snowcut")
	assert(u.game==game and not eve.pieces.FoldBlank.visible)
	await snap("eve_scissors")
	key(KEY_X)
	await after()
	assert(g.phase=="snowcut" and eve.pieces.FoldBlank.visible and not g.read.has("snowcut"))
	talk("snowcut")
	var loc=game.position_of(6)
	mouse(loc,1)
	var move=InputEventMouseMotion.new()
	move.position=u.size*.5+game.position_of(7)
	g._input(move)
	assert(game.code[6]==1 and game.code[7]==1)
	key(KEY_ESCAPE)
	assert(paused and not game.pressed)
	key(KEY_ESCAPE)
	mouse(loc,2)
	assert(game.code[6]==0)
	key(KEY_Z)
	assert(game.code[6]==1)
	key(KEY_F)
	key(KEY_F)
	assert(game.code==Pattern.LEAF and game.unfolded)
	key(KEY_SPACE)
	for i in 28:await physics_frame
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	key(KEY_UP)
	key(KEY_UP)
	key(KEY_UP)
	await snap("eve_leaf",32)
	mouse(game.OPEN.get_center(),1)
	await snap("eve_fold",25)
	await snap("eve_full",29)
	var cut=game.code.duplicate()
	mouse(game.PASTE.get_center(),1)
	assert(u.caption!="" and not u.game and eve.paper.is_visible_in_tree() and g.read.eve_paper==cut)
	await snap("eve_on_glass")
	key(KEY_E)
	key(KEY_E)
	await snap("eve_ringing")
	await after()
	assert(g.phase=="nightline" and eve.ringing)
	g.update_target()
	g.place(eve.HERE+Vector3(-.513,0.,1.03),eve.HERE+Vector3(-.487,.796,.083))
	await snap("eve_shadow")
	key(KEY_B)
	await snap("eve_paper_book",33)
	var book=u.journal
	assert(book.entries[book.cursor][5]=="rosette")
	key(KEY_F)
	await snap("eve_paper_verse",27)
	assert(book.Back.note("rosette",g.read)[0]=="奶奶")
	key(KEY_B)
	talk("eve_glass")
	aim("nightline")
	key(KEY_E)
	await snap("eve_on_phone")
	for i in 23:
		if not u.options.is_empty():break
		key(KEY_E)
		if u.who=="电视里":
			await snap("eve_relay" if u.caption.contains("收到") else "eve_intro",62)
	await snap("eve_cold",50)
	assert(u.options.size()==2)
	key(KEY_2)
	await after()
	assert(g.phase=="firelight" and g.read.eve_message=="call" and not g.focusing and eve.lit)
	g.place(eve.HERE+Vector3(.413,0.,1.147),eve.HERE+Vector3(.106,1.402,-2.367))
	await snap("eve_dusk",79)
	key(KEY_B)
	assert(book.entries[book.cursor][5]=="errand")
	await snap("eve_message",27)
	key(KEY_F)
	await snap("eve_callback",27)
	key(KEY_B)
	aim("firelight")
	key(KEY_E)
	await snap("eve_embers",62)
	assert(eve.opened>.95 or DisplayServer.get_name()=="headless")
	await after()
	await after()
	assert(g.phase=="yardmeal" and eve.running and g.yard.land.outdoors and g.read.yard_hush)
	positions["yardmeal"]=Vector2(2.201,-4.041)
	aim("yardmeal")
	key(KEY_E)
	await after()
	await after()
	assert(g.phase=="midnight" and g.reunion.land.root.visible)
	positions["midnight"]=Vector2(-.458,1.179)
	aim("midnight")
	key(KEY_E)
	await after()
	await after()
	assert(g.phase=="exhibit" and not eve.running and not eve.root.visible)
	g.north.enter(g,"apricot")
	g.set_phase("apricot",false)
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.place(g.north.P+Vector3(-6.398,0.,-8.231),g.spots.summer_window[0])
	g.update_target()
	assert(g.active=="summer_window" and g.north.land.root.has_node("PaperInJuly"))
	assert(eve.paper.mesh.get_faces().size()==g.north.land.root.get_node("PaperInJuly").mesh.get_faces().size())
	await snap("eve_summer",20)
	key(KEY_E)
	await snap("eve_her")
	await after()
	assert(g.read.has("summer_window") and g.phase=="apricot")
	assert(book.Back.note("rosette",g.read)[0]=="小满")
	print("EVE_PASS ",cut," cut sites 9, actions ",positions.size()," winter and summer")
	await g.shutdown()
