extends "res://scripts/room.gd"
var hallway_light=[]
var copies=[]
var parents=[]
var flakes
var lamps=[]
var gate
var hall_end
var tin
var gate_block
var clock_light

func expand():
	for z in [9,17]:
		box(1.4,-.08,z,11.2,.145,8,"8b877b")
		box(1.4,3.65,z,11.2,.2,8,"d7d1bf")
		box(6.83,1.8,z,.3,3.6,8,"b9b59f")
		box(6.66,.66,z,.07,1.32,8,"446352")
		box(0,1.82,z+3.97,8,3.64,.14,"d3cab6")
		box(0,.668,z+3.88,8,1.33,.14,"45746d")
		box(-4,1.8,z,.18,3.6,8,"aeb1a9")
		box(4,.54,z,.18,1.08,8,"48756c")
		box(4,3.1,z,.18,1.1,8,"e4d9ba")
		box(4,1.09,z,.32,.07,8,"aaa694")
		box(4,1.32,z-3.2,.21,2.64,1.6,"6c422d")
		box(4.11,1.78,z-3.2,.02,.8,1.23,"233535")
		oval(4.16,1.,z-2.6,.12,.12,.12,"ac9155")
		ink("高二 · 四班" if z==9 else "高二 · 五班",4.11,2.92,z-3.2,.187,"18171d",PI/2)
		for j in 6:
			box(4,1.8,z-2.36+j*1.25,.11,1.54,.05,"3b4c49")
		for y in [1.16,2.48]:
			box(4,y,z,.12,.06,8,"444e4a")
		for j in 4:
			var p=z-2.55+1.7*j
			box(-3.89,2,p,.09,1.8,1.46,"182239" if z==9 else "321c26")
			box(-3.81,2,p,.035,1.78,.04,"556066")
			box(-3.81,2.41,p,.035,.05,1.49,"556066")
			box(-3.81,1.1,p,.3,.08,1.53,"929793")
			for k in 11: box(-3.76,.58,p-.61+k*.119,.23,.739,.074,"93978b")
		for dz in [-1.9,0.,1.9]:
			for x in [-2.45,0,2.45]:
				box(x,.76,z+dz,1.35,.081,.49,"ab7744")
				box(x,.645,z+dz,1.3,.154,.4,"764a2e")
				box(x,.54,z+dz+.53,1.27,.078,.28,"a07948")
				for s in [-1,1]:
					box(x+s*.54,.27,z+dz+.53,.048,.54,.052,"39413c")
					box(x+s*.54,.326,z+dz,.05,.652,.09,"344242")
					box(x+s*.375,.84,z+dz,.224,.088,.29,"d5ceb3")
					box(x+s*.375,.885,z+dz,.224,.008,.29,"8d392c")
		for j in 10:
			box(5.4,-.004,z-3.7+.8*j,2.55,.005,.006,"676766")
		hallway_light.append(lamp(5.55,2.89,z,.48,"e2ebd5",5.1))
		box(5.4,3.41,z,.24,.18,1.35,"6e7771")
		var panel=box(5.4,3.31,z,.218,.033,1.28,"f1f8ee",self)
		panel.material_override=light_mat
		lamp(-1.6,2.56,z+.2,.89,"afd9ff" if z==9 else "eb8662",5.6)
		var other = preload("res://scripts/father.gd").new()
		add_child(other)
		other.make(self,true)
		other.position=Vector3(-2.78,0,z+.53)
		other.rotation.y=PI
		other.following=false
		copies.append(other)
		other.hide()
	solid(6.82,1.8,13,.31,3.6,16.)
	solid(4,1.8,13,.24,3.6,16.)
	solid(5.4,-.09,13,3,.16,16.)
	solid(5.4,1.8,21,3,3.6,.18)
	hall_end=solid(5.4,1.6,5,3,3.2,.16)
	hall_end.disabled=true
	box(5.4,1.8,21,3,3.6,.18,"c1bcaa")
	box(5.4,1.22,20.85,1.38,2.55,.16,"29191d")
	box(5.4,1.22,20.74,1.2,2.44,.13,"60332d")
	for y in [.67,1.82]:
		box(5.4,y,20.65,.97,.896,.08,"4d2622")
	oval(5.81,1.07,20.59,.128,.128,.125,"d5bb76")
	oval(5.4,1.56,20.59,.049,.049,.05,"b4a67e")
	box(5.4,1.9,20.59,.36,.36,.022,"ad2720",null,Vector3(0,0,PI/4))
	ink("福",5.4,1.9,20.571,.205,"edb746",PI)
	ink("4 0 2",5.4,2.73,20.89,.18,"222222",PI)
	lamp(5.4,2.93,19.96,.83,"ff793b",3.45)
	lamp(5.52,2.89,-2,.62,"d0dded",5.)
	box(6.61,1.92,1,.08,1.11,2.43,"6c533f")
	box(6.55,1.92,1,.04,1.04,2.34,"e0d6bf")
	ink("走 廊 内 请 保 持 安 静",6.516,1.92,1,.155,"7d281a",-PI/2)
	for p in [Vector3(0,0,-2.08),Vector3(2.44,0,-.70),Vector3(-2.42,0,1.955),Vector3(.28,0,3.335),Vector3(-2.42,0,-.70)]:
		var n=pivot(p)
		oval(0,.85,0,.54,.77,.383,pick(["3a3336","433646","4c3332","233044"]),n)
		oval(0,1.26,0,.305,.357,.31,"2b2830",n)
		oval(0,1.23,-.09,.275,.29,.19,"946657",n)
		box(0,.461,-.21,.39,.165,.51,"252931",n)
		parents.append(n)
		n.hide()
	tin=pivot(Vector3(-2.14,.836,.244))
	# Rolled seams, inset lid and a worn paper seal.
	for layer in [[-.032,.012,.188,.12,"b8aa84"],[0,.066,.189,.122,"265d66"],
			[.026,.007,.194,.126,"af9263"],[.035,.013,.196,.128,"dac395"],
			[.041,.004,.182,.114,"306268"],[.043,.002,.173,.105,"ead7ae"]]:
		var p=box(0,layer[0],0,layer[2],layer[1],layer[3],layer[4],tin)
		p.material_override=paint(layer[4]).duplicate()
		p.material_override.metallic=.32
		p.material_override.roughness=.51
	for side in [-1,1]:
		box(side*.069,.045,0,.001,.0008,.072,"a45335",tin)
		box(0,.045,side*.036,.139,.0008,.001,"a45335",tin)
		oval(side*.069,.045,-.036,.006,.001,.006,"a45335",tin)
		oval(side*.069,.045,.036,.006,.001,.006,"a45335",tin)
	box(.046,.024,-.0645,.021,.035,.0012,"9f4c37",tin)
	ink("薄 荷 糖",0,.046,-.005,.029,"17444b",PI,-PI/2,tin)
	ink("清 凉  ·  留 香",0,.046,.02,.009,"9d4933",PI,-PI/2,tin)
	tin.hide()
	batch()
	street()
	batch()

func street():
	box(30,-.18,0,36,.34,36,"c1cbd4")
	for s in [-1,1]:
		solid(30+s*5,1,0,.43,2.2,16)
		solid(30,1,s*7,10,2.2,.24)
		box(30+s*5,.4,0,.45,.86,15,"884d3d")
		box(30+s*5,.88,0,.48,.075,15,"e9eced")
		for i in 35:
			box(30+s*5,1.47,-7.4+i*.43,.054,1.27,.05,"344447")
		box(30+s*5,1.87,0,.09,.071,15,"344447")
		box(30+s*3.9,1.75,-6.8,1.,3.54,1.,"835341")
		box(30+s*3.9,3.55,-6.8,1.12,.16,1.12,"e9eced")
		tube(Vector3(30+s*3,0,-3),Vector3(30+s*3,4.7,-3),.116,"303e46")
		box(30+s*2.6,4.7,-3,.95,.12,.27,"292e34")
		var l=box(30+s*2.26,4.625,-3,.42,.054,.27,"ffffff",self)
		l.material_override=light_mat
		lamps.append(lamp(30+s*2.26,4.41,-3,2.9,"ffad53",8.0))
		var tree=Vector3(30+s*4,0,1)
		tube(tree,tree+Vector3(.15,6,0),.25,"392e2d")
		for j in 12:
			var a=tree+Vector3(.1,rand.randf_range(1.7,5),0)
			tube(a,a+Vector3(rand.randf_range(-1.6,1.6),2,rand.randf_range(-1,1)),.08,"302826")
	for i in 7:
		var x=27+i*.385
		for j in 2:
			var hoop=TorusMesh.new()
			hoop.outer_radius=.34
			hoop.inner_radius=.297
			hoop.rings=20
			hoop.ring_segments=6
			var wheel=MeshInstance3D.new()
			wheel.mesh=hoop
			wheel.material_override=paint("20232b")
			add_child(wheel)
			wheel.rotation.z=PI/2
			wheel.position=Vector3(x,.34,2+j*1.09)
			tube(wheel.position,Vector3(x,.84,2.34+j*.67),.045,"3d4d53")
		box(x,.84,2.99,.19,.083,.27,"242226")
		box(x,.89,2.99,.193,.032,.279,"e0e6ea")
		box(x,.661,2.59,.04,.055,.74,"594138")
		box(x,.968,2.37,.51,.049,.052,"262831")
		tube(Vector3(x,.66,2.34),Vector3(x,.97,2.37),.049,"534a43")
	solid(28.1,.58,2.49,3.18,1.16,2)
	for i in 3:
		var x=18+i*12
		box(x,4,-17,11,12,5,"494a58")
		for j in 5:
			for k in 5:
				var pane=box(x-4+2*k,1+j*2,-14.46,.94,1.17,.08,"212635",self)
				if rand.randf()<.29: pane.material_override=light_mat
	box(30,2,6.9,10,4,.32,"9d8876")
	ink("市 第 六 中 学",26.1,1.8,-6.285,.09,"f6dec8")
	ink("市\n第\n六\n中\n学",33.9,1.95,-6.285,.377,"f9ebd5")
	flakes=CPUParticles3D.new()
	add_child(flakes)
	flakes.position=Vector3(30,5.7,-2)
	flakes.amount=1650
	flakes.lifetime=8
	flakes.preprocess=7
	flakes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents=Vector3(7,.4,10)
	flakes.gravity=Vector3(.055,-.082,0)
	flakes.direction=Vector3(.18,-1.,.12)
	flakes.initial_velocity_min=.59
	flakes.initial_velocity_max=.99
	flakes.scale_amount_min=.004
	flakes.scale_amount_max=.019
	flakes.mesh=QuadMesh.new()
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale=true
	m.albedo_color=Color("e5eaf1")
	flakes.mesh.material=m
	flakes.emitting=false
	flakes.hide()
