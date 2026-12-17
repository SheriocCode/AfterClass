extends "res://scripts/world/props.gd"
# In the school courtyard, the scale of the flat and its front door is deliberately wrong.
var yard
var yard_lights=[]
var glows
var inactive=[]
var seat_count=0
var tape_light
var stub
var pencil_note
var recorder
var roll_cards=[]
var called=false

func assembly():
	rand.seed=4102
	yard=pivot(Vector3(0,0,0))
	# One rendering group so this space can be hidden after the walk.
	var count_before=get_child_count()
	box(60,-.182,0,38,.36,39,"807e7a")
	solid(60,-.182,0,38,.36,39)
	for i in range(-8,9):
		box(60+i*1.86,.001,0,.014,.005,31,"605e5b")
		box(60,.001,i*1.86,31,.005,.016,"65605e")
	for side in [-1,1]:
		var x=60+side*14.9
		box(x,8.5,0,3.6,17,34,"7a766a")
		solid(60+12.8*side,2,0,.56,4,34)
		for floor_i in 5:
			var y=1.78+floor_i*3.26
			box(x-side*2.36,y-1.43,0,1.5,.32,34,"b2a889")
			box(x-side*2.96,y-.894,0,.13,1.11,34,"737369")
			box(x-side*2.96,y-.341,0,.21,.09,34,"bcb69c")
			for iz in range(-6,7):
				var z=iz*2.484
				box(x-side*2.91,y+.16,z,.34,3.23,.292,"918d7d")
				box(x-side*1.86,y,z+1.24,.059,1.88,1.973,"252636")
				box(x-side*1.9,y,z+1.24,.109,1.9,.059,"807d6c")
				box(x-side*1.9,y+.433,z+1.24,.109,.073,2.016,"807d6c")
		for j in 4:
			var z=9.-j*6.67
			var post=60+side*6.708
			repeat_module("CourtyardLight",Vector3(post,0,z),PI if side>0 else 0.)
			yard_lights.append(lamp(post-side*.56,4.953,z,1.34,"bdc8f9",6.,yard))
		# A missing chair breaks the rows.
		for row in 10:
			var z=7.45-row*1.64
			for col in 7:
				var cx=60+side*(1.79+col*1.293)
				if row==6 and col==0 and side<0: continue
				seat(cx,z,1.03+.086*row)
		var tower=60+side*9.1
		box(tower,11,-21,9.83,22,7.45,"6f6d69")
		for floor_i in 8:
			for unit in 4: box(tower-3.42+unit*2.16,1.6+floor_i*2.62,-17.21,1.73,1.951,.07,"37363c")
	box(60,9.,16.31,33,18,1.2,"77766d")
	solid(60,1.,15.27,33,2,1)
	box(60,7.88,-16.4,26.222,15.76,1.16,"9b9988")
	box(60,1.89,-15.759,26.24,3.79,.14,"45655a")
	box(60,3.79,-15.646,26.24,.107,.161,"2c433b")
	box(60,15.78,-16.34,26.73,.328,1.889,"aaa085")
	solid(60,1.7,-14.95,34,3.4,.49)
	module("Flat402",Vector3(60,0,-15.072),yard)
	ink("福",60,8.127,-14.43,1.175,"efbe64",0.,0.,yard)
	box(60,11.44,-15.013,3.49,1.23,1.37,"38373c")
	box(60,11.44,-14.277,3.442,1.19,.121,"23303a")
	ink("4 0 2",60,11.44,-14.195,.927,"e7dac3",0.,0.,yard)
	for s in [-1,1]:
		box(60+s*7.48,6.89,-15.466,5.731,4.904,.231,"544a42")
		for j in range(-1,2):
			box(60+s*7.48+j*1.83,6.89,-15.32,1.73,4.61,.071,"202432")
			box(60+s*7.48+j*1.83,7.87,-15.212,1.79,.135,.125,"7e715f")
		box(60+s*7.48,4.33,-15.271,5.87,.167,.823,"928775")
		for k in 21:
			box(60+s*7.48+(k-10)*.245,1.904,-15.21,.177,2.779,.535,"a29c8c")
		for h in [.95,2.94]: box(60+s*7.48,h,-15.21,8,.256,.302,"868174")
	glows=StandardMaterial3D.new()
	glows.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glows.albedo_color=Color("ffca6a")
	var light=box(60,.061,-14.461,5.617,.111,.116,"ffffff",yard)
	light.material_override=glows
	var line=box(62.822,5.068,-14.65,.032,10.04,.015,"ffffff",yard)
	line.material_override=glows
	for x in [58,60,62]: yard_lights.append(lamp(x,.14,-14.19,.93,"ff9249",3.4,yard))
	yard_lights.append(lamp(60,10.96,-13.01,1.97,"eeb57a",8.5,yard))
	testimony()
	# The student's desk is the only desk in the yard.
	module("SigningTable",Vector3(60,0,-10.25),yard)
	solid(60,.492,-10.25,1.65,.986,.8)
	ink("远 然 家 长",60,1.039,-10.17,.109,"602c1f",0,-.25,yard)
	yard_lights.append(lamp(60,2.207,-9.738,1.16,"ffca81",3.33,yard))
	flush_modules(yard)
	batch()
	for j in range(get_child_count()-1,count_before-1,-1):
		get_child(j).reparent(yard,false)
	yard.hide()

func testimony():
	var mat=plate_material("远 然 家 长")
	for i in 10:
		var poses=[]
		var k=1.03+.086*i
		for side in [-1,1]:
			if side<0 and i==6: continue
			for col in 3:
				var at=Vector3(side*(1.79+col*1.293),1.19*k,0)
				poses.append(Transform3D(Basis(Vector3.UP,-side*PI/2),at))
		var pair=name_row(poses,mat,yard,.742*k-.448)
		pair.position=Vector3(60,0,7.45-i*1.64)
		pair.hide()
		roll_cards.append(pair)
	# The absent chair has left its name tag and a short pencil on a tall exam stand.
	var stand=pivot(Vector3(58.69,0,-2.39),yard)
	module("SeventhStand",Vector3.ZERO,stand)
	ink("远  然",0,1.011,0,.066,"602c1f",0,-PI/2,stand)
	stub=pivot(Vector3(0,1.021,.072),stand)
	tube(Vector3(-.055,0,0),Vector3(.046,0,0),.015,"dfa540",stub)
	var tip=tube(Vector3(.046,0,0),Vector3(.063,0,0),.015,"d4ad77",stub)
	tip.mesh=tip.mesh.duplicate()
	tip.mesh.top_radius=.12
	tube(Vector3(.063,0,0),Vector3(.066,0,0),.0036,"292528",stub)
	var marker=pivot(Vector3(0,1.204,-.103),stand)
	marker.rotation.y=.6
	box(0,0,0,.484,.154,.012,"471e18",marker)
	for x in [-.153,.153]: box(x,-.127,0,.014,.172,.012,"4b4037",marker)
	ink("第 七 排",0,0,.008,.102,"fff1cd",0,0,marker).shaded=false
	solid(58.69,.47,-2.39,.62,.99,.43)
	yard_lights.append(lamp(58.71,1.74,-2.21,.94,"ffbe77",2.,yard))
	var deck=pivot(Vector3(61.26,0,4.17),yard)
	box(0,.48,0,.095,.96,.105,"383732",deck)
	box(0,.977,0,.69,.045,.39,"89633f",deck)
	solid(61.26,.49,4.17,.69,.99,.39)
	tape_light=pivot(Vector3.ZERO,deck)
	yard_lights.append(lamp(-.17,1.68,-.09,2.45,"ffd991",2.4,tape_light))
	tape_light.hide()
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	if FileAccess.file_exists("res://assets/props/Recorder.glb") and doc.append_from_file("res://assets/props/Recorder.glb",state)==OK:
		var radio=doc.generate_scene(state)
		recorder=radio
		deck.add_child(radio)
		radio.position.y=1.
		radio.rotation.y=-2.45
	else:
		recorder=deck
		box(0,1.136,0,.439,.274,.169,"353b3c",deck)
		for j in 6: box(-.18+.027*j,1.28,0,.022,.024,.042,"c0a471",deck)
		oval(.096,1.14,-.083,.179,.178,.024,"1a1b1e",deck)

func morning():
	flakes.emitting=false
	flakes.hide()
	specks.show()
	glass.set_shader_parameter("dusk",0.)
	env.background_color=Color("f7f4db")
	env.ambient_light_color=Color("c4d4d1")
	env.ambient_light_energy=.48
	env.fog_density=.014
	env.fog_light_color=Color("d1d4c2")
	sun.light_color=Color("ffe4bf")
	sun.light_energy=1.04
	sun.look_at(Vector3(1,-.53,-.32),Vector3.UP)
	clock_hand.rotation.z=0.
	hour_hand.rotation.z=-.785
	for light in tubes: light.light_energy=.22
	# Bring back the very same pencil, with a pen barrel fitted over the bitten end.
	if pencil_note:
		pencil_note.show()
		stub.show()
		return
	stub.reparent(self,false)
	stub.position=Vector3(-2.084,.815,.155)
	stub.rotation.y=-.23
	tube(Vector3(-.127,0,0),Vector3(-.041,0,0),.018,"315069",stub)
	tube(Vector3(-.129,0,0),Vector3(-.12,0,0),.019,"202d39",stub)
	for x in [-.051,-.044]:
		tube(Vector3(x,0,0),Vector3(x+.006,0,0),.020,"e6d6ae",stub)
	box(-.091,.009,0,.049,.003,.006,"b4bcb4",stub)
	stub.show()
	var slip=pivot(Vector3(-2.107,.805,.15))
	pencil_note=slip
	slip.rotation.y=-.08
	box(0,0,0,.245,.002,.117,"f6e5bc",slip)
	ink("远 然 收",.052,.002,.036,.022,"303e58",PI,-PI/2,slip).shaded=false

func call_names(listener):
	called=true
	for i in roll_cards.size():
		var row=roll_cards[roll_cards.size()-1-i]
		row.show()
		row.scale.y=.04
		var anim=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		anim.tween_interval(.115*i)
		anim.tween_property(row,"scale:y",1.,.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if i%3==0: anim.tween_callback(func(): listener.fx("chair",-16,1.2-i*.041,row.global_position))

var last_listener=Vector3(0,-5,0)
func face_cards(at):
	if not called or at.distance_squared_to(last_listener)<.00022: return
	last_listener=at
	for row in roll_cards:
		var mm=row.multimesh
		for i in mm.instance_count:
			var p=mm.get_instance_transform(i).origin
			var diff=at-(p+row.position)
			var turn=atan2(diff.x,diff.z)
			mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,turn),p))

func toggle_yard(on):
	# Avoid drawing the indoor scenery in the other set's shadow passes.
	if on:
		inactive.clear()
		for child in get_children():
			if child!=yard and child is Node3D and child.visible and child!=fixtures and child!=sun:
				inactive.append(child)
				child.hide()
		yard.show()
	else:
		yard.hide()
		for child in inactive: child.show()
		inactive.clear()

func seat(x,z,k):
	seat_count+=1
	var turn=rand.randf_range(-.059,.059)
	repeat_module("MeetingSeat",Vector3(x,0,z),turn,k)
	if rand.randf()<.52:
		box(x,.466*k,z,.337*k,.007,.232*k,"e0d2b7",null,Vector3(0,rand.randf_range(-.34,.33),0))
	if rand.randf()<.21:
		repeat_module("SundayCoat",Vector3(x,0,z),turn,k)
	solid(x,.53*k,z,.568*k,1.06*k,.53*k)
	shade(x,.008,z,1.16*k,.93*k)
