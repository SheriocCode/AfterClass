extends SceneTree
# Collision proof through both openings and back the way we came.
func _initialize():call_deferred("run")

func run():
	var g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.prefix="user://afterclass06_test_steamer_"
	var route=preload("res://tests/route.gd").new()
	route.g=g
	route.tree=self
	route.second="--second" in OS.get_cmdline_user_args()
	g.saves.preview(g,"homebus" if route.second else "apricot")
	await process_frame
	await route.walk(g.north.P.x-6.21,-5.441)
	await route.across_threshold()
	await g.shutdown()
