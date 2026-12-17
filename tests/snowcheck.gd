extends SceneTree
const Game=preload("res://scripts/main.gd")
const PREFIX="user://afterclass06_test_snowcheck_"
var g
var u
var day
var table
var lane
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
	day=g.yard
	table=day.game
	lane=day.land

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
	assert(root.get_texture().get_image().save_png("res://.test/snowcheck_"+tag+".png")==OK)

func aim(id,pos):
	g.place(pos,g.spots[id][0])
	g.update_target()
	assert(g.active==id,"Aim "+id+": "+str(g.active))

func tap(k):
	key(k)
	key(k,false)

func talk():
	for j in 74:
		while g.locked:await physics_frame
		if u.game or u.caption=="" or u.options:return
		tap(KEY_E)
	assert(false,"Unending dialogue")

func skip(n):
	for j in n:await physics_frame


const POS={
	"northyard":[2.161,-3.752],"yard_again":[2.247,-1.046],"yardmeal":[2.141,-3.996],
	"yard_pot":[-5.864,-7.217],"yard_gate":[-3.894,-7.215],"yard_mittens":[-6.127,-6.76],
	"yard_man":[-1.124,-6.287],"yard_play":[6.019,-4.553],"yard_coal":[1.942,-6.387],
	"yard_shovel":[3.612,-8.281],"yard_roof":[3.734,-4.516],"yard_tree":[-3.287,-4.607],
	"yard_grandpa":[-4.052,-6.668],"yard_cob":[-6.608,-4.57],"yard_stew":[-4.875,-4.791],
	"yard_juice":[-3.162,-4.261],"yard_bright":[.192,-4.684],"yard_shadow":[-3.398,-7.539],
	"yard_number":[-2.652,-8.002],"yard_supper":[-1.442,-4.224],"yard_spark":[5.899,-6.167]}

func play(id):
	print("EVE LOOK ",id)
	assert(id in g.offered(),"Missing "+id)
	aim(id,day.P+Vector3(POS[id][0],.0,POS[id][1]))
	await skip(5)
	g.update_target()
	assert(g.active==id,"Aim "+id+" found "+g.active)
	tap(KEY_E)
	await talk()

func inspect(id,at,target,n=8):
	g.place(day.P+at,day.P+target)
	await skip(n)
	await snap(id)

func gate():
	await play("yard_pot")
	await play("yard_gate")
	assert(u.game==table and table.mode=="paste")
	await snap("brush")
	key(KEY_SPACE)
	await skip(37)
	var leng=table.length
	assert(leng>.312 and leng<1.)
	tap(KEY_ESCAPE)
	await frames()
	assert(paused and not table.hold and table.length==leng)
	tap(KEY_ESCAPE)
	await snap("rice")
	for j in 6:tap(KEY_RIGHT)
	assert(table.lit)
	tap(KEY_E)
	assert(lane.parts.Verse0.visible and not lane.parts.Verse1.visible)
	tap(KEY_X)
	await talk()
	var saved=g.saves.read_page("northyard")
	assert(saved.read.yard_pastes==1 and not saved.read.has("yard_gate") and not u.game)
	g.free()
	await process_frame
	spawn()
	g.saves.pages=[saved]
	g.saves.resume(g)
	assert(lane.parts.Verse0.visible and not lane.parts.Verse1.visible and lane.outdoors)
	await play("yard_gate")
	for i in 2:
		key(KEY_SPACE)
		await skip(91)
		key(KEY_SPACE,false)
		assert(table.lit)
		tap(KEY_E)
		await skip(4)
	tap(KEY_RIGHT)
	await snap("scrolls")
	tap(KEY_E)
	await talk()
	assert(g.read.yard_word=="family" and lane.horizontal.text=="阖 家 欢 乐")

func build():
	await play("yard_coal")
	assert(u.game==table and not lane.parts.CoalBase.visible)
	tap(KEY_SPACE)
	assert(table.step_at==0)
	for j in 3:
		for i in 143:
			if absf(table.ashes)<.025:break
			await physics_frame
		tap(KEY_SPACE)
		assert(table.step_at==j+1)
		await skip(6)
		if j==1:await snap("coals")
	assert(table.frozen)
	await snap("fold")
	tap(KEY_E)
	await talk()
	assert(g.read.yard_rows==3 and lane.parts.CoalCrown.visible)

func ball():
	await play("yard_play")
	assert(u.game==table and table.mode=="toss")
	var game=table.fight
	await snap("sister")
	for i in 3:
		var x=5.976+.939*sin((game.timer+.41)*1.107*(1.196 if i==2 else 1.))
		var point=g.eye.unproject_position(day.P+Vector3(x,.796,-7.817))
		mouse(point)
		mouse(point,false)
		await skip(11)
		if i==0:await snap("ball")
		await skip(16)
		assert(game.mode=="cover" and game.mine==i+1)
		tap(KEY_SPACE)
		await skip(38)
		if i==1:await snap("cover")
		for k in 179:
			if game.mode in ["end","aim"]:break
			await physics_frame
	assert(game.mode=="end")
	tap(KEY_E)
	await talk()
	assert(g.read.yard_hits==3 and g.read.yard_wet==0)

func snowman():
	await play("yard_man")
	assert(u.game==table)
	key(KEY_SPACE)
	await skip(92)
	key(KEY_SPACE,false)
	tap(KEY_X)
	await talk()
	assert(g.read.yard_roll>=4 and not lane.parts.SnowHead.visible and lane.parts.SnowBody.visible)
	await play("yard_man")
	for j in 11:
		if table.step_at>=10:break
		tap(KEY_RIGHT)
	await skip(4)
	assert(lane.parts.TwigArms.visible and lane.parts.SistersCap.visible)
	await snap("cap")
	tap(KEY_LEFT)
	await snap("pail")
	tap(KEY_RIGHT)
	tap(KEY_E)
	await talk()
	assert(g.read.yard_hat=="knit")

func dinner():
	await play("yard_stew")
	assert(u.game==table)
	await snap("stew")
	for n in [1,0,3]:
		mouse(table.reach[n])
		mouse(table.reach[n],false)
		assert(table.lit and table.aim==n)
		mouse(table.mouth)
		mouse(table.mouth,false)
		await skip(19)
		if n==0:await snap("soup")
		await skip(27)
		if n==1:
			tap(KEY_X)
			await talk()
			assert(g.read.yard_bowls==[1])
			await play("yard_stew")
	await snap("served")
	tap(KEY_E)
	await talk()
	assert(g.read.yard_bowls==[1,0,3])

func test():
	root.size=Vector2i(1280,720)
	spawn()
	g.saves.preview(g,"northyard")
	u.side_trip=false
	await skip(45)
	assert(lane.outdoors and not lane.meal and g.phase=="northyard")
	await snap("porch")
	u.hint_time=.0
	u.date_time=.0
	tap(KEY_N)
	await frames()
	assert(u.album and u.atlas.near.active)
	await snap("yardmap")
	tap(KEY_ESCAPE)
	await gate()
	await build()
	await ball()
	await snowman()
	for id in ["yard_mittens","yard_shovel","yard_roof","yard_tree","yard_grandpa","yard_cob","yard_juice","yard_number"]:await play(id)
	await inspect("gate",Vector3(2.829,0.,-3.715),Vector3(-2.017,1.453,-8.955))
	await play("northyard")
	assert(g.phase=="snowcut" and not lane.outdoors)
	await play("yard_again")
	assert(lane.outdoors and g.phase=="northyard" and lane.parts.SistersCap.visible and lane.parts.Verse2.visible)
	await play("northyard")
	await inspect("window",Vector3(.469,.0,-1.061),Vector3(-1.1,1.152,-7.426))
	g.eve.enter(g,"yardmeal")
	g.set_phase("yardmeal",false)
	assert(lane.outdoors and lane.meal and lane.parts.SistersCap.visible)
	await skip(21)
	await snap("night")
	u.hint_time=.0
	u.date_time=.0
	await play("yard_spark")
	assert(u.game==day.light)
	tap(KEY_F)
	await skip(204)
	tap(KEY_F)
	tap(KEY_E)
	await talk()
	assert(g.read.yard_glow[0])
	await dinner()
	for id in ["yard_supper","yard_bright"]:await play(id)
	aim("yard_shadow",day.P+Vector3(-3.398,.0,-7.539))
	tap(KEY_E)
	for j in 4:tap(KEY_E)
	await skip(12)
	assert(lane.parts.GrandpasBack.visible)
	await snap("onback")
	for j in 3:tap(KEY_E)
	await skip(52)
	await snap("lean")
	await talk()
	assert(not lane.parts.GrandpasBack.visible)
	await inspect("lanterns",Vector3(-3.808,.0,-8.075),Vector3(1.,1.453,-3.315))
	await play("yardmeal")
	assert(g.phase=="midnight" and g.reunion.land.root.visible)
	aim("midnight",day.P+Vector3(-.51,.0,1.174))
	tap(KEY_E)
	await talk()
	assert(g.phase=="exhibit" and not g.eve.running and not lane.outdoors and not lane.root.is_visible_in_tree())
	for id in day.TARGETS:assert(g.read.has(id))
	for bad in [{"yard_roll":11},{"yard_hat":"pail"},{"yard_pastes":-2},{"yard_bowls":[4]},{"yard_rows":"1"},{"yard_hits":1}]:assert(not table.valid(bad))
	print("SNOW_PASS ",POS.size()," places, paste resume, snowball dodge, both hats, coals, dinner, later")
	await g.shutdown()
