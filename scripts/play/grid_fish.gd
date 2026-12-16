extends RefCounted
# Three columns, two rows. Horizontal sides 0..8, verticals 9..16.
# The six faded lines on each leaf are strokes from a previous recess.
const COUNT=17
const ALL=(1<<COUNT)-1
const SHEETS=[[0,5,7,10,12,13],[1,5,7,9,10,16],[0,1,3,7,12,13]]
const SIDES=[[0,3,9,10],[1,4,10,11],[2,5,11,12],[3,6,13,14],[4,7,14,15],[5,8,15,16]]
const PICK=[7,13,1,11,6,12,16,9,4,15,0,3,2,14,8,10,5]
const NAMES=["星期天","加餐","星期天加餐",""]
const MINE=0
const HERS=1
const BOTH=2
const PAW=3
var edge_masks=[]
var reward=PackedByteArray()
var visited=PackedByteArray()
var forecast={}
var memo={}
var used=0
var turn=0
var score=[0,0]
var layout=0
var opening=0
var order=[]
var owner=[]
var cells=[]

func _init():
	for row in SIDES:edge_masks.append(merge(row))
	reward.resize(ALL+1)
	visited.resize(ALL+1)
	reset(0,0)

static func merge(lines):
	var m=0
	for i in lines:m|=1<<i
	return m

static func dots(edge):
	if edge<9:
		var n=edge+edge/3
		return [n,n+1]
	return [edge-9,edge-5]

static func between(a,b):
	if a==b or a<0 or a>=12 or b<0 or b>=12:return -1
	var lo=mini(a,b)
	if absi(a-b)==4:return lo+9
	if absi(a-b)==1 and a/4==b/4:return lo-lo/4
	return -1

func reset(leaf,side):
	layout=leaf
	opening=side
	used=merge(SHEETS[layout])
	turn=opening
	order=[]
	owner=[]
	cells=[]
	owner.resize(COUNT)
	owner.fill(-1)
	cells.resize(6)
	cells.fill(-1)
	score=[0,0]

func closed(mask):
	if not visited[mask]:
		var n=0
		for sides in edge_masks:
			if mask&sides==sides:n+=1
		visited[mask]=1
		reward[mask]=n
	return int(reward[mask])

func available(i):
	return i>=0 and i<COUNT and not (used&(1<<i))

func stroke(i):
	if not available(i):return -1
	used|=1<<i
	owner[i]=turn
	order.append(i)
	var gain=0
	for c in cells.size():
		if cells[c]<0 and used&edge_masks[c]==edge_masks[c]:
			cells[c]=turn
			score[turn]+=1
			gain+=1
	if not gain:turn=1-turn
	return gain

func undo():
	# Go back to the start of my last decision, even if she drew a chain.
	var last=order.size()-1
	while last>=0 and owner[order[last]]!=MINE:last-=1
	if last<0:return false
	var save=order.slice(0,last)
	reset(layout,opening)
	for i in save:stroke(i)
	return true

func best_reply(mask):
	if forecast.has(mask):return forecast[mask]
	var best=-1
	var top=-999
	var now=closed(mask)
	for e in PICK:
		if (1<<e)&mask:continue
		var after=mask|(1<<e)
		var gain=closed(after)-now
		# She takes any free fish, then avoids giving away pairs. The
		# preference among ties is the order she scans from her seat.
		var reply=0
		if gain==0:
			for n in COUNT:
				if not after&(1<<n):reply=maxi(reply,closed(after|(1<<n))-now)
		var priority=gain*100-10*reply
		if priority>top:
			top=priority
			best=e
	forecast[mask]=best
	return best

func guide(mask,side):
	# Exact best response against this particular desk mate. Nothing here
	# reads future choices, mutates a board, or writes the answer into a save.
	if mask==ALL:return [0,-1]
	var key=2*mask+side
	if memo.has(key):return memo[key]
	var moves=PICK if side==MINE else [best_reply(mask)]
	var best=[-1,-1]
	var have=closed(mask)
	for i in moves:
		if (1<<i)&mask:continue
		var after=mask|(1<<i)
		var gain=closed(after)-have
		var value=guide(after,side if gain else 1-side)[0]+(gain if side==MINE else 0)
		if value>best[0]:best=[value,i]
	memo[key]=best
	return best

func prize():
	if used!=ALL:return -1
	return BOTH if score[0]==score[1] else (MINE if score[0]>score[1] else HERS)

func record():
	return [layout,opening,order.duplicate()]

func load_game(row):
	if not row is Array or row.size()!=3 or not row[0] is int or not row[1] is int or not row[2] is Array:return false
	var leaf=row[0]
	if leaf<0 or leaf>=SHEETS.size() or row[1] not in [0,1] or row[2].size()!=COUNT-SHEETS[leaf].size():return false
	reset(leaf,row[1])
	for i in row[2]:
		if not i is int or stroke(i)<0:return false
	return used==ALL

static func title(facts):
	return NAMES[facts.fish_by] if facts.has("fish_by") else ""

func valid(facts):
	if facts.has("paw_mark") and (not facts.paw_mark is int or facts.paw_mark<0 or facts.paw_mark>2):return false
	if not facts.has("fish_by"):return not facts.has("fish_grid")
	if not facts.fish_by is int or facts.fish_by<0 or facts.fish_by>PAW:return false
	if facts.fish_by==PAW:return not facts.has("fish_grid")
	return load_game(facts.get("fish_grid")) and prize()==facts.fish_by
