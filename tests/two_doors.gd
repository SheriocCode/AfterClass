extends SceneTree
const Way=preload("res://scripts/play/two_doors.gd")
var steps=0

func inspect(page):
	var start=Way.start(page)
	var paths={start:[]}
	var todo=[start]
	var simultaneous=false
	while not todo.is_empty():
		var p=todo.pop_front()
		var moves=paths[p]
		var l=Way.lit(page,p)
		var trail=Way.solve(page,p)
		# Every reachable position, not just the original position, has a
		# solution. In particular a girl already home can't be moved again.
		assert(trail.size()<=45 and trail.is_empty()==(l==3))
		var q=p
		for d in trail:q=Way.go(page,q,d)
		assert(Way.lit(page,q)==3)
		for d in 4:
			var nxt=Way.go(page,p,d)
			steps+=1
			var lit=Way.lit(page,nxt)
			assert((l&lit)==l)
			if lit==3 and l==0:simultaneous=true
			assert(Way.replay(page,Way.strip_of(page,moves+[d]))==nxt)
			if not paths.has(nxt):
				paths[nxt]=moves+[d]
				todo.append(nxt)
	assert(simultaneous)
	return paths.size()

func route(id):
	var p=Way.start(0)
	if id=="lend":return []
	if id=="bowl":return [PackedByteArray([0,0,0,0,0,1,1])]
	if id=="clock":return [PackedByteArray([0,0,0,0,0,3])]
	var first=PackedByteArray(Way.solve(0,p))
	if id=="home":return [first]
	return [first,PackedByteArray(Way.solve(1,Way.start(1),id=="bell"))]

func _initialize():
	var states=inspect(0)+inspect(1)
	assert(Way.valid({}))
	for outcome in Way.RESULT:
		var r={"lab_keys":route(outcome)}
		assert(Way.valid(r) and Way.result(r)==outcome and Way.screen(r)=="")
		for cut in Way.COPY:
			r.lab_copy=cut
			assert(Way.valid(r))
			assert(Way.screen(r)==("private" if cut=="keep" else ("pair" if outcome in ["gate","bell"] else "windows")))
	var walk=route("gate")
	for malformed in [null,0,3.,{},[[]],[PackedByteArray()],[PackedByteArray([4])],[PackedByteArray([2])],[walk[0],PackedByteArray([3])],[walk[0],walk[1],walk[0]],[route("clock")[0],walk[1]]]:
		assert(not Way.valid({"lab_keys":malformed}))
	assert(not Way.valid({"lab_keys":[],"lab_copy":"other"}))
	assert(not Way.valid({"lab_copy":"give"}))
	assert(Way.valid({"send_17":true,"lab_copy":"give"}))
	assert(Way.valid({"lab_names":true,"lab_space":-1}))
	assert(not Way.valid({"lab_space":0}))
	assert(not Way.valid({"lab_keys":[],"lab_space":-6}))
	print("TWO_DOORS_PASS states=",states," moves=",steps," endings=",Way.RESULT.size(),"×",Way.COPY.size())
	quit()
