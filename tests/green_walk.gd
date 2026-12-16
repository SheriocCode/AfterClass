extends SceneTree
# The side gate can be crossed twice while the companion follows.
func _initialize():call_deferred("run")

func run():
	var g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.prefix="user://afterclass06_test_gate_"
	g.saves.preview(g,"apricot")
	var route=preload("res://tests/route.gd").new()
	route.g=g
	route.tree=self
	route.second=not "--first" in OS.get_cmdline_user_args()
	await process_frame
	await route.walk(g.north.P.x-7.226,-5.417)
	await route.garden_walk()
	if route.second:
		await route.walk(g.north.P.x-.337,-5.389)
		await route.walk(g.north.P.x+.66,4.39)
		await route.interact("patch_knot")
		assert(g.north.land.beds.knot.visible)
	print("GATE_PASS ",g.read.patch_note)
	await g.shutdown()
