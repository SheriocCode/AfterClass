extends RefCounted
# The world is carried past a stopped interior. During normal boarding the
# kerb and both sides of the street share the same braking displacement.
const BRAKING_DISTANCE=10.643
const SEAT=Vector3(102.911,0.,3.77)
const TRACK=Vector3(0.,1.006,-5.82)
const FINISH=68.4
const POSTS=[4.56,11.4,18.24,25.08,34.20,43.32,50.16,59.28]
const STORES=["面皮   ·   拌汤","打 字 复 印","老 武 修 车","放 心 粮 油","洗 衣 店","文 具 批 发",
	"今 天 我 值 日","大  碗  面","鲜  花  水  果","张  师  傅  理  发","四 季 书 店","彩 色 扩 印"]
var root
var signs=[]
var right
var paint
var poles=[]
var lamps=[]
var app_time=0.
var seconds=.0
var raw=0.
var idle=true

func load_lane(g):
	if root:return
	var w=g.room
	root=w.load_set("BusWindow06")
	root.name="AcrossTheRoad"
	g.term.street.add_child(root)
	root.position=SEAT-g.term.street.position
	root.rotation.y=PI
	right=g.term.street
	paint=w.enamel
	for i in STORES.size():
		var x=-8.75+i*7.956
		var y=3.343 if i!=6 else 3.044
		var distance=-9.363 if i!=6 else -16.501
		var sign0=w.ink(STORES[i],x,y,distance,.604 if i!=6 else .268,"edcfa2",0.,0.,root)
		sign0.font=g.ui.press.sign if i%2 else g.ui.press.hand
		sign0.shaded=false
		signs.append(sign0)
		if i==6:continue
		if i in [0,1,4,7,10,11,5]:
			var warm=i not in [1,4,10]
			var bulb=w.lamp(x,2.714,-8.942,.871 if warm else 1.084,"ffd291" if warm else "b9dee6",4.82,root)
			lamps.append(bulb)
			if i in [1,4,10]:
				var p=w.pivot(Vector3(x+2.433,.778,-7.961),root)
				p.rotation.y=-.14
				w.box(0,0,0,.756,1.243,.134,"934a32",p)
				w.box(0,.0,.069,.687,1.17,.009,"ddd3aa",p)
				var lines={1:"复 印\n一 毛",4:"熨 烫\n修 补",10:"回 收\n旧 书"}
				w.ink(lines[i],0,0,.076,.225,"803728",0,0,p).font=g.ui.press.sign
	for x in [-11.,18.25,53.,81.07]:
		w.ink("7",x,3.,-6.374,.337,"fff2d6",0,0,root).shaded=false
	for j in POSTS.size():
		var p=w.pivot(Vector3(POSTS[j],0,-5.82),root)
		poles.append(p)
		w.box(0,1.227,.0,.043,.34,.043,"857164",p)
		w.box(0,1.322,.046,.373,.279,.062,"77352b",p)
		w.box(0,1.322,.08,.325,.234,.013,"d9b478",p)
		for i in [-1,0,1]:
			w.box(i*.107,1.322,.089,.062,.229,.009,"a33222",p,Vector3(0.,0.,-.313))
		lamps.append(w.lamp(POSTS[j],1.311,-5.078,.47,"ffb35a",1.447,root))
	for x in [-1.18,30.46,62.10]:
		lamps.append(w.lamp(x,4.604,-5.092,1.067,"ffdda0",8.42,root))
	travel(18.25)

func present(g,on):
	if on:load_lane(g)
	if root:
		root.visible=on
		if on:travel(18.25)

func travel(d):
	root.position.x=SEAT.x-100.+d
	for i in signs.size():signs[i].visible=absf(-8.75+i*7.956-d)<23.
	for light in lamps:light.visible=absf(light.position.x-d)<11.
	for pole in poles:pole.visible=absf(pole.position.x-d)<14.

func before_departure(g):
	present(g,true)
	idle=true
	raw=0.
	right.position.x=100.-BRAKING_DISTANCE

func board(g):
	if not root:load_lane(g)
	app_time=0.
	seconds=.0
	idle=false
	paint.set_shader_parameter("sway",.534 if g.bob else 0.)
	coast(g,0.)

func coast(g,dt):
	if not root or not root.visible or g.west.active:return

	seconds+=dt
	if idle:return
	app_time+=dt/(.53 if g.testing else 4.98)
	var ease=clampf(1.-app_time,0.,1.)
	var shift=BRAKING_DISTANCE*ease*ease
	raw=move_toward(raw,1. if ease>.03 else 0.,dt*1.313)
	paint.set_shader_parameter("coast",seconds)
	paint.set_shader_parameter("sway",raw*.617 if g.bob else 0.)
	g.last_bus.hum.pitch_scale=.921+.154*ease
	right.position.x=100.-shift
	if raw<=0. and ease<=0.:idle=true

func arrive():
	if not root:return
	paint.set_shader_parameter("sway",0.)
	idle=true
	raw=0.
	right.position.x=100.
	travel(18.25)

func off():
	if root:arrive()
