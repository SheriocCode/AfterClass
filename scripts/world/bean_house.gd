extends RefCounted
# This is Xiaoman's view of the two rooms at eight. The same clock and
# cloth frame still stand in the shop nine years later.
const P=Vector3(5980.,0.,0.)
const EYE=1.154
const BASIN=Vector3(2.247,.75,-2.498)
const CLOCK=Vector3(1.398,.911,-5.152)
const BIKE=Vector3(-1.912,.804,1.085)
const HOLE=Vector3(1.877,1.127,.0)
const TABLE=Vector3(-1.986,.93,-2.677)
const Sound=preload("res://scripts/audio/maples.gd")
const Call=preload("res://scripts/audio/leaf_call.gd")
const START={
	"cot":[Vector3(-1.071,0.,-8.45),Vector3(.293,.926,-6.519)],
	"room":[Vector3(.121,0.,-4.501),Vector3(-1.72,1.22,-2.682)],
	"pan":[Vector3(1.673,0.,-1.391),BASIN],
	"sill":[Vector3(1.427,0.,-1.344),HOLE],
	"street":[Vector3(.054,0.,2.69),BIKE]}
var root
var parts={}
var running=false
var keep=[]
var seconds=.0
var sun
var bead
var curd
var lamp
var daybreak=.0
var drop=.0
var sing=.0
var pot
var cloud=0
var stir=.0
var formed=.0
var lift=false
var lid=.0
var first=false

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("BeanMorning08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	pot=ShaderMaterial.new()
	pot.shader=preload("res://shaders/first_curd.gdshader")
	parts.Stew.material_override=pot
	curd=ShaderMaterial.new()
	curd.shader=preload("res://shaders/bean_skin.gdshader")
	parts.CurdSkin.material_override=curd
	parts.CurdSkin.extra_cull_margin=.64
	w.solid(P.x,-.128,-2.635,20.42,.256,16.024)
	for a in [[.0,-10.645,8.18,.437],[.0,5.09,18.99,.402],[.0,6.309,20.479,.421],
			[-1.964,1.094,1.772,.479],[2.708,.875,1.114,.844],[-5.177,4.801,.459,.652],
			[-3.078,-8.669,1.46,2.439],[-1.366,-9.905,1.772,.928],[1.658,-10.108,1.572,.741],
			[3.349,-8.491,1.027,3.054],[-1.986,-2.677,2.669,1.116],[-2.483,-5.381,2.997,1.948],
			[2.39,-5.523,2.947,1.294],[2.662,-2.567,2.276,1.411],[3.257,-1.474,.883,.331],[2.304,-.571,1.214,.374]]:
		w.solid(P.x+a[0],1.32,a[1],a[2],2.73,a[3])
	for s in [-1.,1.]:
		for a in [[3.968,-5.393,.245,10.94],[2.461,-6.591,3.262,.259],[2.442,.023,3.126,.258],
				[.944,-.439,.169,.927],[7.216,.176,6.95,.437],[7.883,2.258,.427,6.017],
				[4.236,.967,.486,.567],[5.288,.904,.767,.784]]:
			w.solid(P.x+s*a[0],1.338,a[1],a[2],2.877,a[3])
	illumination(g,w)
	signs(g,w)
	var mist=g.meal
	for v in [[-2.941,1.688,-5.211,1.474,1.737,.326],[-3.047,1.664,-5.483,1.047,1.477,.36],
			[-2.693,1.685,-5.14,1.534,1.435,.261],[2.087,1.009,-2.526,.376,.514,.157],
			[2.377,1.015,-2.499,.573,.59,.156],[-1.985,1.277,-2.697,.651,1.073,.17]]:
		mist.steam(g,v[0],v[1],v[2],v[3],v[4],v[5],root)
	bead=w.oval(-1.986,1.207,-2.677,.012,.026,.012,"f5e4bf",root)
	Sound.bank(g.snd)
	Call.bank(g.snd)

func signs(g,w):
	var hand=g.ui.press.hand
	w.ink("河   湾   豆   腐   坊",.0,2.631,.264,.288,"50372c",.0,.0,root)
	w.ink("一 九 九 二 年   七 月",-2.806,1.741,-10.246,.066,"854833",.0,.0,root)
	w.ink("六    日    一    二    三    四    五",-2.806,1.617,-10.245,.042,"453c35",.0,.0,root)
	for i in 4:
		var line=""
		for j in 7:line+=("%02d"%(4+i*7+j))+("  " if j<6 else "")
		w.ink(line,-2.806,1.532-.073*i,-10.242,.045,"514238" if i else "884434",.0,.0,root)
	w.ink("暑假作业",-1.337,.822,-9.918,.029,"6a432c",-.067,-PI*.5,root)
	w.ink("陈 小 满",-1.33,.822,-9.859,.024,"333c49",-.076,-PI*.5,root).font=hand
	w.ink("职 工 子 弟",3.243,.631,-1.444,.018,"3e4e59",.0,-PI*.5,root)
	for i in 3:
		w.ink(["馒   头     花   卷","日 用 百 货","修 理 自 行 车"][i],1.428+(i-1)*5.09,2.681,6.427,.306,"ded4b3",PI,.0,root).font=hand
	w.ink("秋  兰",1.838,1.464,-9.829,.078,"cfcca6",.0,.0,root).font=hand

func illumination(_g,w):
	for a in [[-1.488,1.899,-2.107,.751,"ffca88",4.256],[1.163,2.224,-5.481,.696,"ffcf8e",4.624],
			[2.688,1.93,-8.176,.424,"ffd79a",2.896],[-.881,2.12,-8.184,.598,"ffc985",4.358],[-2.881,.531,-4.211,.188,"e97336",1.665],
			[-1.194,2.918,1.191,.582,"eed59a",5.946],[1.337,1.601,5.711,.528,"ffbf73",4.133]]:
		w.lamp(a[0],a[1],a[2],a[3],a[4],a[5],root)
	w.lamp(1.874,1.415,-.535,.393,"ffdea4",1.671,root)
	lamp=w.lamp(2.287,1.473,-2.149,.258,"ffe1ad",2.451,root)
	sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees=Vector3(-15.,-58.,.0)
	sun.shadow_enabled=true
	sun.shadow_bias=.041
	sun.shadow_normal_bias=.337
	sun.directional_shadow_max_distance=33.78
	sun.light_color=Color("ffd299")

func look(g,point):
	var pair=START[point]
	g.place(P+pair[0],P+pair[1]+Vector3.UP*(1.58-EYE))
	g.eye.position.y=EYE

func enter(g,from_shop=false):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.mist.hide()
	g.girl.hide()
	g.dad.hide()
	g.late=true
	g.focusing=false
	root.show()
	running=true
	g.ui.date_card="陈小满    ·    八岁    ·    早晨四点半"
	g.ui.date_time=4.163
	g.ui.band=""
	g.ui.tape_choice=false
	g.snd.air.volume_db=-28.
	g.snd.hum.volume_db=-44.
	var env=g.room.env
	keep=[g.eye.far,env.fog_light_energy,env.fog_sun_scatter]
	g.eye.far=147.
	env.fog_light_energy=.718
	env.fog_density=.0238
	env.fog_sun_scatter=.018
	g.ui.lens.set_shader_parameter("cold",.164)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.room.enamel.set_shader_parameter("breeze",.36)
	if from_shop:g.read.erase("bean_at")
	look(g,g.read.get("bean_at","cot"))
	seconds=.0
	cloud=0
	stir=.0
	formed=.0
	lift=false
	lid=.0
	first=true
	sing=6.311
	drop=.428
	daybreak=level(g.read)
	reset_skin(g.read)
	tick(g,.0)

func leave(g):
	if not running:return
	running=false
	root.hide()
	g.eye.far=keep[0]
	g.eye.position.y=1.58
	g.room.env.fog_light_energy=keep[1]
	g.room.env.fog_sun_scatter=keep[2]
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.ui.date_time=.0

func reset_skin(r):
	parts.CurdSkin.visible=not r.has("bean_skin")
	stick(-.253,.0,.0,.0)
	parts.Bamboo.position=BASIN+Vector3(-.11,.048,-.067)
	parts.Bamboo.rotation=Vector3(-.073,.964,.0)

func stick(x,h,grip,t):
	parts.Bamboo.rotation=Vector3.ZERO
	parts.Bamboo.position=BASIN+Vector3(x,h+.024-.027*grip,.0)
	curd.set_shader_parameter("rod_x",x)
	curd.set_shader_parameter("height",h)
	curd.set_shader_parameter("held",grip)
	curd.set_shader_parameter("breath",t)

func level(r):
	var t=.28 if r.get("bean_at","cot")!="cot" else .0
	if r.has("bean_skin"):t+=.209
	if r.has("bean_song"):t+=.181
	if r.has("bean_arrive"):return 1.
	return t

func visible(p,k):
	if k=="beanmorning":return p.z>.336
	if k in ["bean_box","bean_stem"]:return p.z>.12
	if k in ["bean_sandal","bean_lesson","bean_towel","bean_lid","bean_cloth","bean_calendar"]:return p.z< -6.504
	return p.z<.0 and p.z> -6.592

func cross(g,dest):
	var p=g.player.position-P
	var target=dest-P
	if p.z< -6.77 and target.z> -6.412:return P+Vector3(.04,.88,-6.43)
	if p.z> -6.423 and target.z< -6.677 and p.z<.6:return P+Vector3(.04,.88,-6.846)
	if p.z> .376 and target.z<.0:return P+Vector3(.0,.92,-.387)
	if p.z< -.887 and target.z>.0:return P+Vector3(.0,.93,.508)
	return dest

func hint(g):
	var p=g.player.position-P
	if p.z< -6.63:return "披上衣裳，穿过门洞到前屋。妈的车在外头等。"
	if p.z>.0:return "后座上垫着红毯子。推上自行车，回到白天。"
	if not g.read.has("bean_skin"):return "蓝书包边上给你晾了一盆豆浆。要先走，门外有辆车。"
	if not g.read.has("bean_song"):return "坐到窗台下。学一声口哨，听听街那头。"
	return "穿过两扇门板。妈的车在门口，垫着红毯子。"

func tick(g,dt):
	seconds+=dt
	var env=g.room.env
	daybreak=move_toward(daybreak,level(g.read),dt*.158)
	env.ambient_light_color=Color("8394b2").lerp(Color("c6c7c1"),daybreak)
	env.ambient_light_energy=.278+.179*daybreak
	env.fog_light_color=Color("677c95").lerp(Color("c2af95"),daybreak)
	env.background_color=Color("627c99").lerp(Color("e5bc99"),daybreak)
	sun.light_energy=.137+daybreak*.67
	lamp.light_energy=.203+.041*sin(seconds*2.15)+(.102 if g.ui.game==g.beans.peel else .0)
	lid=move_toward(lid,1. if lift else .0,dt*2.41)
	parts.JarLid.position=Vector3(3.357+.256*lid,.902+.454*lid,-7.422+.188*lid)
	parts.JarLid.rotation.z=-1.22*lid
	if cloud==0:stir=.0
	else:stir=move_toward(stir,TAU,dt*3.171)
	formed=move_toward(formed,1. if cloud==2 else .0,.779*dt)
	parts.Dipper.position=Vector3(-2.941+.23*sin(stir),.918+.044*sin(stir*.5),-5.233-.136*(1.-cos(stir)))
	parts.Dipper.rotation.y=-.36*sin(stir)
	pot.set_shader_parameter("stir",stir)
	pot.set_shader_parameter("progress",formed)
	drop-=dt
	if drop<.0:
		drop=1.615+.39*cos(seconds*.351)
		if seconds>1.:
			g.snd.fx("paddle",-26.,1.728,P+TABLE)
	if drop>.295:bead.hide()
	else:
		bead.show()
		bead.position.y=1.209-.487*pow(1.-drop/.295,2.)
	if g.ui.game or g.ui.caption!="" or g.focusing or g.phase!="beanmorning":return
	var at=g.player.position-P
	if first and seconds>1.045:
		first=false
		if at.z< -6.673:g.ui.tip("王姨    小满，你的小凉鞋在床底下。",3.31)
	if at.z>1.653 and not g.read.has("bean_arrive"):
		g.read["bean_at"]="street"
		g.read["bean_arrive"]=true
		g.saves.remember_walk(g)
		g.snd.fx("creek_bell",-18.,.746,P+Vector3(3.744,.97,5.667))
		g.ui.tip("王姨    看见你妈没？她把车借给我，自己走回来的。",5.2)
	elif at.z< -3.921 and at.z> -5.64 and not g.read.has("bean_at"):
		g.read["bean_at"]="room"
		g.saves.remember_walk(g)
	sing-=dt
	if sing<.0:
		sing=12.774+3.713*cos(.971*seconds)
		g.snd.fx("creek_finch",-23.,.705+.079*sin(seconds*.382),P+Vector3(4.748,3.497,2.693))
