extends SceneTree
# Leaving a family book during the initial fade must not hold a Tween
# through a suspended coroutine. Exercise the real boot scene repeatedly.
func _initialize():call_deferred("test")

func test():
	assert("--photos" in OS.get_cmdline_user_args())
	for i in 2:
		assert(change_scene_to_file("res://scenes/main.tscn")==OK)
		for j in 10:await process_frame
		assert(current_scene.get_script()==preload("res://scripts/main.gd") and current_scene.ui.title)
		if DisplayServer.get_name()!="headless":assert(not get_processed_tweens().is_empty())
		if i==0:
			for j in 59:await process_frame
			assert(not root.has_node("Arriving"))
	print("TITLE_EXIT_PASS")
	await current_scene.shutdown()
