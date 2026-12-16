extends SceneTree
const Case=preload("res://scripts/play/bag_tiles.gd")
const Mail=preload("res://scripts/play/local_stamps.gd")
var bag=Case.new()
var letters=Mail.new()
var samples=0
var complete=[0,0,0,0]
var covers={}
var postal=0
var sets=0

func _initialize():call_deferred("test")

func check_help(from):
	bag.state=from.duplicate()
	bag.history.clear()
	var seen=[]
	for i in 13:
		if bag.lap(bag.state)>=0:break
		assert(not bag.state in seen,"Repeated suitcase suggestion")
		seen.append(bag.state)
		var hint=bag.guide()
		assert(hint.size()==2 and bag.put(hint[0],hint[1]))
	assert(bag.valid(bag.state))
	while not bag.history.is_empty():assert(bag.undo())
	assert(bag.state==from)
	sets+=1

func enumerate_cases(row,mask,i):
	if i>=Case.COUNT:
		if mask==Case.FULL:
			assert(bag.valid(row))
			var x=bag.lap(row)
			complete[x-Case.IMPORTANT]+=1
		return
	var key=(mask*Case.COUNT+i)<<Case.HOLD.size()
	for j in range(Case.IMPORTANT,i):
		if row[j]<0:key+=1<<(j-Case.IMPORTANT)
	if covers.has(key):return
	covers[key]=true
	if samples%91==0:check_help(row)
	samples+=1
	enumerate_cases(row.duplicate(),mask,i+1)
	for code in bag.codes[i]:
		var bits=bag.map[i][code]
		if bits&mask:continue
		var leaf=row.duplicate()
		leaf[i]=code
		enumerate_cases(leaf,mask|bits,i+1)

func letter(bits,tickets):
	letters.extra=bits
	letters.stamps=tickets.duplicate()
	letters.history=[]
	var original=letters.state()
	var due=Mail.price(bits)
	assert(Mail.valid(original)==(Mail.value(tickets)==due))
	for j in Mail.LIMIT*2+1:
		if letters.lend()==0:break
	assert(Mail.valid(letters.state()))
	while not letters.history.is_empty():assert(letters.undo())
	assert(letters.state()==original)
	postal+=1
	if tickets.size()<Mail.LIMIT:
		for n in Mail.VALUES.size():letter(bits,tickets+[n])

func test():
	for row in [null,22,false,[],[0,1,2,3,4,5],Case.EMPTY,[0,2,3,4,5,-1],[false,-1,-1,-1,-1,-1],[-1,49,-1,-1,-1,-1]]:
		assert(not bag.valid(row))
	for i in Case.COUNT:
		for code in bag.map[i]:
			var mask=0
			var rot=Case.turn_of(code)
			for pt in bag.parts[i][rot][1]:mask|=1<<Case.index(Case.corner(code)+pt)
			assert(mask==bag.map[i][code])
			assert((mask&~Case.FULL)==0)
			var row=Case.EMPTY.duplicate()
			row[i]=code
			check_help(row)
	for leave in range(Case.IMPORTANT,Case.COUNT):
		bag.clear()
		var row=bag.plan(bag.state,leave)
		assert(bag.valid(row) and bag.lap(row)==leave)
		assert(bag.keep(row))
		for next in range(Case.IMPORTANT,Case.COUNT):
			if next==leave:continue
			assert(bag.change(next) and bag.lap(bag.state)==next and bag.valid(bag.state))
			assert(bag.undo() and bag.state==row)
		print("CASE ",leave," ",row)
	enumerate_cases(Case.EMPTY,0,0)
	assert(complete.all(func(n):return n>0))
	for row in [null,"",true,[],[-1,[]],[8,[3]],[3,[]],[1,"a"],[4,[9]],[true,[3]],[4,[2,3,false]],[0,[0,0,0,0,1]],[0,[1,1,-1]]]:
		assert(not Mail.valid(row))
	for bits in 8:letter(bits,[])
	assert(postal==2728 and Mail.price(3)==12 and Mail.price(2)==6)
	print("STATION_RULES_PASS ",samples," luggage subproblems, ",sets," help paths, ",postal," postage states")
	quit()
