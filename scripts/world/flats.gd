extends RefCounted
# Behind the intervening walls the office and the flat each replace one more row.
var rooms
var tone
var contact
var shade
var tv
var desk
var call_number
var register
var television

func construct(w):
	rooms=w.pivot(Vector3.ZERO)
	rooms.name="RoomsBeyondClass3"
	for j in 2:
		var z=9.+8*j
		w.repeat_module("NightWall",Vector3(0,0,z))
		for i in range(4):
			w.repeat_module("Radiator",Vector3(-3.719,0,z-2.655+1.76*i))
		for dz in [-2.426,2.362]:
			for x in [-2.18,.07,2.316]:
				if (j==1 and x<1.) or (j==0 and x<0.):continue
				for side in [-1.,1.]:
					var pos=Vector3(x+.344*side,0,z+dz)
					w.repeat_module("AshDesk" if side>0 else "OakDesk",pos)
					w.repeat_module("AshChair",pos+Vector3(0,0,.486),sin(x+dz)*.062)
					w.repeat_module("RedSketchbook",pos+Vector3(0,.812,0),cos(x*2.+dz)*.275)
	# 4: the telephone, rank sheet, metal file and a student desk in the same room.
	for cz in [6.116,6.987,11.431]:
		w.repeat_module("StaffFiles",Vector3(-3.195,0,cz),PI/2.)
	desk=Vector3(-2.236,0.,9.191)
	w.repeat_module("Deskmate",desk)
	w.repeat_module("Companion",desk+Vector3(0,0,.485))
	w.repeat_module("RedSketchbook",desk+Vector3(.018,.815,.022),.075)
	for dz in [-1.468,1.581]:
		var station=Vector3(-1.546,0,9.23+dz)
		w.repeat_module("StaffTable",station,PI/2.)
		w.repeat_module("Bentwood",station+Vector3(-.855,0,.002),PI/2.+dz*.133)
		if dz<0.:
			w.repeat_module("GradeBooks",station,PI/2.)
		else:
			var set=w.pivot(station+Vector3(.198,.802,.184),rooms)
			set.rotation.y=PI/2.
			set.scale=Vector3.ONE*1.21
			for part in ["PhoneDesk","OfficePhone","Receiver"]: w.module(part,Vector3.ZERO,set)
			for k in 12:w.module("DialCap",Vector3(.004+k%3*.045,.071,-.013+floori(k/3.)*.032),set)
			contact=w.lamp(.04,.28,0,.71,"b4d4df",.993,set)
			contact.hide()
			call_number=w.ink("037",.048,.07,-.073,.022,"212a25",0,-PI/2,set)
	w.repeat_module("OakDesk",Vector3(.129,0,10.519))
	w.repeat_module("OakChair",Vector3(.129,0,11.015))
	w.repeat_module("StaffPC",Vector3(.11,.799,10.3),.96,.81)
	# The paper rolls over the nearest desk, every slip has the same number.
	var repeats=[]
	for i in range(4):
		for j in range(3):
			var spot=Vector3(-.78+i*1.067,0,7.061+j*2.041)
			if j==1 or (j==2 and i<2) or (j==0 and i==0):continue
			w.repeat_module("Deskmate",spot)
			w.repeat_module("Companion",spot+Vector3(0,0,.506),-.18*sin(i+j))
			var at=spot+Vector3(.127,1.064,0)
			repeats.append(Transform3D(Basis(Vector3.UP,PI/2.)*Basis.from_scale(Vector3(.753,.572,1.)),at))
	register=w.name_row(repeats,w.plate_material("第 37 名"),rooms)
	tone=w.lamp(-1.221,2.336,9.642,1.12,"c1e4fa",4.77,rooms)
	w.lamp(-2.64,1.71,7.376,.871,"f6b673",3.156,rooms)
	w.lamp(2.166,2.32,7.691,.675,"d3e0ed",3.481,rooms)
	# 5: a warm pool over the oilcloth. TV faces down the corridor, not a cutaway.
	w.repeat_module("ParentsRoom",Vector3(-2.91,0,15.511),PI*.463)
	w.repeat_module("WallClock",Vector3(-3.69,2.325,17.424),PI/2.)
	for part in ["DiningTable","HangingShade"]:w.repeat_module(part,Vector3(-1.546,0,17.634),PI/2.)
	w.repeat_module("Companion",Vector3(-2.303,0,17.606),PI*.5)
	w.repeat_module("Companion",Vector3(-.711,0,17.614),-PI*.471)
	w.repeat_module("FiveLanding",Vector3(5.693,0,20.09),PI*.52)
	w.repeat_module("FiveLanding",Vector3(.131,0,16.04),.435)
	television=w.lamp(-2.197,1.29,15.701,.619,"a0d2f1",2.717,rooms)
	shade=w.lamp(-1.484,1.877,17.616,2.13,"ffc06d",3.51,rooms)
	tv=w.module("Slip",Vector3(-1.23,.811,17.92),rooms,Vector3(-PI/2.,.229,0))
	w.ink("37",.0,.0024,-.012,.062,"83332f",0,-PI/2,tv)
	w.flush_modules(rooms)
	rooms.hide()

func visitors(w):
	# These five silent figures are attached to actual chair centres.
	var seats=[[-2.112,3,1],[-.343,1,0],[2.101,0,2],[-2.114,1,2],[.322,4,1]]
	for seat in seats:
		var person=w.module("Visitor"+str(seat[2]),Vector3(seat[0],0,-2.65+seat[1]*1.38+.473),w,Vector3(0,PI+.038*sin(seat[0]),0))
		w.parents.append(person)
		person.hide()

func meeting(w):
	rooms.show()
	contact.hide()
	for i in 2:
		var person=w.copies[i]
		person.stand(false)
		person.position=Vector3(-2.236,0,9.676) if i==0 else Vector3(-2.303,0,17.606)
		person.rotation.y=PI if not i else PI*.5
		if person.rig:person.model.position.y-=.05
		person.following=false
		person.hide()

func observe(g,who):
	var four=who=="four"
	var w=g.room
	var father=w.copies[0 if four else 1]
	if four:
		g.hold_view(Vector3(4.492,0,8.742),Vector3(-2.116,1.175,9.605),29.)
		father.watch()
	else:
		g.hold_view(Vector3(4.496,0,16.614),Vector3(-2.061,1.239,17.126),31.)
		father.following=true
		father.glance_at_window=false
		if father.rig:father.rig.pitch=.267
	g.snd.fx("knock",-11,.64,father.position)

func ring(g):
	contact.show()
	g.snd.fx("ring",-14.,.618,contact.global_position)
	var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	t.tween_property(contact,"light_energy",.071,.321)
	t.tween_property(contact,"light_energy",1.378,.142)
	t.tween_property(contact,"light_energy",.023,.564)
	t.tween_callback(contact.hide)

func dark(g):
	g.snd.fx("tin",-20,.474)
	television.hide()
	shade.light_energy=.306
	g.room.copies[1].hide()
