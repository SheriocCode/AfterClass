extends RefCounted
const Work=preload("res://scripts/play/noon_work.gd")
const HERE=Vector3(2600.,0.,0.)
const MACHINE=Vector3(-2.448,.756,-2.184)
const NEEDLE=MACHINE+Vector3(-.173,.021,.028)
const ABA=Vector3(3.465,1.392,-.338)
const BOARD=Vector3(1.559,1.623,-2.992)
var node
var parts={}
var sun
var kitchen
var glint
var after
var sign
var chalk
var fifth=preload("res://scripts/world/borrowed_bowl.gd").new()
var later=false
var light
var shade
var from_open=0.
var ledger_marks=[]
var note
var drawer
var cloth
var thimble
var ticker=.0
var beads=[]
var target=[]
var seats=[]
var seats_to=[]
var chairs=[]
var dishes=[]
var lift=-1
var names=[]
var notice
var pale=[]
var dust

static func perch(id):
	return Vector3((id%3-1)*.7,0.,-.634 if id<3 else .957)

func fence(w,x,z,width,depth):
	w.solid(HERE.x+x,.633,z,width,1.36,depth)

func ink(g,words,p,h,c,angle=0.,tilt=.0,parent=null,hand=true):
	var t=g.room.ink(words,p.x,p.y,p.z,h,c,angle,tilt,node if parent==null else parent)
	if hand:t.font=g.ui.press.hand
	return t

func build(g):
	if node:return
	var w=g.room
	node=w.load_set("NorthWindow07")
	g.add_child(node)
	node.position=HERE
	node.process_mode=Node.PROCESS_MODE_PAUSABLE
	for p in node.find_children("*","MeshInstance3D",true,false):parts[String(p.name)]=p
	w.solid(HERE.x,-.076,.032,8.1,.16,6.8)
	for side in [-1,1]:
		fence(w,3.978*side,.0,.324,6.831)
		fence(w,.0,.06+3.25*side,8.1,.24)
	for v in [[-.0,-1.05,2.202,1.15],[0.,.562,2.202,1.173],[-2.451,-2.184,1.535,.647],[-2.428,2.846,2.395,.753],[-3.556,.377,.634,2.081],[3.52,-.366,.804,2.206],[1.273,-2.617,.513,.427],[2.58,-2.955,1.51,.333],[.0,2.997,1.614,.157]]:
		fence(w,v[0],v[1],v[2],v[3])
	sun=w.sun.duplicate()
	node.add_child(sun)
	sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.light_color=Color("ffdea3")
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=8.65
	sun.shadow_normal_bias=.242
	sun.shadow_bias=.025
	sun.look_at(sun.global_position+Vector3(.574,-.588,1.),Vector3.UP)
	kitchen=w.lamp(.16,2.066,2.508,.58,"ffae61",3.93,node)
	glint=w.lamp(-2.42,1.984,-2.287,.216,"fff6cf",2.849,node)
	w.lamp(2.35,1.944,-1.71,.283,"ffecb5",3.524,node)
	shade=w.lamp(-.27,2.317,-2.445,.45,"e3f1ff",4.07,node)
	light=w.lamp(-.728,2.472,-.699,.046,"ffbc69",3.216,node)
	light.omni_attenuation=1.18
	light.shadow_enabled=true
	light.shadow_bias=.037
	light.shadow_normal_bias=.24
	preload("res://scripts/world/clock_type.gd").mark(g,node,Vector3(2.728,2.814,-2.996))
	sign=ink(g,"",BOARD,.129,"d7d9ae")
	sign.rotation.z=-.023
	chalk=ink(g,"",BOARD+Vector3(.029,-.216,0.),.052,"d7c484")
	chalk.rotation.z=-.024
	notice=ink(g,"",Vector3(3.747,1.755,1.791),.088,"c9d5b2",-PI/2.)
	ink(g,"食  品  站    值  班  表",Vector3(3.747,2.097,1.791),.078,"e9ce8d",-PI/2.)
	ink(g,"食 品 站",Vector3(-3.826,1.467,-1.71),.102,"894234",PI/2.)
	after=ink(g,"",Vector3(-3.829,1.77,-1.71),.236,"913a29",PI/2.)
	ink(g,"拿碗的，顺手把门帘挂起来。",Vector3(-2.372,1.265,3.006),.051,"ead5a4",PI)
	for i in range(5):ink(g,["吴","冯","菜","面","汤"][i],Vector3(-2.053-.258*i,1.013,2.693),.043,"584034",PI)
	for i in range(6):
		var p=perch(i)
		ink(g,["北","窗","边","第","二","排"][i],Vector3(p.x,.64,p.z-.752),.056,"695438",0,-PI/2.)
		var shadow=ink(g,"第 "+str(32+i)+" 名",p+Vector3(.0,.646,-.503),.135,"913627",0,-PI/2.)
		shadow.visible=false
		pale.append(shadow)
	parts.Abacus.position=ABA
	parts.Abacus.rotation.y=-PI/2.
	for i in 5:
		var bead=parts["Counting"+str(i)]
		beads.append(bead)
		target.append(.0)
	for i in 4:
		var low=parts["LowSeat"+str(i)]
		var dish=parts["Box"+str(i)]
		chairs.append(low)
		dishes.append(dish)
		seats_to.append(.0)
		var name=ink(g,Work.NAMES[i],Vector3(.006,.369,.054),.057,"423727",0,-PI/2.,low)
		names.append(name)
	place_chart(g)
	ink(g,"早   市",Vector3(-.96,3.12,-11.862),.341,"753631")
	ink(g,"修     表",Vector3(3.424,3.12,-11.865),.295,"504136")
	# The needle always runs through this local point. One shared strip is
	# inspected on the machine, then folded onto the table's front edge.
	cloth=MeshInstance3D.new()
	cloth.mesh=PlaneMesh.new()
	cloth.mesh.size=Vector2(.218,.368)
	cloth.mesh.subdivide_width=32
	cloth.mesh.subdivide_depth=50
	node.add_child(cloth)
	thimble=ShaderMaterial.new()
	thimble.shader=preload("res://shaders/basting.gdshader")
	cloth.material_override=thimble
	drawer=MeshInstance3D.new()
	drawer.mesh=cloth.mesh
	node.add_child(drawer)
	drawer.material_override=thimble.duplicate()
	drawer.rotation.x=PI/2.
	drawer.scale=Vector3(1.56,1.,1.18)
	drawer.position=Vector3(.612,.401,.86)
	dust=CPUParticles3D.new()
	dust.amount=98
	dust.lifetime=7.1
	dust.preprocess=6.9
	dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents=Vector3(2.5,1.4,1.86)
	dust.direction=Vector3(.43,.172,.843)
	dust.spread=27.
	dust.gravity=Vector3(.0,-.002,.0)
	dust.initial_velocity_min=.05
	dust.initial_velocity_max=.181
	dust.mesh=QuadMesh.new()
	dust.mesh.size=Vector2(.005,.005)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color=Color(.953,.818,.584,.193)
	dust.mesh.material=m
	node.add_child(dust)
	dust.position=Vector3(-1.048,1.402,-1.299)
	node.hide()

func place_chart(g):
	var t=ink(g,"五   月      点 名 簿",Vector3(-.699,.751,-1.191),.019,"703024",-.018,-PI/2.)
	t.font=g.ui.press.body
	ledger_marks.append(t)
	for j in 4:
		t=ink(g,["董小冬","董大冬","小琴","牛  牛"][j],Vector3(-.642,.752,-1.171+.021*j),.014,"413733",-.033,-PI/2.)
		ledger_marks.append(t)
	t=ink(g,"远  然",Vector3(-.504,.751,-1.105),.022,"793d30",-.1,-PI/2.)
	ledger_marks.append(t)
	t=ink(g,"找我",Vector3(1.877,1.871,-2.993),.034,"574d3e")
	t.rotation.z=-.119
	note=t

func open_ledger(how):
	for t in ledger_marks:t.visible=later
	ledger_marks[-1].visible=later and how!="guest"
	for k in ["Ration","Drawings","Letters","Snooze"]:parts[k].visible=false
	if later and how!="guest":
		var mark={"teach":"Drawings","carry":"Ration","nap":"Snooze","post":"Letters"}[how]
		parts[mark].show()
	parts.OnSundays.visible=later
	parts.BeforeNoon.visible=not later

func arrange_crease(r):
	for item in ["Pages","Pairs","Secrets"]:parts[item].hide()
	if r.has("noon_stitch"):
		var pick={"page":"Pages","spoons":"Pairs","fold":"Secrets"}[Work.pocket(r)]
		parts[pick].show()
		parts[pick].position.z=.831
		parts[pick].position.y=.552

func display_note(r):
	var kept=later and r.has("pouch_market_note")
	note.visible=kept
	parts.Memo.visible=kept
	parts.Eraser.visible=r.has("pouch_wedge")

func set_clock(minutes):
	parts.SmallHand.rotation.z=-minutes*TAU/720.
	parts.LargeHand.rotation.z=-minutes*TAU/60.

func pass_minutes(t):
	if not later:return
	from_open=minf(1.,from_open+t*.789)
	set_clock(17.*60.+7.+83.*smoothstep(0.,1.,from_open))

func move_stools(plan,now=false):
	seats=plan.duplicate()
	for i in 4:
		seats_to[i]=perch(seats[i])
		dishes[i].visible=not later or seats[i]>=3
		if now:
			chairs[i].position=seats_to[i]
			dishes[i].position=seats_to[i]+Vector3(0.,.636,-.494)
			chairs[i].rotation.y=[-.074,.061,.025,-.041][i]
			dishes[i].rotation.y=[-.113,.048,.043,-.046][i]

func count(amount,now=false):
	for i in 5:
		var y=.223 if amount>=5 else .331
		if i<4:y=(-.339+.086*i)+(.114 if amount%5>3-i else .0)
		target[i]=ABA+Vector3(.0,y,.0)
		if now:beads[i].position=target[i]

func quilt(material,trace,mark):
	var raw=PackedFloat32Array()
	for j in Work.POINTS:
		raw.append((float(trace[mini(j,trace.size()-1)])-100.)/100. if trace.size() else .0)
	material.set_shader_parameter("seam",raw)
	material.set_shader_parameter("last",float(trace.size()-1))
	material.set_shader_parameter("tailoring",mark)

func thread_line(trace,pen=.0,offset=.0):
	quilt(thimble,trace,true)
	cloth.position=NEEDLE-Vector3(pen*.084,.0,(offset-.5)*.308)
	thimble.set_shader_parameter("feed",cloth.position.z-MACHINE.z)

func motor(angle,feed):
	parts.HandWheel.rotation.x=angle
	parts.BeltWheel.rotation.x=angle*.513
	parts.Pedal.rotation.x=.201*sin(angle*.513)
	parts.SilverPin.position.y=MACHINE.y+.067-.02*(1.-cos(angle))*.5
	glint.light_energy=.452+.046*feed

func put_away(r):
	motor(.0,.0)
	glint.light_energy=.185
	var kept=r.has("noon_stitch")
	drawer.visible=kept
	quilt(drawer.material_override,r.get("noon_stitch",PackedByteArray()),false)
	cloth.visible=not kept
	thread_line(PackedByteArray())

func aftermath(r):
	for a in pale:a.hide()
	lift=-1
	move_stools(r.get("noon_seats",Work.START),true)
	count(r.get("noon_count",0),true)
	put_away(r)
	arrange_crease(r)
	display_note(r)

func enter(g,is_later):
	build(g)
	node.show()
	later=is_later
	from_open=0.
	fifth.put(g,node,fifth.REST)
	var r=g.read
	aftermath(r)
	var route=Work.result(r)
	after.text="六 月" if is_later else "5 · 1"
	sign.text=Work.LABEL[route] if is_later else "小 饭 桌"
	chalk.text=Work.NOTICE[route] if is_later else "下  午    等  人  接"
	notice.text="午后   吴秋兰\n晚上   王素梅\n门窗   陈小满" if not is_later else "人走  把灯关了\n门口留一盏"
	open_ledger(route)
	parts.Winder.visible=is_later and r.has("watch_time")
	parts.Dinner.visible=true
	parts.Dinner.rotation.z=-r.get("watch_time",8)*TAU/60.
	set_clock(17.*60.+7. if is_later else (11.*60.+40. if r.has("watch_time") else 11.*60.+33.))
	light.light_energy=1.381 if is_later else .036
	shade.light_energy=.183 if is_later else .32
	glint.light_energy=.083 if is_later else .165
	sun.light_energy=.113 if is_later else 1.038
	sun.light_color=Color("ffd391" if is_later else "ffe3ac")
	sun.look_at(sun.global_position+(Vector3(-.487,-.285,.514) if is_later else Vector3(.533,-.593,.961)),Vector3.UP)
	var env=g.room.env
	env.fog_light_color=Color("485675" if is_later else "a9b6a5")
	env.background_color=Color("687795" if is_later else "c0d5db")
	env.ambient_light_color=Color("95accc" if is_later else "b6c9be")
	env.ambient_light_energy=.253 if is_later else .43
	env.fog_density=.012 if is_later else .008
	g.room.enamel.set_shader_parameter("breeze",.51)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.lens.set_shader_parameter("cold",.0)

func slide(dt):
	ticker+=dt
	fifth.tick(dt)
	if from_open>0.:pass_minutes(dt)
	for i in 5:beads[i].position=beads[i].position.lerp(target[i],1.-exp(-dt*26.))
	for i in 4:
		var want=seats_to[i]
		if i==lift:want.y+=.136
		var v=chairs[i].position
		var amount=1.-exp(-dt*17.)
		chairs[i].position=v.lerp(want,amount)
		dishes[i].position=dishes[i].position.lerp(want+Vector3(.0,.636,-.494),amount)
		if i==lift:chairs[i].rotation.y=.068*sin(ticker*5.)
	kitchen.light_energy=(.793 if later else .361)+.024*sin(ticker*.7)

func leave():
	if node:node.hide()
