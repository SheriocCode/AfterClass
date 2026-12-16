extends SceneTree
# Travel across the join in both directions and return to the original row.
func _initialize():call_deferred("run")

func run():
	var g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.prefix="user://afterclass06_test_trail_"
	g.saves.preview(g,"backhill")
	var route=preload("res://tests/route.gd").new()
	route.g=g
	route.tree=self
	route.second="--second" in OS.get_cmdline_user_args()
	await process_frame
	await route.autumn_field(false)
	print("BOTH_WAYS_PASS ",route.second)
	await g.shutdown()
