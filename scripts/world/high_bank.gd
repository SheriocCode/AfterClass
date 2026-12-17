extends RefCounted
# The upper bank is part of the village. Keep the route open in both the
# afternoon sun and the last-bus light. Only the side gate has moving collision.
const P=Vector3(1710.,.0,.0)
const LOW=.262
const TOP=3.412
const MOUTH=Vector3(-14.043,1.287,-4.69)
const SLAB=Vector3(-19.453,.512,-5.357)
const COAT=Vector3(-17.25,1.335,-3.08)
const SEAT=Vector3(-32.258,TOP+.497,-5.348)
const CUP=Vector3(-39.75,TOP+.572,-8.51)
const RIBBON=Vector3(-33.076,TOP+1.745,-11.907)
const SIGN=Vector3(-36.327,TOP+1.284,-11.84)
const BANK=[
	Vector2(-14.016,-4.315),Vector2(-14.016,-2.134),Vector2(-21.75,-2.134),Vector2(-21.75,-3.864),
	Vector2(-25.94,-3.864),Vector2(-25.94,-4.991),Vector2(-30.46,-4.991),Vector2(-30.46,-3.834),
	Vector2(-42.406,-3.834),Vector2(-42.406,-13.793),Vector2(-30.46,-13.793),Vector2(-30.46,-8.674),
	Vector2(-25.94,-8.674),Vector2(-25.94,-7.44),Vector2(-21.75,-7.44),Vector2(-21.75,-8.733),Vector2(-14.016,-8.733),Vector2(-14.016,-6.213)]
# Positions on the narrow trail double as the hints that point *back*, around
# the two bends. Both ends of the covered planting bed can be used as exits.
const PATH=[
	Vector2(-8.925,-5.224),Vector2(-11.765,-5.288),Vector2(-13.21,-5.277),
	Vector2(-14.89,-5.228),Vector2(-16.661,-5.313),Vector2(-18.348,-4.122),
	Vector2(-20.524,-4.566),Vector2(-21.75,-5.444),Vector2(-25.936,-6.301),
	Vector2(-30.46,-6.832),Vector2(-32.938,-6.873),Vector2(-36.115,-6.212),
	Vector2(-39.763,-6.573),Vector2(-39.936,-10.792),Vector2(-36.7,-10.747),
	Vector2(-33.723,-10.747),Vector2(-30.911,-10.747),Vector2(-30.957,-7.235),
	Vector2(-18.187,-6.446),Vector2(-20.476,-6.371),Vector2(-16.421,-6.847)]
const BRANCH=136
var root
var pieces={}
var door
var open=.0
var turning=false
var clock=.0

static func height(x,z):
	if x> -10.387 or z< -14.409 or z> -1.879 or x> -14.1 and (z> -4.117 or z< -6.416):return .0
	return .125*clampf((-x-10.387)/.617,.0,1.)+.137*clampf((-x-13.725)/1.216,.0,1.)+3.15*clampf((-x-21.75)/8.71,.0,1.)

static func here(p):
	return p.x< -10.37 and p.z< -1.97 and (p.x< -14.11 or p.z> -6.407 and p.z< -4.119)

static func in_house(p):
	return p.x> -38.993 and p.x< -31.328 and p.z< -8.68 and p.z> -12.94

static func waypoint(p,to):
	if not here(p) and not here(to):return to
	if not here(p):return Vector3(-10.02,1.131,-5.261) if p.x< -2.54 else Vector3(-2.43,1.122,-5.393)
	var end=to
	if not here(to):end=Vector3(-8.713,.88,-5.341)
	if in_house(p):
		if in_house(end):return to
		return Vector3(-39.674 if end.x< -36.1 else -30.904,TOP+.91,-10.764)
	if in_house(end):
		if p.x> -38.973 and p.x< -31.36:
			return Vector3(-39.473 if p.x< -35.1 else -30.931,TOP+1.,-7.114)
		if p.z> -10.036 and p.x<= -30.41:return Vector3(-39.693 if p.x< -35.1 else -30.952,TOP+.868,-10.74)
	if p.x< -39. and p.z< -8.1 and end.x> -31.36:return Vector3(-39.71,TOP+.933,-6.772)
	if p.x< -30.695 and end.x> -30.48 and (p.x< -31.867 or p.z< -7.074):return Vector3(-30.984,TOP+.94,-6.907)
	var distance=signf(end.x-p.x)
	for k in ([1,3,7,8,9] if distance<0 else [9,8,7,3,1]):
		var at=PATH[k]
		if (at.x-p.x)*distance>1.137 and (at.x-end.x)*distance<0.:
			return Vector3(at.x,height(at.x,at.y)+.977,at.y)
	return end

func barrier(w,x,z,a,b):
	return w.solid(P.x+x,2.98,z,a,8.37,b)

func bound(w):
	for i in range(1,BANK.size()):
		var c=(BANK[i]+BANK[i-1])*.5
		var d=(BANK[i]-BANK[i-1]).abs()
		barrier(w,c.x,c.y,d.x+.061,d.y+.061)
	for z in [-6.229,-4.293]:barrier(w,-12.354,z,3.41,.149)
	door=barrier(w,-14.044,-5.267,.179,1.916)
	# The open wing remains beside the path.
	barrier(w,-14.967,-6.195,1.85,.112)
	for v in [[-16.774,-3.13,.369,.486],[-19.141,-7.897,.468,.491],[-16.,-8.105,1.997,.578],
		[-19.453,-5.357,1.098,.682],[-40.568,-9.212,.511,.493],[-39.81,-8.51,.616,.602],[-32.261,-5.348,.466,.471]]:
		barrier(w,v[0],v[1],v[2],v[3])
	for z in [-12.291,-9.249]:barrier(w,-35.162,z,7.716,1.557)

func extend_path(graph):
	for i in PATH.size():
		var m=PATH[i]
		graph.add_point(BRANCH+i,Vector3(m.x,height(m.x,m.y),m.y))
	for node in [18,20]:graph.connect_points(node,BRANCH)
	for i in range(1,18):graph.connect_points(BRANCH+i-1,BRANCH+i)
	for pair in [[9,17],[4,18],[18,19],[19,7],[4,20],[20,18]]:
		graph.connect_points(BRANCH+pair[0],BRANCH+pair[1])

func plant(v,w):
	# Put the old village silhouette behind the orchard. All the grass here
	# is batched per prototype and shares the wind in the existing trees.
	var rng=RandomNumberGenerator.new()
	rng.seed=12297
	for i in range(71):
		var x=rng.randf_range(-43.,-15.)
		if i%7==0:x-=2.
		var z=rng.randf_range(-17.821,-12.773) if x> -27. else rng.randf_range(-20.727,-17.568)
		var name="BridgeAsh" if i%3 else "RiverPoplar"
		w.repeat_module(name,Vector3(x,-.459,z),rng.randf_range(.0,PI),rng.randf_range(.428,1.125))
	for i in range(324):
		var x=lerpf(-42.206,-14.461,rng.randf())
		var z=-1.937 if x> -21.7 else (-3.76 if x> -25.965 or x< -30.501 else -4.904)
		z+=rng.randf_range(-.21,.37)
		if i%3 and x< -33.:continue
		w.repeat_module("BankGrass" if i%3 else "Roadside",Vector3(x,height(x,minf(-2.13,z))-.195,z),rng.randf_range(.0,PI),rng.randf_range(.571,1.271))
	v.group(w)

func build(g,v):
	if root:return
	var w=g.room
	root=w.load_set("HighBank08")
	v.root.add_child(root)
	for p in root.find_children("*","MeshInstance3D",true,false):
		pieces[p.name]=p
		if p.name in ["TwoApricots","BareApricot","MountainMint"]:p.material_override=v.material
		if p.name.begins_with("SplitGold") or p.name.begins_with("HalfStone") or p.name in ["HoldLeft","HoldRight"]:p.hide()
	for i in range(18):
		var drop=pieces.OneDrop.duplicate()
		root.add_child(drop)
		drop.hide()
		spray.append(drop)
	bound(w)
	extend_path(v.companion.graph)
	plant(v,w)
	w.ink("摸   一  颗",-32.226,TOP+.906,-5.188,.039,"703625",-.194,-.043,root)
	w.ink("三  垄",SIGN.x,SIGN.y,SIGN.z+.037,.099,"443120",-.084,.0,root)
	w.ink("县  中",-15.258,.835,-7.817,.068,"504330",.02,.0,root)
	print("ORCHARD_OK ",pieces.size()," path=",PATH.size())

func open_gate(amount):
	open=amount
	pieces.OrchardWing.rotation.y=-1.604*smoothstep(.0,1.,open)
	door.set_deferred("disabled",open>.698)

func enter(g,v):
	build(g,v)
	preload("res://scripts/audio/under_leaves.gd").bank(g.snd)
	reset_mug(g.read)
	turning=false
	open_gate(1. if g.read.has("grove_latch") else .0)
	pieces.SecondJacket.show()
	pieces.HoldLeft.hide()
	pieces.HoldRight.hide()

func tick(g,dt):
	clock+=dt
	dripping(g,dt)
	if open<1. and turning:open_gate(minf(1.,open+dt*1.137))
	pieces.WindBell.rotation.z=.148*sin(1.651*clock)+.038*sin(clock*3.057)
	pieces.WindBell.rotation.x=.059*sin(clock*3.032)
	var at=g.girl.position-P
	if here(at) and not g.focusing:
		g.girl.position.y=height(at.x,at.z)

# A drop spends most of its time clinging to the spout. The splash follows
# the water height, including when the player has put the mug down.
const MUG=Vector3(-39.749,TOP+.431,-8.496)
const TAP=Vector3(-39.753,TOP+.699,-8.51)
const INTERVAL=1.423
const FILL=.0174
const INITIAL=-.173
const COUNT=7
const BASE=-.064
var off=INITIAL
var falling=.0
var sip=0
var splash=.0
var at_mug=false
var tipping=false
var spray=[]

func reset_mug(r):
	sip=r.get("grove_jug",0)
	off=.0 if sip>0 or r.has("grove_water") else INITIAL
	tipping=false
	at_mug=false
	falling=.0
	splash=.0
	for part in spray:part.hide()
	pieces.PourHand.hide()
	pieces.WhiteMug.rotation=Vector3.ZERO
	pieces.SplashRing.hide()
	pieces.OneDrop.show()
	align()

func align():
	pieces.WhiteMug.position=MUG+Vector3(.0,.0,off)
	pieces.MugWater.position=pieces.WhiteMug.position+Vector3.UP*(BASE+FILL*sip)
	pieces.MugWater.show()

func dripping(g,dt):
	if tipping:return
	if not at_mug and (g.player.position-P).distance_squared_to(MUG)>54.:
		pieces.SplashRing.hide()
		return
	align()
	var on_target=absf(off+.014)<.085
	var h=BASE+FILL*sip if on_target else (.086 if off<.0 else -.119)
	var span=2.462 if at_mug and sip>=2 else INTERVAL
	falling+=dt
	if falling>=span:
		falling-=span
		if on_target:
			if at_mug:sip=mini(sip+1,COUNT)
			splash=.001
			g.snd.fx("mug_drip",-14. if at_mug else -19.,.763+float(sip)*.067,MUG+P)
		elif off<.0:g.snd.fx("tin",-26.,1.484,MUG+P)
	var f=falling/span
	var t=clampf((falling-span+.24)/.24,.0,1.)
	var size=.281+.8*smoothstep(.0,.82,f)
	pieces.OneDrop.position=TAP+Vector3.DOWN*(.009+size*.014+(TAP.y-MUG.y-h-.021)*t*t)
	pieces.OneDrop.scale=Vector3(size,size*(1.+.18*sin(PI*t)),size)
	if splash>.0:
		splash+=dt
		if not on_target or splash>.539:splash=.0
	pieces.SplashRing.visible=splash>.0
	if splash>.0:
		pieces.SplashRing.position=MUG+Vector3(.0,BASE+FILL*sip+.005,off)
		pieces.SplashRing.scale=Vector3(splash*2.906,1.-splash,splash*2.906)

func spill(t):
	# A two-movement arc: move clear of the spout, then tip towards the roots.
	tipping=true
	pieces.OneDrop.hide()
	pieces.SplashRing.hide()
	var lift=smoothstep(.399,.748,t)-smoothstep(1.824,2.294,t)
	var reach=smoothstep(.217,.808,t)-smoothstep(1.813,2.418,t)
	var bend=smoothstep(.571,1.314,t)-smoothstep(1.567,2.059,t)
	var a=Vector3(.098*lift-.527*reach,.156*lift,.226*reach+off)
	pieces.WhiteMug.position=MUG+a
	pieces.WhiteMug.rotation=Vector3(-bend*.472,.0,1.265*bend)
	var hand=smoothstep(.0,.231,t)-smoothstep(2.418,2.642,t)
	pieces.PourHand.visible=hand>.0
	pieces.PourHand.position=pieces.WhiteMug.transform*Vector3(.0,.013,.205)+Vector3(.314,-.25,.729)*(1.-hand)
	pieces.PourHand.rotation.z=.242*bend
	pieces.PourHand.rotation.x=-.173*bend
	pieces.MugWater.visible=t<.896
	if t<.896:pieces.MugWater.position=MUG+a+Vector3.UP*(BASE+FILL*sip-.138*bend)
	var lip=pieces.WhiteMug.position+pieces.WhiteMug.basis*Vector3(-.109,.104,-.038)
	for j in spray.size():
		var m=spray[j]
		var q=t-1.033-j*.023
		m.visible=q>=.0 and q<.364
		if not m.visible:continue
		m.position=lip+Vector3(-.546*q,-4.92*q*q-.06*q,-.643*q+.012*cos(2.34*j))
		m.scale=Vector3(.668,1.121+1.447*q,.689)
		m.rotation.z=-.838/(1.+15.*q)
