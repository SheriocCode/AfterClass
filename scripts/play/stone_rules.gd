extends RefCounted
# Two nearly round fruit stones on sandstone. One shot is a velocity in m/s.
# The same fixed step runs on the slab, when opening a save and in the album.
const STEP=1./120.
const R=.0208
const BOUNDS=Vector2(.512,.279)
const START=[Vector2(-.428,.142),Vector2(-.385,-.162)]
const END=Vector2(.321,-.046)
const GATE=.119
const BOLT=Vector2(-.054,.078)
const CAP=.048
const FRICTION=1.138
const REBOUND=.62
const LIMIT=.933
const TURNS=6
var p=START.duplicate()
var v=[Vector2.ZERO,Vector2.ZERO]
var theta=[-.231,.36]
var hits=0
var hit=.0
var moving=false

static func home(at):
	return at.distance_to(END)<GATE

static func valid(moves,complete):
	if not moves is Array or moves.is_empty() or moves.size()>TURNS:return false
	for shot in moves:
		if not shot is Vector2 or not shot.is_finite() or shot.length()>LIMIT+.0001:return false
	return moves.size()==TURNS if complete else moves.size()<TURNS

static func aim(at,goal):
	var d=goal-at
	return d.normalized()*minf(LIMIT,sqrt(2.*d.length()*FRICTION))

func shoot(i,speed):
	v[i]=speed.limit_length(LIMIT)
	moving=true

func wall(i,normal):
	var along=v[i].dot(normal)
	if along<.0:
		v[i]-=(1.+REBOUND)*along*normal
		hit=maxf(hit,-along)

func step():
	hit=.0
	if not moving:return
	for i in 2:
		var next=v[i].move_toward(Vector2.ZERO,STEP*FRICTION)
		var stride=(v[i]+next)*(.5*STEP)
		p[i]+=stride
		theta[i]+=stride.length()*(16.831 if i==0 else -17.521)
		v[i]=next
		# A bottle cap is the well in the middle of our drawing.
		var d=p[i]-BOLT
		if d.length()<R+CAP:
			var n=d.normalized() if d.length_squared()>.0000001 else Vector2.RIGHT
			p[i]=BOLT+n*(R+CAP)
			wall(i,n)
	var delta=p[1]-p[0]
	var dist=delta.length()
	if dist<2.*R and dist>.0001:
		var normal=delta/dist
		var part=normal*(R-dist*.5)
		p[0]-=part
		p[1]+=part
		var along=(v[0]-v[1]).dot(normal)
		if along>.0:
			v[0]-=.889*along*normal
			v[1]+=.889*along*normal
			hit=maxf(hit,along)
			hits+=1
	moving=false
	for i in 2:
		for axis in 2:
			if absf(p[i][axis])<=BOUNDS[axis]:continue
			var sign_axis=signf(p[i][axis])
			wall(i,(-Vector2.RIGHT if axis==0 else -Vector2.DOWN)*sign_axis)
			p[i][axis]=sign_axis*BOUNDS[axis]
		if v[i].length_squared()<.0000001:v[i]=Vector2.ZERO
		else:moving=true

func settle():
	for j in 144:
		if not moving:break
		step()
	assert(not moving)

func rebuild(moves):
	p=START.duplicate()
	theta=[-.231,.36]
	v=[Vector2.ZERO,Vector2.ZERO]
	hits=0
	moving=false
	for i in moves.size():
		shoot(i%2,moves[i])
		settle()

func trail(seed,from):
	var last=p.duplicate()
	var spins=theta.duplicate()
	var count=hits
	shoot(seed,from)
	var points=[p[seed]]
	for i in 144:
		if not moving:break
		step()
		if i%9==8:points.append(p[seed])
	points.append(p[seed])
	p=last
	v=[Vector2.ZERO,Vector2.ZERO]
	theta=spins
	hits=count
	moving=false
	return points

func help(i):
	if home(p[i]):return Vector2.ZERO
	var there=END+Vector2(.016,.048 if i==0 else -.049)
	var possible=aim(p[i],there)
	var lowest=INF
	var last=p.duplicate()
	var spins=theta.duplicate()
	var count=hits
	# The second child uses the same three strengths and angles as the first.
	# Leave space for the other stone if it's already inside.
	for bias in [.0,.271,-.271,.411,-.411,.691,-.691,1.31,-1.31]:
		for scale in [1.,.844,.65]:
			var shot=aim(last[i],there).rotated(bias)*scale
			shoot(i,shot)
			settle()
			var score=p[i].distance_to(there)+.308*p[1-i].distance_to(END)
			if home(last[1-i]) and not home(p[1-i]):score+=.918
			if score<lowest:
				possible=shot
				lowest=score
			p=last.duplicate()
			v=[Vector2.ZERO,Vector2.ZERO]
			theta=spins.duplicate()
	hits=count
	return possible

func result():
	return ("both" if home(p[1]) else "blue") if home(p[0]) else ("red" if home(p[1]) else "far")
