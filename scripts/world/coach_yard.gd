extends RefCounted

# One platform on two different days. Keep all coordinates relative to the
# luggage room so the dial, the baggage and the camera share the same origin.
const P=Vector3(3600.,0.,0.)
const TABLE=Vector3(.683,.818,.0)
const POST=Vector3(-5.153,.916,1.55)
const BUS=Vector3(.936,-.087,-4.929)
const EGG=Vector3(5.375,.0,2.76)
var root
var parts={}
var bus
var cart
var signboard
var wheels=[]
var steam=[]
var morning=[]
var evening=[]
var seconds=.0

func wall(w,x,z,a,b):
	w.solid(P.x+x,1.5,z,a,3.,b)

func make(g):
	if root:return
	var w=g.room
	root=w.load_set("CountyCoach07")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for m in root.find_children("*","MeshInstance3D",true,false):parts[m.name]=m
	w.solid(P.x-.65,-.075,1.79,17.896,.15,8.779)
	wall(w,-.65,-2.556,17.902,.254)
	wall(w,-.65,6.11,17.902,.303)
	wall(w,-9.52,1.79,.165,8.789)
	wall(w,8.23,1.79,.163,8.789)
	for x in [-7.824,-1.673,4.26,8.18]:
		for z in [-.933,5.351]:wall(w,x,z,.421,.437)
	for x in [-5.479,1.988]:wall(w,x,5.553,2.484,.568)
	for pos in [Vector2(-7.73,4.689),Vector2(3.981,4.692),Vector2(-7.81,1.863),Vector2(7.783,-.528),Vector2(-6.122,5.04)]:
		wall(w,pos.x,pos.y,.362,.362)
	wall(w,TABLE.x,.0,2.377,1.256)
	wall(w,-5.153,.324,3.784,3.492)
	wall(w,-2.739,1.444,.709,.693)
	for i in range(-2,3):wall(w,EGG.x+.189*i,EGG.z+.238*i,.706,.709)
	bus=w.pivot(BUS,root)
	parts.Coach.reparent(bus,false)
	for i in 4:
		var wheel=parts["CoachWheel"+str(i)]
		wheel.reparent(bus,false)
		wheels.append(wheel)
	cart=w.pivot(EGG,root)
	cart.rotation.y=-.907
	letters(g,w)
	vapour()
	lights(w)
	root.hide()

func letters(g,w):
	for pair in [["县城  —  省城",-.372,1.797,1.314,.168],["直   达",3.745,1.733,1.344,.183],["核载  41人",-1.918,1.319,1.287,.084]]:
		var label=w.ink(pair[0],pair[1],pair[2],pair[3],pair[4],"7d342c",0,0,bus)
		if pair[1]==-.372:label.rotation.z=-.039
	w.ink("2",-.65,3.224,-.838,.408,"f8e8b7",0,0,root)
	signboard=w.ink("省 城     06:10",.744,3.218,-.838,.251,"f3e8cb",0,0,root)
	for x in [-7.824,-1.673,4.26,8.18]:
		w.ink("站\n台" if x==4.26 else "候\n车",x,2.304,-.643,.165,"403729",.0,.0,root)
		w.ink("凭票\n上车",x,1.774,-.66,.079,"5d4233",.0,.0,root).font=g.ui.press.hand
	w.ink("行 李  ·  寄 存",TABLE.x,.612,.676,.096,"f3e6bf",.0,.0,root)
	w.ink("茶 叶 蛋",.0,1.756,-.288,.215,"7b3323",0,0,cart).font=g.ui.press.hand
	w.ink("五 角 一 个",.0,.59,.475,.139,"824437",0,0,cart).rotation.z=-.015
	w.ink("车 站 邮 政 代 办 所",POST.x,2.59,1.314,.276,"f1e8ba",0,0,root)
	w.ink("信   函\n本 埠\n每20克\n六 角",POST.x-1.357,1.808,1.193,.074,"623a26",0,0,root)
	w.ink("出 售\n邮 票\n信 封\n信 纸",POST.x+1.333,1.808,1.195,.077,"385147",0,0,root)
	w.ink("信   筒",-2.739,1.304,1.837,.077,"e2c893",0,0,root)
	w.ink("开 箱 时 间",-2.739,.842,1.819,.045,"783022",0,0,root)
	w.ink("08:30\n16:30",-2.739,.68,1.826,.055,"403729",0,0,root)

func vapour():
	var bead=SphereMesh.new()
	bead.radius=.044
	bead.height=.146
	bead.radial_segments=8
	bead.rings=4
	for i in 12:
		var puff=MeshInstance3D.new()
		puff.mesh=bead
		var fog=StandardMaterial3D.new()
		fog.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		fog.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		puff.material_override=fog
		cart.add_child(puff)
		steam.append(puff)

func lights(w):
	for x in [-5.712,.713,5.866]:
		var lamp=w.lamp(x,3.437,1.489,.541,"eaefc6",6.42,root)
		lamp.shadow_enabled=x==.713
		lamp.shadow_bias=.051
		lamp.shadow_normal_bias=.544
		evening.append(lamp)
		evening.append(w.lamp(x,3.338,4.489,.482,"c5d9df",5.618,root))
		evening.append(w.lamp(x,3.311,-1.83,.743,"e3e0bd",5.369,root))
	w.lamp(5.342,1.75,3.11,.36,"ffbf80",2.42,root)
	w.lamp(-4.861,2.222,2.117,.613,"ffe2ae",3.241,root)
	w.lamp(-.15,2.02,.813,.326,"fff5da",2.767,root)
	w.lamp(2.356,1.79,1.233,.363,"f5d4ab",3.08,root)
	var sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-19.,-152.,.0)
	sun.shadow_enabled=true
	sun.shadow_bias=.061
	sun.shadow_normal_bias=.423
	sun.directional_shadow_max_distance=39.
	sun.light_color=Color("ffd499")
	sun.light_energy=1.106
	morning.append(sun)
	morning.append(w.lamp(-4.82,2.763,-6.136,1.912,"ffdd95",9.881,root))
	evening.append(w.lamp(-6.349,4.617,-9.728,1.947,"ffa458",9.61,root))

func enter(g,early):
	make(g)
	root.show()
	seconds=.0
	bus.visible=early
	bus.position=BUS
	for wheel in wheels:wheel.rotation.z=.0
	for lamp in morning:lamp.visible=early
	for lamp in evening:lamp.visible=not early
	signboard.text="省 城     06:10" if early else "明 早     06:10"
	g.snd.air.volume_db=-24. if early else -26.
	g.snd.hum.volume_db=-33.
	g.room.enamel.set_shader_parameter("breeze",.836)
	var env=g.room.env
	env.fog_light_color=Color("c9b089" if early else "556580")
	env.fog_sun_scatter=.036
	env.background_color=Color("d4bf97" if early else "45546f")
	env.ambient_light_color=Color("caccca" if early else "a7bacf")
	env.ambient_light_energy=.448 if early else .337
	env.fog_density=.031 if early else .042
	g.ui.lens.set_shader_parameter("cold",.036 if early else .154)
	g.girl.visible=early
	g.girl.stand(true)
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.following=early
	g.girl.feeling=.32
	g.girl.position=P+Vector3(2.239,.0,.161)
	g.girl.rotation.y=-.52
	g.girl.stride=.0
	g.girl.update_contact()
	g.focusing=false
	if early:g.place(P+Vector3(-.278,.0,4.329),P+Vector3(.964,1.29,-1.34))
	else:g.place(P+Vector3(-2.027,.0,4.887),P+Vector3(-4.677,1.36,1.42))
	tick(.0)

func leave(g):
	if not root or not root.visible:return
	root.hide()
	g.ui.lens.set_shader_parameter("cold",.0)
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.girl.stride=.0
	g.girl.speaking=false
	g.focusing=false

func tick(dt):
	seconds+=dt
	for i in steam.size():
		var node=steam[i]
		var t=fposmod(.51*seconds+.387*i,1.)
		var a=2.42*i+seconds
		node.position=Vector3(-.201+.093*cos(a)-t*t*.166,1.159+.442*t,.086*sin(a))
		node.scale=Vector3(.436+t,.372+t,.612+t)
		node.rotation.z=t*.357
		node.material_override.albedo_color=Color(.91,.87,.793,.043*sin(PI*t))

func board(g):
	g.girl.position=P+Vector3(3.15,.0,-2.14)
	g.girl.rotation.y=-.284
	g.girl.update_contact()
	g.hold_view(P+Vector3(2.418,.0,-.42),P+Vector3(3.132,1.362,-2.336),49.)

func drive(g,t):
	var x=t*t*5.36
	bus.position.x=BUS.x+x
	for wheel in wheels:wheel.rotation.z=-x/.456
	g.girl.hide()
	g.hold_view(P+Vector3(1.787,.0,-1.486),P+Vector3(2.322+.363*x,1.53,-4.67),58.)
