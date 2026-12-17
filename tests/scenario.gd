extends SceneTree
const Audit=preload("res://tools/plot_index.gd")

var rejected_count=0

func rejected(changed,expected):
	rejected_count+=1
	var s=Audit.Scenario.new()
	s.load_chapters()
	changed.call(s)
	var audit=Audit.new()
	assert(not audit.check(s) and audit.failures.any(func(m):return m.contains(expected)),str(audit.failures))

func _initialize():
	var audit=Audit.new()
	var s=Audit.Scenario.new()
	s.load_chapters()
	audit.check(s)
	if not audit.failures.is_empty():
		for fail in audit.failures:push_error(fail)
		quit(1)
		return
	# Verify that the build fails closed for the regressions we have seen.
	rejected(func(b):b.add_table(b.lines,b.origins,"test",{"stapler":["远然|同名"]}),"Duplicate")
	rejected(func(b):b.lines["stapler"]=[["去","不去","missing_scene","village"]],"Dangling choice")
	rejected(func(b):b.lines["newmate"]=["!missing_call"],"Unknown cue")
	rejected(func(b):b.lines["seat"]=["远然/写偏了"],"speaker|text")
	rejected(func(b):b.next["apricot"]="snack","Wrong default")
	rejected(func(b):b.points.erase("dorm"),"No action point")
	rejected(func(b):b.anchors.erase("still_drawing"),"Unknown reply anchor")
	rejected(func(b):b.lines.goodbye.erase(b.anchors.still_drawing[1]),"Lost or repeated line")
	rejected(func(b):b.lines.plan_carry.pop_back(),"cannot rejoin summer")
	rejected(func(b):b.lines.lastglass.erase("!end"),"replace the end")
	rejected(func(b):b.lines.terminal.erase("!lab_walk"),"Wrong keyboard")
	rejected(func(b):b.lines.lab_keep.pop_back(),"No bell after")
	rejected(func(b):b.lines.clock_school.erase("!clock_loose"),"Missing reset")
	rejected(func(b):b.lines.bell_unhook.erase("!clock_back"),"Watchmaker cue")
	rejected(func(b):b.lines.plan_nap.erase("!clock_nap"),"Watchmaker cue")
	rejected(func(b):b.lines.rain_meet.erase("!rain_meet"),"Unwritten promise")
	rejected(func(b):b.lines.rain_mail.erase("!coach_post"),"Unwritten promise")
	rejected(func(b):b.lines.rain_meet.append("!adult_day"),"Unwritten promise")
	rejected(func(b):b.lines.mailbox.erase("!adult_day"),"Unreturned from rain")
	rejected(func(b):b.lines.sendoff.erase("!coach_board"),"Missing coach at the platform")
	rejected(func(b):b.lines.sendoff.erase("!coach_roll"),"Lost departure")
	rejected(func(b):b.lines.weigh.erase("!coach_weigh"),"Lost station game")
	rejected(func(b):b.next.pack_bag="lastdesk","Station activity replaced departure")
	rejected(func(b):b.lines.eaves.back()[3]="clock_door","Two promises")
	rejected(func(b):b.lines.eaves.erase("!rain_start"),"Broken shelter")
	rejected(func(b):b.lines.thumbbook.erase("!leaf_begin"),"Missing ticket book")
	rejected(func(b):b.next.thumbbook="lastglass","Ticket book cannot")
	rejected(func(b):b.lines.lantern.erase("!glass_show"),"Missing lantern entry")
	rejected(func(b):b.next.lantern="door","must return to the lectern")
	for branch in ["at_work","same_bus"]:
		rejected(func(b):b.lines[branch].erase("!village_day"),"July invitation bypasses the bridge")
	rejected(func(b):b.lines.lane_knock.erase("!lane_tap"),"Missing family action")
	rejected(func(b):b.lines.lane_line.append("姑姑|等一下。"),"Choice discards the lines after")
	rejected(func(b):b.lines.lane_end.append("远然|等一下。"),"Stray dialogue after")
	rejected(func(b):b.lines.town_sandal.erase("!creek_day"),"Broken creek crossing")
	rejected(func(b):b.lines.waterlane.erase("!creek_back"),"Broken creek crossing")
	rejected(func(b):b.next.waterlane="backhill","Goose lane must return to the bench")
	rejected(func(b):b.lines.creek_leafboat.erase("!creek_float"),"No current under leaf")
	var clean=Audit.Scenario.new()
	clean.load_chapters()
	s.points["girl"][0]=Vector3.ZERO
	s.lines["looseleaf"].clear()
	assert(not clean.lines["looseleaf"].is_empty() and clean.points["girl"][0]!=Vector3.ZERO)
	print("SCENARIO_PASS ",rejected_count," mutations and guest isolation")
	quit()
