extends SceneTree
# Physical camera heights, including the walk down to the courtyard.
const World=preload("res://scripts/world/stone_path.gd")
const EYE=World.EYE
const P=World.P
var g
var bank
func _initialize():call_deferred("test")
func test():
	assert(DisplayServer.get_name()!="headless")
	g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.set_process_input(false)
	g.ui.title=false
	g.ui.visible=false
	bank=World.new()
	bank.enter(g)
	g.locked=true
	for lineup in [
		["low",.0,10.735,-.213,2.362,-2.24,67.],
		["steps",.417,-3.764,.0,5.102,-12.81,65.],
		["bank",-.081,6.978,-6.81,1.019,5.694,66.],
		["tie",3.361,6.327,3.194,.773,4.741,57.],
		["shoes",1.288,-15.056,4.788,4.978,-17.08,58.],
		["hill",-.288,-13.711,.06,4.691,-21.762,66.],
		["seeds",.493,-19.702,.225,3.899,-21.72,51.],
		["light",2.073,-14.418,2.418,2.782,-16.077,67.],
		["down",.091,-11.129,-.188,1.317,3.841,67.]
	]:
		g.place(P+Vector3(lineup[1],World.height(lineup[2])+EYE-1.58,lineup[2]),P+Vector3(lineup[3],lineup[4],lineup[5]))
		g.focusing=true
		g.eye.fov=lineup[6]
		for i in 7:
			bank.tick(g,.031)
			await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("res://.test/fair_"+lineup[0]+".png")==OK)
	bank.leave(g)
	print("FAIR_VIEWS_PASS")
	await g.shutdown()
