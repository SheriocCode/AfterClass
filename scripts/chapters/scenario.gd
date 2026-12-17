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
	preload("res://scripts/chapters/computer_class.gd"),
	preload("res://scripts/chapters/report.gd"),
	preload("res://scripts/chapters/refectory.gd"),
	preload("res://scripts/chapters/saturday.gd"),
	preload("res://scripts/chapters/booth.gd"),
	preload("res://scripts/chapters/story.gd"),
	preload("res://scripts/chapters/before_snow.gd"),
	preload("res://scripts/chapters/small_light.gd"),
	preload("res://scripts/chapters/cat_essay.gd"),
	preload("res://scripts/chapters/second_half.gd"),
	preload("res://scripts/chapters/snow_walk.gd"),
	preload("res://scripts/chapters/night_study.gd"),
	preload("res://scripts/chapters/eve.gd"),
	preload("res://scripts/chapters/snow_day.gd"),
	preload("res://scripts/chapters/last_bowl.gd"),
	preload("res://scripts/chapters/market_day.gd"),
	preload("res://scripts/chapters/clock_street.gd"),
	preload("res://scripts/chapters/north_lane.gd"),
	preload("res://scripts/chapters/garden.gd"),
	preload("res://scripts/chapters/behind_gate.gd"),
	preload("res://scripts/chapters/blue_day.gd"),
	preload("res://scripts/chapters/noodle_day.gd"),
	preload("res://scripts/chapters/fair_day.gd"),
	preload("res://scripts/chapters/town_day.gd"),
	preload("res://scripts/chapters/first_milk.gd"),
	preload("res://scripts/chapters/creek_day.gd"),
	preload("res://scripts/chapters/three_oclock.gd"),
	preload("res://scripts/chapters/field_day.gd"),
	preload("res://scripts/chapters/upper_path.gd"),
	preload("res://scripts/chapters/sundown.gd"),
	preload("res://scripts/chapters/before_boarding.gd"),
	preload("res://scripts/chapters/late_summer.gd"),
	preload("res://scripts/chapters/byway.gd"),
	preload("res://scripts/chapters/one_inch.gd"),
	preload("res://scripts/chapters/two_spoons.gd"),
	preload("res://scripts/chapters/dormitory.gd"),
	preload("res://scripts/chapters/borrowed_oven.gd"),
	preload("res://scripts/chapters/second_landing.gd"),
	preload("res://scripts/chapters/last_pe.gd"),
	preload("res://scripts/chapters/resale.gd"),
	preload("res://scripts/chapters/graduation.gd"),
	preload("res://scripts/chapters/june.gd"),
	preload("res://scripts/chapters/rain_walk.gd"),
	preload("res://scripts/chapters/first_coach.gd"),
	preload("res://scripts/chapters/students_ticket.gd"),
	preload("res://scripts/play/memory.gd"),
	preload("res://scripts/play/backboard.gd"),
	preload("res://scripts/play/walk_form.gd")]

var lines={}
var points={}
var next={}
var origins={}
var landmarks={}
var extensions={}
var anchors={}
var errors=[]

func add_table(table,owners,source,rows):
	for id in rows:
		if owners.has(id):
			errors.append("Duplicate %s in %s and %s"%[id,owners[id],source])
			continue
		owners[id]=source
		table[id]=rows[id].duplicate(true)

func index_cues():
	# A single named row can be edited without changing anyone's callback.
	# Expand it once, before previews and conditional insertions, so the
	# runtime still owns an ordinary array of strings and choices.
	for scene in lines:
		var rows=lines[scene]
		for i in rows.size():
			var mark=rows[i]
			if not mark is Dictionary:continue
			if mark.size()!=1 or not mark.keys()[0] is String or not mark.values()[0] is String:
				errors.append("Bad reply anchor in "+scene+" at "+str(i))
				continue
			var id=mark.keys()[0]
			var line=mark[id]
			if not id.is_valid_identifier() or anchors.has(id) or line.begins_with("!"):
				errors.append("Bad or repeated anchor "+id+" in "+scene)
				continue
			anchors[id]=[scene,line]
			rows[i]=line

func anchor(timeline,id):
	if not anchors.has(id):
		push_error("Unknown dialogue anchor "+id)
		return -1
	var offset=timeline.find(anchors[id][1])
	if offset<0:push_error("Missing dialogue anchor "+id+" in "+anchors[id][0])
	return offset

func load_chapters():
	# A preview cannot inherit another scene's changed targets or dialogue.
	for table in [lines,points,next,origins,landmarks,extensions,anchors]:table.clear()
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
	index_cues()
	var edges=Book.routes()
	for id in edges:next[id]=edges[id][0]
	for detail in errors:push_error(detail)
