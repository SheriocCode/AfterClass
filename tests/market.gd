extends SceneTree
const Game=preload("res://scripts/main.gd")
const Shop=preload("res://scripts/world/market.gd")
var g
var scene=Shop.new()
func _initialize():call_deferred("test")

func shot(label,at,look,fov):
	g.place(Shop.HERE+at,Shop.HERE+look)
	g.eye.fov=fov
	await process_frame
	for k in 6:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	assert(pic.save_png("res://.test/market_"+label+".png")==OK)

func test():
	root.size=Vector2i(1280,720)
	g=Game.new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.room.hide()
	g.dad.hide()
	g.girl.hide()
	g.ui.hide()
	g.locked=true
	scene.enter(g,false)
	await shot("room",Vector3(.923,0,2.41),Vector3(-.513,1.116,-1.436),66.)
	await shot("board",Vector3(1.763,0,-1.802),Shop.BOARD,57.)
	await shot("wash",Vector3(1.79,0,-1.092),Vector3(-1.482,1.047,2.635),68.)
	await shot("wheel",Vector3(-2.199,-.515,-1.637),Shop.NEEDLE+Vector3(.068,.04,.0),37.)
	await shot("count",Vector3(1.918,-.113,-.329),Shop.ABA+Vector3(.0,-.073,.0),58.)
	await shot("floor",Vector3(.0,1.396,.804),Vector3(.0,.248,.027),71.)
	scene.leave()
	g.read.noon_stitch=PackedByteArray()
	for i in 37:g.read.noon_stitch.append(100+roundi(60.*sin(i/11.)))
	scene.enter(g,true)
	await shot("dusk",Vector3(-1.551,.0,1.504),Vector3(.111,.795,-1.064),62.)
	for i in 4:
		var route=["teach","carry","post","nap"][i]
		g.read={"noon_seats":[5,0,3,4] if i==0 else Shop.Work.START,"noon_voice":"help" if i<2 else "chalk"}
		var seam=PackedByteArray()
		for j in Shop.Work.POINTS:seam.append(100+roundi([0.,-1.,1.,.0][i]*Shop.Work.width_at(j)))
		g.read.noon_stitch=seam
		scene.enter(g,true)
		assert(scene.sign.text==Shop.Work.LABEL[route])
		var lit=0
		for k in ["Drawings","Ration","Letters","Snooze"]:lit+=int(scene.parts[k].visible)
		assert(lit==1)
		for j in 4:assert(scene.dishes[j].visible==(scene.seats[j]>=3))
		await shot(route,Vector3(.0,-.32,-.598),Vector3(.0,.685,-1.143),53.)
	for hours in [false,true]:
		scene.enter(g,hours)
		assert(scene.parts.BeforeNoon.visible!=hours)
		assert(scene.parts.OnSundays.visible==hours)
	print("MARKET_SURVEY_OK")
	await g.shutdown()
