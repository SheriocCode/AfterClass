extends RefCounted
# A continuous pencil stroke, sampled at the 25 places at which a foot
# can land. Only these heights and the chosen meeting frame travel in a save.
const SIZE=Vector2(1120,640)
const STEP=18.75
const START=84.
const EDGE=396
const A=12
const B=36
const N=B-A+1
const LAST=48
const SLOPE=24
const ROOF=186
const ROAD=538
const STOPS=[8,24,42]
const SKEL=[-156,0,122]
const HIGH=322
const LOW=451
var y=[]
var meet=24
var previous=[]
var from=-1
var draft=[]
var drawn=false

func clear():
	y=[]
	y.resize(N)
	y.fill(EDGE)
	meet=24
	drawn=false
	draft=[]
	from=-1
	previous=[]

func _init():clear()

static func valid(record):
	if not record is Array or record.size()!=2 or not record[0] is Array:return false
	if not record[1] is int or record[1]<1 or record[1]>LAST-1:return false
	var heights=record[0]
	if heights.size()!=N:return false
	for i in N:
		if not heights[i] is int or heights[i]<ROOF or heights[i]>ROAD:return false
		if i>0 and absi(heights[i]-heights[i-1])>SLOPE:return false
	return heights[0]==EDGE and heights[-1]==EDGE

static func check(r):
	if not r.has("rail_story"):return not r.has("thumbbook")
	return r.get("thumbbook") is bool and r.thumbbook and valid(r.rail_story)

func set_story(state):
	clear()
	y=state[0].duplicate()
	meet=state[1]
	drawn=true

func record():return [y.duplicate(),meet]

static func district(heights):
	var total=0
	for i in range(8,17):total+=heights[i]
	return 0 if total<HIGH*9 else (2 if total>LOW*9 else 1)

static func station(m):return 0 if m<A else (2 if m>B else 1)

func region():return district(y)
func stop():return station(meet)

static func locate(x):return clampi(roundi((x-START)/STEP),0,LAST)
static func across(i):return START+STEP*i
func level(f):
	var n=clampf(f-A,0.,N-1.)
	var j=floori(n)
	return lerpf(y[j],y[mini(j+1,N-1)],n-j)
func pos(f):return Vector2(across(f),level(f))

func save_line():
	from=-1
	if previous.size()==30:previous.pop_front()
	previous.append([y.duplicate(),drawn])

func undo():
	if previous.is_empty():return false
	var p=previous.pop_back()
	y=p[0]
	drawn=p[1]
	from=-1
	return true

func shape(lift):
	# Keyboard and mouse use the same limits, including the two fixed ends.
	save_line()
	for i in N:y[i]=roundi(EDGE+lift*sin(PI*i/(N-1)))
	settle()

func raise_line(amount):
	save_line()
	for i in N:y[i]+=roundi(amount*sin(PI*i/(N-1)))
	settle()

func settle():
	y[0]=EDGE
	y[N-1]=EDGE
	for i in range(1,N-1):y[i]=clampi(y[i],maxi(ROOF,y[i-1]-SLOPE),mini(ROAD,y[i-1]+SLOPE))
	for i in range(N-2,0,-1):y[i]=clampi(y[i],y[i+1]-SLOPE,y[i+1]+SLOPE)
	drawn=true

func begin(p):
	save_line()
	draft=[]
	draft.resize(N)
	draft.fill(-1)
	draft[0]=EDGE
	draft[-1]=EDGE
	trace(p)

func trace(p):
	# Either direction, missing mouse samples and dragging back over a crease
	# are all allowed. An unfinished stroke is tied to the opposite nail.
	var i=clampi(locate(p.x)-A,1,N-2)
	var h=clampi(roundi(p.y),ROOF,ROAD)
	if from>0 and from!=i:
		for j in range(mini(from,i)+1,maxi(from,i)):
			draft[j]=roundi(lerpf(draft[from],h,(j-from)/float(i-from)))
	from=i
	draft[i]=h
	var end=0
	for j in range(1,N):
		if draft[j]<0:continue
		for k in range(end+1,j+1):y[k]=roundi(lerpf(draft[end],draft[j],(k-end)/float(j-end)))
		end=j
	settle()

func wait_at(p):
	meet=clampi(locate(p.x),1,LAST-1)
