extends SceneTree

const Work=preload("res://scripts/play/noon_work.gd")
const Text=preload("res://scripts/chapters/market_day.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
var plans=0
var valid=0
var spare=0
var swap_count=0

func layouts(arr):
	if arr.size()<4:
		for i in 6:
			if i not in arr:layouts(arr+[i])
		return
	plans+=1
	var prev=arr.duplicate()
	assert(Work.valid_seats(arr))
	var rules=Work.needs(arr)
	var clear=Work.free_window(arr)
	assert(clear==(1 not in arr))
	var twins=((arr[2]<3)==(arr[3]<3) and abs(arr[2]%3-arr[3]%3)==1)
	assert(rules==[arr[0] in [2,5],arr[1] in [0,3],twins])
	if not false in rules:
		valid+=1
		if clear:spare+=1
	var d={"noon_voice":"help","noon_seats":arr}
	assert(Work.result(d)==("teach" if clear else "carry"))
	assert(Work.marks(d).size()==1)
	assert(Text.new().seat_reply(d).size()>=3)
	for kid in 4:
		for to in 6:
			var next=Work.swap(arr,kid,to)
			assert(Work.valid_seats(next))
			assert(next[kid]==to and prev==arr)
			assert(Work.swap(next,kid,arr[kid])==arr)
			swap_count+=1

func samples():
	for short in [[],[0,1,2,3,4],[1,2,3],[0,1,2,2],[0,-1,2,3],[0,1,2,6],[0,1,2,.0],0,"",null]:
		assert(not Work.valid({"noon_seats":short}))
	for short in [0,-1.,[0,0,0],PackedByteArray(),PackedByteArray([100]),null]:
		assert(not Work.valid({"noon_stitch":short}))
	for key in ["noon_voice","noon_after","noon_count","noon_rank"]:
		for v in ["other",-.1,null,{},[0]]:
			assert(not Work.valid({key:v}),key)
	for n in [-1,10,25]:assert(not Work.valid({"noon_count":n}))
	for n in 10:assert(Work.valid({"noon_count":n}))
	assert(not Work.valid({"noon_rank":true}))
	assert(Work.valid({}) and Work.result({})=="guest")
	var trace=PackedByteArray()
	trace.resize(Work.POINTS)
	for x in 201:
		trace.fill(x)
		var d={"noon_stitch":trace}
		assert(Work.valid(d))
		var type="page" if x>=119 else ("spoons" if x<=81 else "fold")
		assert(Work.pocket(d)==type)
		assert(Work.result(d)=="guest")
		d.noon_voice="chalk"
		assert(Work.result(d)==("post" if type=="page" else "nap"))
		d.noon_voice="help"
		assert(Work.result(d)=="carry")
		d.noon_seats=[5,0,3,4]
		assert(Work.result(d)=="teach")
	trace[19]=201
	assert(not Work.valid_stitch(trace))
	for side in [-1,1]:
		for j in Work.POINTS:trace[j]=roundi(Work.CENTER+side*Work.width_at(j))
		assert(Work.pocket({"noon_stitch":trace})==("page" if side==1 else "spoons"))

func _initialize():
	layouts([])
	assert(plans==360 and spare>0 and spare<valid)
	samples()
	assert(Book.EXITS.noontable==["village","dorm","watchdesk"])
	assert(Book.EXITS.watchdesk==["noontable"] and Book.EXITS.clock_door==["noontable"])
	print("TABLE_RULES_PASS layouts=",plans," swaps=",swap_count," needs=",valid," spare=",spare," stitch=201")
	quit(0)
