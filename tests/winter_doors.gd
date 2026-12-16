extends SceneTree
# Walk from the gate, through the room and back out to the lights.
func _initialize():call_deferred("run")

func run():
	var g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	current_scene=g
	g.testing=true
	g.saves.prefix="user://afterclass06_test_yard_walk_"
	g.saves.preview(g,"northyard")
	var route=preload("res://tests/route.gd").new()
	route.g=g
	route.tree=self
	route.second="--second" in OS.get_cmdline_user_args()
	var quick="--quick" in OS.get_cmdline_user_args()
	await process_frame
	await route.snow_visit(quick)
	await route.walk(2299.516,1.079)
	await route.interact("snowcut")
	assert(g.read.eve_petals==(8 if route.second else 2) and g.eve.ringing)
	await route.walk(2300.764,1.1)
	await route.walk(2300.764,-.971)
	await route.interact("nightline")
	assert(g.read.eve_message==("call" if route.second else "note") and g.eve.lit)
	await route.walk(2302.18,-1.1)
	await route.interact("firelight")
	await route.eat_in_yard(quick)
	print("WINTER_DOORS_PASS")
	await g.shutdown()
