extends CanvasLayer
# The first bell is typeset by the same hand as the UI, before the GLBs load.
# There is no progress bar or timed gate. Controls work on the first rendered frame.
var curtain
var lettering

func _ready():
	layer=60
	process_mode=Node.PROCESS_MODE_ALWAYS
	var visible_boot=DisplayServer.get_name()!="headless" and not ("--route" in OS.get_cmdline_user_args() or "--shots" in OS.get_cmdline_user_args() or "--check-saves" in OS.get_cmdline_user_args())
	if visible_boot:
		curtain=ColorRect.new()
		lettering=Label.new()
		curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
		curtain.material=ShaderMaterial.new()
		curtain.material.shader=preload("res://shaders/approaching.gdshader")
		add_child(curtain)
		curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var type=preload("res://scripts/ui/edition.gd").new()
		lettering.text="下一站，县中。"
		lettering.add_theme_font_override("font",type.hand)
		lettering.add_theme_font_size_override("font_size",34)
		lettering.add_theme_color_override("font_color",Color("edd9b7"))
		lettering.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		lettering.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		lettering.mouse_filter=Control.MOUSE_FILTER_IGNORE
		curtain.add_child(lettering)
		lettering.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		await RenderingServer.frame_post_draw
	# Do not insert a sibling while root is still setting itself up.
	call_deferred("arrive",visible_boot)

func arrive(visible_boot):
	var g=load("res://scripts/main.gd").new()
	g.name="AfterClass"
	get_tree().root.add_child(g)
	get_tree().current_scene=g
	if visible_boot:
		await RenderingServer.frame_post_draw
		var t=create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		t.tween_property(lettering,"modulate:a",0.,.26)
		t.tween_property(curtain,"modulate:a",0.,.82).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		# Waiting in this function would hold a reference to the tween if
		# the player quit on the very first frame of the title.
		t.finished.connect(queue_free,CONNECT_ONE_SHOT)
	else:queue_free()
