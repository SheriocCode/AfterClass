extends SceneTree
var g
var meal
func _initialize():call_deferred("run")
func save_img(id,n=21):
	for i in n:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+id+".png")
	print("CANTEEN_SHOT ",id)
func snap(id,at,look,angle=66.):
	g.place(meal.CENTER+at,meal.CENTER+look)
	g.eye.fov=angle
	await save_img(id,10)
func run():
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.ui.title=false
	g.ui.dot=false
	g.locked=true
	meal=preload("res://scripts/chapters/refectory.gd").new()
	meal.enter(g)
	await save_img("foodhall")
	g.ui.date_time=0.
	await snap("booths",Vector3(-.42,-.176,.042),Vector3(0,1.497,-5.497))
	await snap("along",Vector3(8.271,.012,-2.147),Vector3(-5.685,1.497,-5.657))
	await snap("sunny",Vector3(3.571,-.113,5.267),Vector3(-7.071,1.354,-1.163))
	await snap("window",Vector3(-7.182,-.317,-3.742),Vector3(-5.672,1.279,-5.699),52.)
	await snap("reader1",Vector3(.326,-.059,-4.658),Vector3(.522,1.275,-5.422),49.)
	await snap("dishdrop",Vector3(6.815,.012,5.646),Vector3(9.41,1.684,5.144))
	await snap("eastdoors",Vector3(3.313,.01,-.298),Vector3(9.44,1.591,-.9))
	await snap("bookmarks",Vector3(-.864,-.206,1.928),Vector3(-2.824,1.213,6.513),51.)
	for i in 3:
		meal.serve(i)
		meal.set_seat(i)
		var dest=meal.SEATS[i]
		await snap("meal"+str(i),Vector3(dest.x+.047,-.303,dest.z-.462),dest+Vector3(.017,.022,.022),39.76)
	meal.leave(g)
	print("CANTEEN_OK")
	await g.shutdown()
