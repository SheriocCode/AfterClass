extends RefCounted
# Reflection in the two diagonals. A ray can return to a previously visited
# mirror from another direction. Only a repeated edge closes a circuit.
const SIDE=Vector2(1360,765)
const FIVE=[Vector2i(3,3),Vector2i(3,1),Vector2i(3,5),Vector2i(7,5),Vector2i(7,3)]
const OBJECTS=[[Vector2i(6,4)],[Vector2i(3,5),Vector2i(3,2),Vector2i(7,2),Vector2i(7,4)],FIVE]
const SOURCE=[Vector2i(1,4),Vector2i(1,5),Vector2i(1,3)]
const END=[[Vector2i(6,1)],[Vector2i(11,4)],[Vector2i(11,1),Vector2i(11,3),Vector2i(11,5)]]
const SIGN=[["搪瓷缸"],["花衬衫"],["账房","门房","车棚"]]
const OPEN=[1,9,26]
const CHIP=3
const LAST=2
const COVER=32
const WINDOWS=[
	"妈！下班了。","王姨，我来接班。","等我给车铃画个把儿。"]

static func xy(pt):
	return Vector2(128,102)+Vector2(pt)*92.

static func chip(page,bits):
	return page==LAST and (bits&COVER)!=0

static func turn(bits,i):
	# Turning a raised corner also lays the foil back on the plate.
	return (bits&~COVER) if i==CHIP and bits&COVER else (bits^(1<<i))

static func ray(page,bits):
	var cursor=SOURCE[page]
	var v=Vector2i.RIGHT
	var trail=[cursor]
	var seen={}
	var last=-1
	var end=-1
	var closed=false
	while true:
		cursor+=v
		end=END[page].find(cursor)
		if end>=0 or cursor.x<0 or cursor.x>12 or cursor.y<0 or cursor.y>6:break
		var i=OBJECTS[page].find(cursor)
		if i<0 or (i==CHIP and chip(page,bits)):continue
		var mark=Vector3i(i,v.x,v.y)
		if seen.has(mark):
			closed=true
			break
		seen[mark]=true
		last=i
		trail.append(cursor)
		v=Vector2i(v.y,v.x)*(1 if (bits&(1<<i)) else -1)
	trail.append(cursor)
	return {"path":trail,"end":end,"last":last,"closed":closed}

static func count(page):
	return 1<<(OBJECTS[page].size()+int(page==LAST))

static func help(page,bits,want):
	# Search the reachable moves, including re-seating the loose shard.
	# Return the first gesture only. The player still chooses where to stop.
	var queue=[[bits,-1]]
	var seen={bits:true}
	while not queue.is_empty():
		var next=queue.pop_front()
		var mask=next[0]
		if ray(page,mask).end==want:return next[1]
		for i in OBJECTS[page].size()+int(page==LAST):
			var b=turn(mask,i)
			if seen.has(b):continue
			seen[b]=true
			queue.append([b,i if next[1]<0 else next[1]])
	return -2

static func picked(reading):
	var marks=reading.get("glass_path",[])
	if not marks is Array or marks.size()!=3:return -1
	for page in 3:
		var mask=marks[page]
		if not mask is int or mask<0 or mask>=count(page):return -1
		var end=ray(page,mask).end
		if end<0:return -1
		if page==LAST:return end
	return -1
