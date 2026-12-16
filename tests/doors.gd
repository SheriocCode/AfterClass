extends SceneTree
# Return through all three doors with the companion on the centre line.
func _initialize():call_deferred("run")

func run():
	var g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.prefix="user://afterclass06_test_doors_"
	g.saves.preview(g,"longstreet")
	var route=preload("res://tests/route.gd").new()
	route.g=g
	route.tree=self
	route.second=true
	await process_frame
	await route.town_walk(false)
	await route.autumn_field(false)
	print("DOORS_PASS")
	await g.shutdown()
