extends RefCounted
# A single keystroke goes to both halves. Reaching the threshold latches
# that half. The saved strips can be replayed without a scene or a viewport.
const SIDE=6
const DIR=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const ARROW=["↑","→","↓","←"]
const PLANS=[
	["##..g###.#.###.#..#..##.#..#..##s..#",
	 "#g...##..#.#...#..##.#..#..#####s..#"],
	["..s###.##.....#.#.#...#.#.##..#..g.#",
	 "##s.....###.....#..##.....#.###.g..#"]]
const FEET=[0,1]
const RESULT=["lend","bowl","clock","home","gate","bell"]
const COPY=["keep","give"]
const CUTS=["private","windows","pair"]

static func lane(page,side,id):
	return id>=0 and id<SIDE*SIDE and PLANS[page][side][id]!="#"

static func start(page):
	return Vector2i(PLANS[page][0].find("s"),PLANS[page][1].find("s"))

static func end_at(page,side):
	return PLANS[page][side].find("g")

static func lit(page,pair):
	return int(pair.x==end_at(page,0))+2*int(pair.y==end_at(page,1))

static func go(page,pair,d):
	var result=pair
	for i in FEET:
		var pos=pair[i]
		if end_at(page,i)==pos:continue
		var next=pos+DIR[d].x+DIR[d].y*SIDE
		var col=pos%SIDE+DIR[d].x
		if col>=0 and col<SIDE and lane(page,i,next):result[i]=next
	return result

# The last step of page 2 can be taken at the same instant. F always
# suggests an actual next move even after a player has gone off course.
static func solve(page,pair,same=false):
	if lit(page,pair)==3 or (same and lit(page,pair)!=0):return []
	var queue=[pair]
	var prev={pair:[]}
	var i=0
	while i<queue.size():
		var pos=queue[i]
		i+=1
		for d in 4:
			var q=go(page,pos,d)
			if prev.has(q):continue
			var l=lit(page,q)
			if same and l in [1,2]:continue
			prev[q]=[pos,d]
			if l==3:
				var route=[]
				while q!=pair:
					route.push_front(prev[q][1])
					q=prev[q][0]
				return route
			queue.append(q)
	return []

static func replay(page,strip):
	var p=start(page)
	for d in strip:p=go(page,p,d)
	return p

# Only remove closed walks on commit. There is no play-time move budget
# and undo always backs out exactly one key, including a detour.
static func strip_of(page,keys):
	var p=start(page)
	var out=PackedByteArray()
	var path=[p]
	for d in keys:
		p=go(page,p,d)
		var j=path.find(p)
		if j>=0:
			path.resize(j+1)
			out.resize(j)
		else:
			path.append(p)
			out.append(d)
	return out

static func valid(r):
	var strips=r.get("lab_keys",[])
	if not strips is Array or strips.size()>2:return false
	for page in strips.size():
		var strip=strips[page]
		if not strip is PackedByteArray or strip.is_empty() or strip.size()>SIDE*SIDE*SIDE*SIDE:return false
		var p=start(page)
		var seen={p:true}
		for d in strip:
			if d>=4:return false
			p=go(page,p,d)
			if seen.has(p):return false
			seen[p]=true
		var lights=lit(page,p)
		if not lights or ((page==1 or strips.size()==2) and lights!=3):return false
	if r.has("lab_copy") and (not (r.has("lab_keys") or r.has("send_17")) or r.lab_copy not in COPY):return false
	if r.has("lab_space") and (not r.lab_space is int or absi(r.lab_space)>4 or not (r.has("lab_keys") or r.has("lab_names"))):return false
	return true

static func result(r):
	var strips=r.get("lab_keys",[])
	if strips.is_empty():return "lend"
	if strips.size()==1:return RESULT[lit(0,replay(0,strips[0]))]
	var last=strips[1]
	var p=replay(1,last.slice(0,last.size()-1))
	return "bell" if lit(1,p)==0 else "gate"

static func screen(r):
	if not r.has("lab_copy"):return ""
	if r.lab_copy=="keep":return "private"
	if result(r) in ["bell","gate"]:return "pair"
	return "windows"
