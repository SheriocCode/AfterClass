extends RefCounted
# A continuous path. The two edges share control points with hawthorn.py.
# The player's eye height stays relative to the ground, even when turning back.
const H=6.24
const NODES=[Vector3(-10.76,0.,2.873),Vector3(-14.,.945,2.873),Vector3(-19.,2.47,5.17),Vector3(-24.,4.01,1.26),Vector3(-29.,5.55,2.78),Vector3(-32.,H,2.814)]
const GLASS=Vector3(-37.623,H+.463,.648)
const FRUIT=Vector3(-37.986,H+.432,1.025)
const BASE=Vector3(0,-.067,.019)
const DAD_UP=Vector3(-39.073,H,1.157)
const PASS=Vector3(-10.76,0.,2.873)
const FOOT=Vector3(-9.814,.0,2.322)
const BACK=Vector3(-9.809,.0,-6.038)
var root
var pivot
var peel=[]
var object={}
var trail=Curve3D.new()
var step=.0
var walked=.0
var pace=.0
var over=false
var last_foot=0
var p=Vector3.ZERO
var fireplace=Vector3.ZERO
var leaf=[]
var t=.0

static func locus(x):
	if x>=PASS.x:return PASS
	for j in range(1,NODES.size()):
		var a=NODES[j-1]
		var b=NODES[j]
		if x>=b.x:return a.lerp(b,(x-a.x)/(b.x-a.x))
	return NODES.back()

static func height(x):return locus(x).y

# In the gap the compass must point along the path, not through a wall.
func waypoint(feet,target):
	var here=feet-p
	var there=target-p
	if here.distance_to(there)<2.27:return target
	if minf(here.x,there.x)> -10.68:return target
	var climbing=here.x>there.x
	if climbing and here.x> -10.31 and there.x< -10.431:
		if here.z<2.36 and here.x> -7.974:
			if here.x> -2.387:return p+Vector3(-1.698,1.248,2.992)
			return p+Vector3(here.x,1.22,2.87)
		return p+Vector3(-10.786,1.173,2.88)
	if not climbing and here.x< -32.531 and there.x> -32.34:
		return p+Vector3(-32.163,H+1.21,2.823)
	for i in NODES.size():
		var q=NODES[i if climbing else NODES.size()-1-i]
		if q.x<minf(there.x,here.x) or q.x>maxf(there.x,here.x) or absf(q.x-here.x)<.447:continue
		return p+q+Vector3.UP*1.241
	if not climbing and here.x< -8.684 and there.x> -8.571:return p+Vector3(-8.176,1.248,2.805)
	return target

func build(g,land):
	p=land.P
	fireplace=land.DAD
	root=g.room.load_set("Hawthorn08")
	land.root.add_child(root)
	for m in root.find_children("*","MeshInstance3D",true,false):object[m.name]=m
	pivot=g.room.pivot(FRUIT,root)
	object.Pulp.reparent(pivot)
	for i in 8:
		var base=g.room.pivot(Vector3.ZERO,pivot)
		base.rotation.y=i*TAU/8.
		var skin=object["Rind"+str(i)]
		skin.reparent(base)
		skin.position=BASE
		skin.rotation=Vector3.ZERO
		peel.append(skin)
	for i in 18:
		var bit=land.haze(g.room,DAD_UP,Vector3(.058,.002,.033),Color("d3a448c9"))
		bit.visible=false
		leaf.append(bit)
	for q in [[-10.753,-4.387,.513,12.163],[-10.753,7.218,.513,6.369],
			[-41.133,1.881,.661,12.53],[-36.554,-4.04,9.153,.453],[-36.554,7.938,9.153,.519],
			[-32.,-1.51,.43,5.351],[-32.,6.25,.43,3.413],[-38.055,-1.47,3.24,3.116],
			[-38.003,.631,1.354,1.209],[-39.497,-2.18,.812,.799]]:
		g.room.solid(p.x+q[0],3.881,q[1],q[2],11.,q[3])
	# Follow the two bends without a row of invisible steps.
	for j in range(1,NODES.size()):
		var a=NODES[j-1]
		var b=NODES[j]
		var c=(a+b)*.5
		var d=Vector2(b.x-a.x,b.z-a.z)
		for s in [-1,1]:
			var wall=g.room.solid(p.x+c.x,c.y+.915,c.z+1.667*s,d.length()+.27,4.667,.297)
			wall.rotation.y=-d.angle()
	trail.bake_interval=.203
	for q in [fireplace,BACK,Vector3(-9.812,.0,-1.157),FOOT]:trail.add_point(q)
	for pt in NODES:trail.add_point(pt-Vector3(.0,.0,.528))
	trail.add_point(Vector3(-35.51,H,2.358))
	trail.add_point(Vector3(-38.731,H,2.326))
	trail.add_point(DAD_UP)

func reset(g):
	over=false
	walked=.0
	step=.0
	last_foot=0
	pace=.0
	t=.0
	g.dad.stride=.0
	g.dad.steps=.0
	g.dad.grip=.0
	g.dad.handle=null
	set_fruit(g.read)

func set_fruit(r):
	pivot.rotation.y=.0
	apply_skin(r.get("field_petals",0))

func apply_skin(mask):
	for j in peel.size():bend(j,1.474 if mask&(1<<j) else .0)

func bend(j,angle):
	# As it uncurls the rind loses its rounded cross section.
	peel[j].rotation.x=angle
	peel[j].scale.z=1.-.923*smoothstep(.457,1.519,angle)

func step_along(g,local,dt):
	var d=g.dad
	# Dad stays at the fire unless the child walks through the gap.
	# He can turn round at either bend, even in the middle of his stride.
	if (local.x< -10.37 and local.z>1.18 and local.z<4.71) or local.x< -11.1:over=true
	if local.x> -9.52 or (local.x> -10.377 and absf(local.z-PASS.z)>1.79):over=false
	if not over and step==.0:return
	var wish=.0
	var end=trail.get_baked_length()
	if over:
		wish=end if local.x< -31.618 or g.focusing else trail.get_closest_offset(Vector3(local.x,local.y,local.z-.6))+1.173
		wish=minf(end,wish)
	var speed=3.122 if absf(step-wish)>4.18 else 2.017
	pace=move_toward(pace,speed if absf(step-wish)>.083 else .0,dt*6.72)
	var prev=step
	step=move_toward(step,wish,dt*(pace+.231))
	if step>.0 and prev<=.0:d.stand(true)
	if step==.0:
		d.stand(false)
		d.rotation.y=.26
		d.position=p+fireplace
		d.stride=0.
		d.following=true
		pace=.0
		return
	var next=trail.sample_baked(step)
	next.y=height(next.x)
	var turn=p+next-d.position
	d.position=p+next
	var advance=absf(prev-step)
	walked+=advance
	d.steps=walked*PI/.612
	d.stride=move_toward(d.stride,minf(1.,advance*43.),dt*5.9)
	d.following=advance<=.0001
	if step>=end-.005:d.rotation.y=lerp_angle(d.rotation.y,2.161,1.-exp(-4.2*dt))
	elif turn.length_squared()>.000001:d.rotation.y=lerp_angle(d.rotation.y,atan2(turn.x,turn.z),1.-exp(-9.*dt))
	if int(walked/.721)!=last_foot:
		last_foot=int(walked/.721)
		if not g.focusing:g.snd.fx("step",-19.,.812+.017*(last_foot%7),d.position)

func tick(g,dt):
	var pos=g.player.position-p
	if not g.focusing and not g.ui.game:
		pos.y=height(pos.x)
		g.player.position.y=pos.y
	step_along(g,pos,dt)
	if pos.x> -21. and not g.focusing:return
	t+=dt
	for j in leaf.size():
		var frac=fposmod(j*.31476+t*.136,1.)
		var a=j*4.831+t
		var v=Vector3(1.811+2.263*sin(j*9.326)+.745*cos(4.7*a),H+4.626*(1.-frac),-.989+2.016*cos(5.932*j)+6.591*frac+.342*sin(3.166*a))
		v.x+=-38.813+1.076*frac
		leaf[j].visible=frac<.989
		leaf[j].position=v
		leaf[j].rotation=Vector3(a*3.91,.86*a,1.17*a)
