extends RefCounted
# Local letter in 2002. The shop weighed the envelope and both prints
# together first. In game the three enclosures have fixed measured weights.
const NAMES=["描图纸","校刊剪报","七路小册"]
const INITIAL=14
const WEIGHT=[2,5,8]
const VALUES=[1,2,4,6]
const STAMPS=["麻雀","槐花","白塔","石桥"]
const LIMIT=4
var extra=0
var stamps=[]
var history=[]

static func grams(bits):
	var sum=INITIAL
	for i in WEIGHT.size():
		if bits&(1<<i):sum+=WEIGHT[i]
	return sum

static func price(bits):
	return ceili(grams(bits)/20.)*6

static func value(stuck):
	var sum=0
	for n in stuck:sum+=VALUES[n]
	return sum

static func ready(bits,stuck):
	return price(bits)==value(stuck)

func state():
	return [extra,stamps.duplicate()]

func clear():
	extra=0
	stamps=[]
	history=[]

func hold():
	if history.size()>=64:history.pop_front()
	history.append(state())

func undo():
	if history.is_empty():return false
	var data=history.pop_back()
	extra=data[0]
	stamps=data[1]
	return true

func include(i):
	if i<0 or i>=WEIGHT.size():return
	hold()
	extra^=1<<i

func attach(n):
	if n<0 or n>=VALUES.size() or stamps.size()>=LIMIT:return false
	hold()
	stamps.append(n)
	return true

func lift(n):
	if n<0 or n>=stamps.size():return false
	hold()
	stamps.remove_at(n)
	return true

func change_due():
	return price(extra)-value(stamps)

func hint():
	# Find one safe edit, including overpayment and no more room.
	var left=change_due()
	if left==0:return 0
	for i in range(VALUES.size()-1,-1,-1):
		var v=VALUES[i]
		if left>=v and can_cover(left-v,LIMIT-stamps.size()-1):return i+1
	return -1

static func can_cover(left,room):
	if room<0 or left<0:return false
	if not left:return true
	for s in VALUES:
		if can_cover(left-s,room-1):return true
	return false

func lend():
	var change=hint()
	if change==0:return 0
	if change<0:lift(stamps.size()-1)
	else:attach(change-1)
	return change

static func explain(bits):
	var inside=[]
	for i in NAMES.size():
		if bits&(1<<i):inside.append(NAMES[i])
	return "两张相片" if inside.is_empty() else "、".join(inside)

static func valid(data):
	if not data is Array or data.size()!=2:return false
	if not data[0] is int or data[0]<0 or data[0]>=1<<WEIGHT.size():return false
	if not data[1] is Array or data[1].size()>LIMIT:return false
	for i in data[1]:
		if not i is int or i<0 or i>=VALUES.size():return false
	return ready(data[0],data[1])
