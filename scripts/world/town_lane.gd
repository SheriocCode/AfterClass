extends RefCounted
# Daylight is continuous across the street and the three interiors.
const P=Vector3(3800.,0.,0.)
const BEAM=Vector3(-10.37,2.387,-2.785)
const BOARD=Vector3(-2.56,.874,-2.631)
const STOP=Vector3(11.142,1.,3.281)
const BLACKBOARD=Vector3(8.597,1.139,-2.548)
const South=preload("res://scripts/world/flour_yard.gd")
const Foot=preload("res://scripts/world/footpath.gd")
const MARKS=[
	[-12.,0.,3.4],[-9.33,0.,2.17],[-6.2,0.,2.69],[-2.59,0.,2.26],[1.,0.,2.79],
	[4.,0.,2.497],[6.72,0.,2.33],[9.5,0.,3.42],[11.,0.,4.682],[13.54,0.,4.48],
	[-9.41,0.,-.665],[-8.68,0.,-1.989],[-7.931,0.,-3.867],[-10.814,0.,-4.276],
	[-2.57,0.,-.922],[-2.732,0.,-1.718],[-.562,0.,-1.922],[-.549,0.,-4.125],
	[6.748,0.,-.22],[6.719,0.,-1.855],[6.523,0.,-4.223],[6.524,0.,-5.29],[8.603,0.,-1.543],
	[-10.974,0.,-1.646],[-4.727,0.,-1.971],[-4.925,0.,-3.949]]
const PATHS=[[0,1,2,3,4,5,6,7,8,9],[1,10,11,12,13],[10,23],[3,14,15,16,17],
	[15,24,25],[6,18,19,20,21],[19,22]]
var companion=Foot.new(MARKS+South.WALK,PATHS+South.CONNECTIONS)
var root
var parts={}
var ready_marks=[]
var seals=[]
var vapour=[]
var shadows=[]
var seconds=.0
var stop_swing=false
var bead
var last=[]
var sky_light
var entered=false

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("TownStrip08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	# The east end of the bridge is visible all the way to the bend.
	w.solid(P.x, -.105,-.739,30.669,.21,17.431)
	for a in [[-14.99,.0,.293,18.],[14.791,.0,.292,18.],[-11.654,7.544,7.34,.189],[12.16,7.544,5.25,.189],[.0,-8.437,30.,.284],
			[-14.132,-3.059,1.891,7.24],[-5.435,-6.675,16.46,.312],[4.756,-8.098,3.99,.511],[-5.5,-3.145,.612,6.713],
			[-11.951,.023,3.139,.261],[-5.974,.023,4.849,.266],[.707,.023,4.349,.259],
			[-10.439,-.61,.128,1.635],[-8.32,-.61,.128,1.634],[-3.647,-.61,.138,1.615],[-1.532,-.61,.139,1.617],
			[-10.37,-2.785,2.421,1.122],[-6.501,-2.748,1.166,3.723],[-12.3,-5.328,1.842,1.576],
			[-9.813,-5.864,7.126,1.867],[-2.56,-2.899,3.273,1.201],[.603,-3.36,1.54,4.41],
			[-3.582,-5.709,2.559,1.423],[-.334,-5.963,3.169,.773],
			[2.365,-4.037,.871,8.447],[11.892,-4.113,2.012,8.522],[4.06,.0,3.121,.47],
			[9.757,.0,3.829,.481],[4.123,-4.09,3.088,.364],[9.348,-4.09,3.124,.371],
			[8.966,-2.603,2.127,.877],[3.679,-1.817,1.231,3.132],[4.812,-3.229,1.152,.661],
			[10.156,-1.,1.018,1.486],[4.121,-5.153,1.927,.391],[9.3,-4.969,1.897,.372],
			[6.558,-6.46,2.484,.961],[8.637,-7.961,3.96,.991],
			[-11.531,.585,2.544,.851],[-7.283,.507,1.704,.427],[-4.541,.521,2.052,.686],
			[.519,.471,2.17,.536],[11.623,3.084,2.508,1.436]]:
		w.solid(P.x+a[0],1.46,a[1],a[2],3.35,a[3])
	for x in [-14.498,-13.814,-6.486,-5.52,1.551,2.42,11.708,12.824]:
		w.solid(P.x+x,1.51,1.102,.429,3.28,.469)
	labels(g,w)
	seal_set(g,w)
	steam(w)
	light(w)
	parts.MoonPress.hide()
	parts.NewCake.hide()
	root.hide()

func labels(g,w):
	for a in [["河    湾    豆    腐    坊",-9.462,2.832,.322,.332,"553d26"],
			["兴   隆   号      ·      月   饼",-1.641,2.827,.322,.328,"f3d496"],
			["中   医   诊   所",6.726,2.67,.747,.225,"ebd7a2"],
			["星 期 三 休 息",8.597,1.273,-2.545,.122,"d5d6bb"],["有事去家里找",8.632,1.029,-2.545,.074,"b3bda7"],
			["豆 浆    热 的",-11.81,.74,.141,.106,"f7e2ba"],["老 卤 点 的",-7.191,.736,.141,.094,"f3debe"],
			["来 料 加 工",.192,.736,.141,.11,"f5deb7"],["五 仁    枣 泥",-4.233,.737,.141,.098,"f6ce9e"],
			["河 湾   ·   县 城",11.721,2.137,1.244,.034,"463734"]]:
		var tag=w.ink(a[0],a[1],a[2],a[3],a[4],a[5],0,0,root)
		if a[2]<2.5:tag.font=g.ui.press.hand
	for i in 7:
		var heading=["医德高尚","妙手回春","杏林春暖","一片丹心","医者仁心","情暖乡邻","春满人间"][i]
		var upper=[2.48,2.62,2.13,2.33,2.47,2.51,2.74][i]
		for j in 4:
			w.ink(heading[j],3.058+i*.56,upper-.284-j*(.375 if i==2 else .293),-8.098+i*.068,.217,"e0af66",.0,.0,root).font=g.ui.press.hand
	for i in 8:
		w.ink(["甘草","陈皮","桔梗","黄芪","山楂","茯苓","枳实","当归"][i],7.007+i*.464,1.428,-7.406,.056,"3a2620",0,0,root)
	for i in 2:
		w.ink("喜\n逢\n盛\n世" if i==0 else "福\n满\n人\n家",5.346+i*2.76,1.326,.239,.141,"e0af66",0,0,root).font=g.ui.press.hand

func seal_set(_g,w):
	# Repeated impressions can be inspected from the street. Every motif
	# is a raised line with the same outline on the wooden sample and bun.
	for j in 4:
		var a=w.pivot(BOARD+Vector3.UP*.102,root)
		a.hide()
		seals.append(a)
		var b=w.pivot(Vector3(-3.12+.374*j,.93,-3.064),root)
		b.scale=Vector3.ONE*.63
		ready_marks.append(b)
		for parent in [a,b]:
			var c="804222" if parent==a else "ddbf84"
			var shape=[[[.0,.052],[-.064,.0],[.0,-.054],[.076,.0],[.0,.052],[-.087,-.054],[-.091,.063],[-.04,.023]],
				[[-.071,.071],[-.071,-.013],[.0,-.077],[.068,-.013],[.068,.071],[.022,.071],[.022,.008],[-.02,.008],[-.02,.071],[-.071,.071]],
				[[-.071,-.021],[.0,-.081],[.071,-.021],[.0,.065],[-.071,-.021],[.0,-.004],[.071,-.021]],
				[[.0,-.075],[.025,-.031],[.084,-.01],[.031,.024],[.0,.084],[-.033,.027],[-.083,.0],[-.033,-.02],[.0,-.075]]][j]
			var before=null
			for pair in shape:
				var pos=Vector3(pair[0],.0,pair[1])
				if before!=null:w.tube(before,pos,.0086,c,parent)
				before=pos
			if j==0:w.oval(.032,.0,-.014,.017,.009,.017,c,parent)
			if j==2:w.tube(Vector3(.0,0.,.065),Vector3(.0,.0,-.056),.008,c,parent)
			if j==3:w.oval(.0,.0,.0,.032,.009,.032,c,parent)

func shape(_w,a,b,c):
	var o=MeshInstance3D.new()
	var ball=SphereMesh.new()
	ball.radius=.5
	ball.height=1.
	ball.radial_segments=9
	ball.rings=6
	o.mesh=ball
	var fog=StandardMaterial3D.new()
	fog.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fog.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	fog.albedo_color=c
	o.material_override=fog
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(o)
	o.position=a
	o.scale=b
	return o

func steam(w):
	bead=shape(w,Vector3.ZERO,Vector3(.027,.04,.027),Color("fff1d5"))
	for i in 15:vapour.append(shape(w,Vector3.ZERO,Vector3.ONE,Color("dbd1ae22")))
	for a in [[-10.37,-2.861,3.04,1.62],[-6.573,-2.486,1.821,4.646],[-2.566,-2.93,4.,1.861],[11.634,3.,3.619,1.747],[8.937,-2.509,2.623,1.224]]:
		shadows.append(shape(w,Vector3(a[0],.013,a[1]),Vector3(a[2],.009,a[3]),Color("231c1944")))

func light(w):
	for spec in [[-10.262,2.213,-2.257,.582],[-7.351,1.88,-2.492,.234],[-12.169,1.33,-5.131,.323],[-2.283,2.212,-2.068,.708],[-3.675,1.2,-4.631,.663],[.118,2.317,-2.871,.336],[6.401,2.18,-5.642,.766],[8.271,2.628,-2.577,.25]]:
		w.lamp(spec[0],spec[1],spec[2],spec[3],"ffdb9c",4.93,root)
	sky_light=DirectionalLight3D.new()
	root.add_child(sky_light)
	sky_light.rotation_degrees=Vector3(-26.,-43.,.0)
	sky_light.shadow_enabled=true
	sky_light.shadow_bias=.054
	sky_light.shadow_normal_bias=.43
	sky_light.directional_shadow_max_distance=48.
	sky_light.light_energy=.736
	sky_light.light_color=Color("ffd496")

func enter(g):
	build(g)
	root.show()
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.dad.hide()
	g.late=true
	g.ui.band=""
	g.ui.date_card="镇上    ·    2001 年 7 月 %d 日"%(29 if g.read.has("north_shift") else 26)
	g.ui.date_time=4.2
	parts.ClothFlower.rotation.z=.0 if g.read.get("town_reply")=="pin" else .636
	g.ui.tape_choice=false
	g.focusing=false
	g.girl.stand(true)
	g.girl.show()
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.following=true
	g.girl.feeling=.39
	g.place(P+Vector3(-13.826,0.,4.708),P+Vector3(-6.447,1.611,.274))
	companion.start(g,P,Vector3(-11.73,0.,3.45))
	var env=g.room.env
	last=[env.fog_sun_scatter,env.fog_light_energy,g.eye.far]
	g.eye.far=171.
	env.fog_light_color=Color("b9b99e")
	env.fog_light_energy=.816
	env.background_color=Color("a8bdba")
	env.ambient_light_color=Color("bdccdf")
	env.ambient_light_energy=.487
	env.fog_density=.0127
	env.fog_sun_scatter=.051
	g.snd.air.volume_db=-22.
	g.snd.hum.volume_db=-37.
	g.ui.lens.set_shader_parameter("cold",.08)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.room.enamel.set_shader_parameter("breeze",.727)
	entered=true
	stop_swing=false
	tick(g,.0)

func leave(g):
	if not entered:return
	root.hide()
	entered=false
	companion.stop(g)
	g.room.env.fog_sun_scatter=last[0]
	g.room.env.fog_light_energy=last[1]
	g.eye.far=last[2]
	g.room.enamel.set_shader_parameter("breeze",.0)

func tick(g,dt):
	seconds+=dt
	if not g.focusing and not g.ui.game:companion.walk(g,P,dt)
	if g.read.get("town_reply")=="pin":parts.ClothFlower.rotation.z=move_toward(parts.ClothFlower.rotation.z,.0,dt*1.343)
	if not stop_swing:
		parts.CheeseCloth.rotation.z=.062*sin(seconds*1.834)
		var drop=fposmod(1.7*seconds,1.)
		bead.position=BEAM+Vector3(.061*sin((seconds-.348*drop)*1.834),-1.181-.452*drop*drop,0.)
	for i in vapour.size():
		var t=fposmod(seconds*.618+i*.33,1.)
		var a=i*2.394+seconds*.479
		var vap=vapour[i]
		vap.position=Vector3(-12.19+.349*cos(a)+t*.226,.896+1.29*t,-5.248+.216*sin(a))
		vap.scale=Vector3(.218+t*.528,.227+t*.799,.236+t*.662)
		vap.material_override.albedo_color=Color(.936,.927,.808,.063*sin(PI*t))
