extends SceneTree
const Box=preload("res://scripts/play/grid_fish.gd")
var desk=Box.new()
var replay=Box.new()
var count=0
var endings=0
var links=0
var reached={}
var highest=0
var prizes=[]

func can_finish():
	if desk.used==Box.ALL:
		var prize=desk.prize()
		assert(desk.score[0]+desk.score[1]==6)
		var mark=desk.record()
		assert(replay.valid({"fish_by":prize,"fish_grid":mark}))
		assert(replay.cells==desk.cells and replay.owner==desk.owner)
		if prize not in prizes:prizes.append(prize)
		highest=maxi(highest,desk.score[0])
		endings+=1
		return
	var k=desk.used*64+desk.turn*16+desk.score[0]
	if reached.has(k):return
	reached[k]=1
	count+=1
	var h=desk.guide(desk.used,desk.turn)
	assert(desk.available(h[1]))
	var before=desk.record()
	var moves=Box.PICK if desk.turn==0 else [desk.best_reply(desk.used)]
	var measured=-100
	for i in moves:
		if not desk.available(i):continue
		var old=desk.turn
		var gain=desk.stroke(i)
		assert(gain in range(0,3))
		assert(desk.stroke(i)==-1)
		assert(desk.turn==(old if gain else 1-old))
		assert(desk.closed(desk.used)==desk.score[0]+desk.score[1])
		links+=1
		measured=maxi(measured,desk.guide(desk.used,desk.turn)[0]+(gain if old==0 else 0))
		can_finish()
		if old==Box.MINE:
			assert(desk.undo() and desk.record()==before)
		else:
			desk.reset(before[0],before[1])
			for n in before[2]:assert(desk.stroke(n)>=0)
	assert(measured==h[0])

func _initialize():
	for k in Box.COUNT:
		var p=Box.dots(k)
		assert(Box.between(p[0],p[1])==k and Box.between(p[1],p[0])==k)
	assert(Box.between(3,4)==-1 and Box.between(-1,2)==-1 and Box.between(6,6)==-1)
	for leaf in Box.SHEETS.size():
		for by in 2:
			desk.reset(leaf,by)
			highest=0
			prizes=[]
			reached.clear()
			var expect=desk.guide(desk.used,desk.turn)[0]
			can_finish()
			assert(prizes.size()==3 and highest==expect and highest>=4)
	assert(replay.valid({"fish_by":3}) and replay.valid({"paw_mark":0}) and replay.valid({}))
	for f in [{"fish_by":true},{"fish_by":-1},{"fish_by":4},{"fish_grid":[]},{"fish_by":2},{"paw_mark":3},{"paw_mark":1.5},{"fish_by":0,"fish_grid":[1,0,["a",0,1,2,3,4,5,6,7,8,9]]}]:
		assert(not replay.valid(f))
	print("BOXES_PASS ",count," desk states, ",links," moves, ",endings," final records, all names obtainable")
	quit()
