extends SceneTree
const Road=preload("res://scripts/play/rail_lines.gd")
const Story=preload("res://scripts/chapters/students_ticket.gd")
func _initialize():
	var rule=Road.new()
	var examples={}
	var tests=0
	assert(Road.check({}))
	for zone in 3:
		rule.clear()
		rule.shape(Road.SKEL[zone])
		assert(rule.region()==zone)
		for stop in 3:
			rule.wait_at(rule.pos(Road.STOPS[stop]))
			var state=rule.record()
			var r={"thumbbook":true,"rail_story":state}
			assert(Road.check(r) and rule.stop()==stop)
			var text=Story.later(r)
			assert(text==Story.NOTES[zone][stop] and not examples.has(text[0]))
			examples[text[0]]=true
			rule.raise_line(100)
			assert(rule.undo() and state==rule.record())
	for invalid in [{},null,true,-3,[],[[],true],[[],34],[rule.y,48],[rule.y,-1],[rule.y,3.5],[rule.y,false]]:
		assert(not Road.valid(invalid))
	var broken=rule.record()
	for col in Road.N:
		var keep=broken[0][col]
		for h in [-55,null,false,233.12,"340",810]:
			broken[0][col]=h
			assert(not Road.valid(broken))
		broken[0][col]=keep
	assert(not Road.check({"rail_story":rule.record()}) and not Road.check({"thumbbook":true}))
	for key in ["true",1,[1],null,false]:assert(not Road.check({"thumbbook":key,"rail_story":rule.record()}))
	for i in range(-4,32):
		for j in range(-4,32):
			for height in [0,250,396,480,640]:
				var p=Vector2(Road.across(Road.A+i),height)
				rule.begin(p)
				var q=Vector2(Road.across(Road.A+j),640-height)
				rule.trace(q)
				rule.wait_at(q)
				assert(Road.valid(rule.record()))
				assert(rule.y[0]==Road.EDGE and rule.y[-1]==Road.EDGE)
				assert(rule.previous.size()<=30)
				tests+=1
	print("RAIL_LINES_PASS ",tests," strokes, ",examples.size()," postcards")
	quit()
