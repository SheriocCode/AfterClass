extends RefCounted
# A five by three case. Coordinates encode a piece's north-west corner
# and its clockwise quarter turns. No solver output goes into a save.
const COLS=5
const ROWS=3
const COUNT=6
const FULL=(1<<(COLS*ROWS))-1
const NAMES=["画夹","外套","毛巾包","茶叶蛋","铝饭盒","铅笔盒"]
const HOLD=["cloth","egg","box","pen"]
const SHAPE=[
	[Vector2i(0,0),Vector2i(1,0),Vector2i(2,0),Vector2i(0,1),Vector2i(1,1),Vector2i(2,1)],
	[Vector2i(0,0),Vector2i(1,0),Vector2i(0,1)],
	[Vector2i(0,0),Vector2i(1,0)],
	[Vector2i(0,0),Vector2i(1,0)],
	[Vector2i(0,0),Vector2i(1,0)],
	[Vector2i(0,0),Vector2i(1,0)]]
const IMPORTANT=2
const EMPTY=[-1,-1,-1,-1,-1,-1]
const PERIOD=COLS*ROWS
var parts=[]
var map=[]
var codes=[]
var state=[]
var history=[]
var proofs={}

func _init():
	for k in COUNT:
		var places={}
		var tile=SHAPE[k].duplicate()
		var turns=[]
		var valid_codes=[]
		for turn in 4:
			var extent=Vector2i.ZERO
			for p in tile:extent=extent.max(p)
			turns.append([extent+Vector2i.ONE,tile])
			for y in ROWS-extent.y:
				for x in COLS-extent.x:
					var code=encode(Vector2i(x,y),turn)
					var mask=0
					for p in tile:mask|=1<<index(Vector2i(x,y)+p)
					if not mask in places.values():valid_codes.append(code)
					places[code]=mask
			var rot=[]
			for p in tile:rot.append(Vector2i(extent.y-p.y,p.x))
			tile=rot
		map.append(places)
		parts.append(turns)
		codes.append(valid_codes)
	clear()

func clear():
	state=EMPTY.duplicate()
	history.clear()

static func index(p):
	return p.x+COLS*p.y

static func encode(p,rot):
	return rot*PERIOD+index(p)

static func corner(code):
	return Vector2i(code%COLS,(code%PERIOD)/COLS)

static func turn_of(code):
	return code/PERIOD

func size_of(k,turn):
	return parts[k][turn][0]

func bound(k,p,turn):
	var last=Vector2i(COLS,ROWS)-size_of(k,turn)
	return p.clamp(Vector2i.ZERO,last)

func occupied(board,except=-1):
	var mask=0
	for i in COUNT:
		if i!=except and board[i]!=-1:mask|=map[i][board[i]]
	return mask

func fits(k,code):
	return map[k].has(code) and not (map[k][code]&occupied(state,k))

func involved(index_in_case):
	for k in COUNT:
		if state[k]!=-1 and map[k][state[k]]&(1<<index_in_case):return k
	return -1

func keep(next):
	if state==next:return false
	if history.size()>=64:history.pop_front()
	history.append(state)
	state=next
	return true

func put(k,code):
	if code!=-1 and not fits(k,code):return false
	var next=state.duplicate()
	next[k]=code
	return keep(next)

func undo():
	if history.is_empty():return false
	state=history.pop_back()
	return true

func lap(board):
	if occupied(board)!=FULL:return -1
	var out=board.find(-1)
	return out if out>=IMPORTANT and board.count(-1)==1 else -1

func change(i):
	# After the case is full the four pairs have the same footprint.
	var rest=lap(state)
	if rest<0 or i<IMPORTANT or i==rest or i>=COUNT:return false
	var next=state.duplicate()
	next[rest]=next[i]
	next[i]=-1
	return keep(next)

func fill_at(mask,remaining) -> Variant:
	if remaining==0:return {} if mask==FULL else null
	var key=mask<<COUNT|remaining
	if proofs.has(key):return proofs[key]
	for k in COUNT:
		if not remaining&(1<<k):continue
		for code in codes[k]:
			if mask&map[k][code]:continue
			var result:Variant=fill_at(mask|map[k][code],remaining&~(1<<k))
			if result!=null:
				var answer=result.duplicate()
				answer[k]=code
				proofs[key]=answer
				return answer
		# Always start with the largest remaining shape.
		break
	proofs[key]=null
	return null

func plan(board,leave):
	if board[leave]!=-1:return []
	var rest=0
	for k in COUNT:
		if k!=leave and board[k]==-1:rest|=1<<k
	var result:Variant=fill_at(occupied(board),rest)
	if result==null:return []
	var copy=board.duplicate()
	for k in result:copy[k]=result[k]
	return copy

func closest(leave=-1):
	# Keep as many hand-placed things as possible. There are only 6.
	var keep_mask=0
	for i in COUNT:
		if state[i]!=-1:keep_mask|=1<<i
	for moved in COUNT+1:
		for remove in 1<<COUNT:
			if remove&keep_mask!=remove:continue
			var work=state.duplicate()
			var count=0
			for i in COUNT:
				if remove&(1<<i):
					work[i]=-1
					count+=1
			if count!=moved:continue
			for i in range(IMPORTANT,COUNT):
				if leave>=0 and i!=leave:continue
				var possible=plan(work,i)
				if not possible.is_empty():return possible
	return []

func guide():
	var answer=closest()
	if answer.is_empty() or answer==state:return []
	for i in COUNT:
		if state[i]!=-1 and state[i]!=answer[i]:return [i,-1]
	for i in COUNT:
		if state[i]!=answer[i]:return [i,answer[i]]
	return []

func valid(data):
	if not data is Array or data.size()!=COUNT:return false
	var mask=0
	for k in COUNT:
		var code=data[k]
		if not code is int:return false
		if code==-1:continue
		if not map[k].has(code) or (mask&map[k][code]):return false
		mask|=map[k][code]
	return lap(data)>=IMPORTANT
