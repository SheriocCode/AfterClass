extends RefCounted
# Keep chapter assembly independent of room construction. Tooling gets the
# exact same script, keys and provenance without instantiating a world.
const Book=preload("res://scripts/chapters/timetable.gd")
const SOURCES=[
	preload("res://scripts/chapters/line_7.gd"),
	preload("res://scripts/chapters/semester.gd"),
	preload("res://scripts/chapters/watch.gd"),
	preload("res://scripts/chapters/afterward.gd"),
	preload("res://scripts/chapters/morning.gd"),
	preload("res://scripts/chapters/pavilion.gd"),
	preload("res://scripts/chapters/report.gd"),
	preload("res://scripts/chapters/refectory.gd"),
	preload("res://scripts/chapters/saturday.gd"),
	preload("res://scripts/chapters/booth.gd"),
	preload("res://scripts/chapters/story.gd"),
	preload("res://scripts/chapters/second_half.gd"),
	preload("res://scripts/chapters/snow_walk.gd"),
	preload("res://scripts/chapters/night_study.gd"),
	preload("res://scripts/chapters/eve.gd"),
	preload("res://scripts/chapters/north_lane.gd"),
	preload("res://scripts/chapters/dormitory.gd"),
	preload("res://scripts/chapters/last_pe.gd"),
	preload("res://scripts/chapters/resale.gd"),
	preload("res://scripts/chapters/june.gd"),
	preload("res://scripts/play/memory.gd"),
	preload("res://scripts/play/backboard.gd"),
	preload("res://scripts/play/walk_form.gd")]

var lines={}
var points={}
var next={}
var origins={}
var landmarks={}
var extensions={}
var errors=[]

func add_table(table,owners,source,rows):
	for id in rows:
		if owners.has(id):
			errors.append("Duplicate %s in %s and %s"%[id,owners[id],source])
			continue
		owners[id]=source
		table[id]=rows[id].duplicate(true)

func load_chapters():
	# A preview cannot inherit another scene's changed targets or dialogue.
	for table in [lines,points,next,origins,landmarks,extensions]:table.clear()
	errors.clear()
	var more={}
	for unit in SOURCES:
		var source=unit.resource_path.trim_prefix("res://")
		var data=unit.get_script_constant_map()
		for key in ["TARGETS","SPOTS"]:add_table(points,landmarks,source,data.get(key,{}))
		for key in ["LINES","EXTRAS"]:add_table(lines,origins,source,data.get(key,{}))
		add_table(more,extensions,source,data.get("CONTINUATIONS",{}))
	for id in more:
		if lines.has(id):lines[id].append_array(more[id])
		else:errors.append("Unknown continuation "+id+" in "+extensions[id])
	var edges=Book.routes()
	for id in edges:next[id]=edges[id][0]
	for detail in errors:push_error(detail)
