extends SceneTree
# No hand-authored list can cover the folded-edge combinations people can leave on the glass.
const Paper=preload("res://scripts/play/rosette.gd")
func _initialize():
	var cuts=Paper.ZERO.duplicate()
	var count=1<<(2*cuts.size())
	for index in count:
		var n=index
		for j in cuts.size():
			cuts[j]=n&3
			n=n>>2
		var poly=Paper.edge(cuts)
		if Geometry2D.triangulate_polygon(poly).is_empty():
			push_error("Torn paper "+str(cuts))
			quit(1)
			return
	print("EIGHTHS_PASS ",count)
	quit()
