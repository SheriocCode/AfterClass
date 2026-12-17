extends RefCounted
# The doodle replays the first game, shot for shot. No new writes to the book.
const Rules=preload("res://scripts/play/stone_rules.gd")
const PitSounds=preload("res://scripts/audio/under_leaves.gd")
const CENTER=Vector2(945,551)
const SCALE=302.
const INK=Color("2e4858")
const CRAYON=Color("884937")
const LEAD=Color("64776f")
var board=Rules.new()
var index=0
var turns=[]
var playing=false
var wait=.0
var time=.0
var ghost=[]
var player

func setup(r):
	turns=r.get("grove_moves",[])
	restore()

func restore():
	board.rebuild(turns)
	index=turns.size()
	playing=false
	player=null
	ghost.clear()

func clear():
	turns=[]
	restore()

func toggle(g):
	if turns.is_empty():return
	if playing:
		playing=false
		return
	if index==turns.size() and not board.moving:
		index=0
		board.rebuild([])
		wait=.209
		time=.0
		ghost.clear()
	playing=true
	player=g.snd
	PitSounds.bank(player)

func tick(dt):
	if not playing:return
	if not board.moving:
		wait-=dt
		if wait>.0:return
		if index==turns.size() or board.result()=="both":
			restore()
			return
		var value=turns[index]
		if value.length()>.01:
			ghost=board.trail(index%2,value)
			if is_instance_valid(player):player.fx("kernel",-18.,1.132 if index%2==0 else .898,null,true)
		else:ghost.clear()
		board.shoot(index%2,value)
		index+=1
		wait=.416
	time+=dt*.871
	while time>=Rules.STEP and board.moving:
		board.step()
		time-=Rules.STEP
		if board.hit>.076 and is_instance_valid(player):player.fx("kernel",-19.,1.31,null,true)

func draw(a,color):
	var age=Color(INK,.47)
	a.strokes([778,458,1108,451,1114,644,774,648,778,458],age,1.81)
	a.strokes([776,455,1112,451,1111,642,775,649],Color(INK,.19),1.171)
	var end=CENTER+Rules.END*SCALE
	a.ring(end.x,end.y,Rules.GATE*SCALE,CRAYON,2.)
	a.strokes([-30,-32,1,-58,29,-35,24,-37,25,-18,8,-18,7,-31,-4,-31,-4,-16,-22,-16,-23,-36,-30,-32],age,1.81,end)
	var cap=CENTER+Rules.BOLT*SCALE
	a.ring(cap.x,cap.y,Rules.CAP*SCALE,LEAD,2.6)
	a.ring(cap.x,cap.y,10.9,LEAD,1.516)
	for j in range(5):
		var direction=Vector2.UP.rotated(TAU*j/5.)
		a.line(cap.x,cap.y,cap.x+direction.x*8.,cap.y+direction.y*8.,LEAD)
	for stone in ghost:
		var v=CENTER+stone*SCALE
		a.knot(v.x,v.y,1.689,age)
	for i in 2:
		var p=CENTER+board.p[i]*SCALE
		var c=CRAYON if i else INK
		a.knot(p.x,p.y,7.2,c)
		a.ring(p.x,p.y,9.,c,1.38)
		var w=Vector2.UP.rotated(board.theta[i])*4.
		a.line(p.x-w.x,p.y-w.y,p.x+w.x,p.y+w.y,a.PAPER,1.831)
	a.d.print_ink(a.u,"头一盘",Vector2(1142,515),28,INK,a.d.hand)
	if a.printing:return
	var control="再看一遍" if index==turns.size() and not board.moving else ("停一下" if playing else "接着看")
	a.d.print_ink(a.u,"Z   "+control,Vector2(1143,558),23,color,a.d.hand)
