extends RefCounted
# Mooncake shop from TownStrip08: same street frontage and sign, tin
# table pushed against the side wall to make room for the evening orders.
const P=Vector3(6320.,.0,.0)
const FIRE=Vector3(-1.184,1.216,-4.612)
const TEA=Vector3(2.637,.839,1.032)
const BIKE=Vector3(-3.234,.908,1.049)
const CART=Vector3(4.393,.871,3.969)
const PRESS=Vector3(.949,1.034,-5.377)
const Paper=preload("res://scripts/world/tying_table.gd")
const Foot=preload("res://scripts/world/footpath.gd")
const Sfx=preload("res://scripts/audio/thin_tin.gd")
const START=[
	[Vector3(-1.642,0.,4.316),Vector3(.166,1.54,-.652),Vector3(.641,0.,2.48)],
	[Vector3(-.366,0.,-2.486),FIRE,Vector3(.725,0.,-3.186)],
	[Vector3(1.323,0.,-1.806),Paper.C+Vector3.UP*.198,Vector3(.886,0.,-3.524)],
	[Vector3(1.936,0.,2.548),TEA,Vector3(.813,0.,2.094)]]
const MARKS=[
	[-4.721,0,2.89],[-2.16,0,2.936],[.027,0,2.226],[.04,0,.581],
	[.0,0,-.926],[.0,0,-1.986],[-.494,0,-3.256],[-1.653,0,-3.977],
	[1.547,0,-3.635],[1.396,0,-1.724],[2.563,0,-1.618],[1.044,0,-4.401],[3.256,0,-3.742],
	[2.602,0,2.22],[3.471,0,3.678],[2.648,0,4.831],[-.815,0,4.382]]
const LINKS=[[0,1,2,3,4,5,6,7],[6,8,9,5],[4,9,10],[8,11],[8,12],[2,13,14,15,16,1]]
var root
var parts={}
var running=false
var compress=.0
var nose=.0
var friend=Foot.new(MARKS,LINKS)
var sheet=Paper.new()
var keep=[]
var mats=[]
var heat=[]
var crumb
var seconds=.0
var bell=.0
var glow=[]
var bulbs=[]
var knots=[]
var name_tag
var chalk
var laces
var lunar

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("OvenShift08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	w.solid(P.x,-.109,-.124,24.,.218,16.45)
	for a in [[.0,6.131,21.,.41],[6.608,3.49,.422,8.],[-5.996,3.214,.448,7.674],
			[-3.702,-.016,5.418,.446],[3.87,-.016,5.766,.446],
			[-1.071,-.723,.196,1.452],[1.062,-.723,.196,1.452],
			[-2.747,-3.361,.21,6.792],[4.546,-3.126,.231,6.781],[.821,-6.391,7.499,.286],
			[-2.049,-2.628,1.128,2.341],[-1.031,-5.204,2.486,2.159],
			[.948,-5.565,1.575,1.42],[3.093,-5.824,2.492,1.527],[3.412,-4.42,1.946,.932],
			[3.349,-2.632,2.121,1.36],[3.25,-.761,2.365,.807],
			[-2.079,.411,1.558,.572],[-3.573,1.,2.114,.981],
			[2.644,.856,2.058,1.211],[4.631,1.041,1.664,1.434],[4.922,4.218,2.144,1.448]]:
		w.solid(P.x+a[0],1.408,a[1],a[2],2.874,a[3])
	for n in 12:
		var m=ShaderMaterial.new()
		m.shader=preload("res://shaders/browning.gdshader")
		parts["Baking"+str(n)].material_override=m
		mats.append(m)
		heat.append(Vector2(.17,.11))
	sheet.create(g,self)
	decorate(g,w)
	lighting(w)
	Sfx.bank(g.snd)

func decorate(g,w):
	var hand=g.ui.press.hand
	w.ink("河  湾  月  饼  铺",.912,2.82,.322,.417,"efd098",.0,.0,root)
	w.ink("豆  腐  坊",-6.488,2.606,.095,.252,"ba9d78",.0,.0,root)
	w.ink("中  医  诊  所",9.079,2.606,.095,.242,"bfa682",.0,.0,root)
	w.box(-1.792,1.794,.244,.958,1.012,.034,"bba473",root,Vector3(0,.034,.071))
	for i in 3:
		var l=w.ink(["八月十四","来 料 加 工","捎  到  县  里"][i],-1.792,2.057-.264*i,.293,[.149,.147,.108][i],["7f2f23","403528","423929"][i],.0,.0,root)
		l.font=hand
		l.rotation.z=.071
	w.ink("双   雀   牌",-.992,1.914,-4.754,.085,"d2b896",.0,.0,root)
	w.ink("八 月 十 四",2.492,.846,-.969,.027,"663d36",.0,-PI*.5,root)
	w.ink("秋 兰         捎",2.761,.847,-.944,.024,"354246",.0,-PI*.5,root).font=hand
	# The final parcel on the cab can be inspected after writing a name.
	name_tag=w.ink("",CART.x,.878,CART.z,.039,"793929",-.226,-PI*.5,root)
	name_tag.font=hand
	w.box(CART.x,.864,CART.z,.298,.018,.169,"d4b477",root,Vector3(.0,-.226,.0))
	w.box(2.713,2.511,-6.4,.656,.471,.023,"cfb785",root)
	w.ink("工 号  016",2.713,2.586,-6.382,.079,"7a3927",.0,.0,root)
	w.ink("晚  班",2.711,2.424,-6.382,.106,"523a32",.0,.0,root)
	child_picture(w)
	var grain=w.ink("精  粉  二  等",3.548,.284,-4.312,.036,"d2b277",.0,.0,root)
	grain.rotation.z=PI
	chalk=w.ink("中 秋 快 乐",3.548,.213,-4.314,.047,"ebd9b7",.0,.0,root)
	chalk.font=hand
	chalk.rotation.z=.08
	for i in 16:
		var p=w.oval(.0,.0,.0,.009,.008,.016,"c28d52" if i%3 else "844326",root)
		knots.append(p)
	for j in 3:
		var strand=w.tube(Vector3.ZERO,Vector3.UP,.0024,"e0b579",root)
		glow.append(strand)
	# A loose kernel drops as the sugared threads part.
	crumb=w.oval(.0,.0,.0,.031,.024,.039,"e8be78",root)
	for t in [[.62,1.434,-5.238,.189,.393,.119],[2.904,1.013,-5.681,.61,.417,.136],[2.617,.859,1.01,.262,.268,.128]]:
		g.meal.steam(g,t[0],t[1],t[2],t[3],t[4],t[5],root)

func child_picture(w):
	# A child only saw his father's working boots from the factory gate.
	var x=3.238
	w.box(x,2.471,-6.41,.364,.386,.009,"d1b989",root,Vector3(.0,.0,-.078))
	w.box(x,2.644,-6.402,.114,.044,.006,"b29b6a",root,Vector3(.0,.0,.105))
	for i in 23:
		var d=Vector3(sin(i*1.646),cos(i*1.646),.0)
		var v=Vector3(x,2.524,-6.389)+d*(.019+.011*(i%8))
		w.tube(v,v+d*(.031+.009*(i%4)),.0028,["b86837","c18330","853c28"][i%3],root)
	laces=Node3D.new()
	root.add_child(laces)
	for side in [-1.,1.]:
		var base=Vector3(x+.068*side,2.354,-6.39)
		var heel=[[-.032,.003],[-.023,.07],[.031,.072],[.043,.032],[.064,.034],[.088,.017],[.087,.001],[-.03,.006],[-.019,.019],[.076,.008]]
		for i in heel.size()-1:
			var a=heel[i]
			var b=heel[i+1]
			w.tube(base+Vector3(a[0]*side,a[1],.0),base+Vector3(b[0]*side,b[1],.0),.0034,"55412d",root)
		var line=[[.076,.05],[.024,.031],[.045,.053],[.022,.047],[.074,.029],[.046,.043],[.096,.046]]
		for i in line.size()-1:
			var a=line[i]
			var b=line[i+1]
			w.tube(base+Vector3(a[0]*side,a[1],.009),base+Vector3(b[0]*side,b[1],.009),.0023,"294458" if side<.0 else "55412d",laces if side<.0 else root)

func lighting(w):
	for a in [[.194,2.417,-1.637,.613,"ffd298",4.473],[2.786,2.327,-3.593,.877,"ffe1ae",4.58],
			[1.328,1.964,-5.13,.535,"ffca8b",3.958],[-1.282,1.893,-2.735,.627,"ffd297",3.683],
			[-.185,2.98,1.317,.971,"ffca78",6.131],[2.77,1.819,1.377,.736,"ffcc87",3.156],
			[4.13,2.889,4.23,.549,"ffd594",4.43],[-3.273,2.868,1.345,.419,"eb8e57",4.19]]:
		w.lamp(a[0],a[1],a[2],a[3],a[4],a[5],root)
	for y in [1.164,1.572]:
		bulbs.append(w.lamp(-1.244,y,-5.083,.654,"ff983d",1.441,root))
	var sky=DirectionalLight3D.new()
	root.add_child(sky)
	sky.rotation_degrees=Vector3(-17.,-41.,.0)
	sky.shadow_enabled=true
	sky.shadow_bias=.045
	sky.shadow_normal_bias=.332
	sky.directional_shadow_max_distance=27.1
	sky.light_color=Color("9cb2d0")
	sky.light_energy=.361
	lunar=w.oval(-14.56,23.726,-33.158,3.51,3.52,3.512,"f3d798",root)
	var luminous=StandardMaterial3D.new()
	luminous.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	luminous.albedo_color=Color("f1dcab")
	lunar.material_override=luminous

func enter(g):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.mist.hide()
	g.dad.hide()
	g.dad.following=false
	g.girl.show()
	g.girl.stand(true)
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.feeling=.358
	g.girl.following=true
	g.focusing=false
	g.late=true
	root.show()
	running=true
	var e=g.room.env
	keep=[g.eye.far,e.fog_light_energy,e.fog_sun_scatter]
	e.ambient_light_color=Color("bfbdc5")
	e.ambient_light_energy=.377
	e.background_color=Color("2e4164")
	e.fog_light_color=Color("5e6c89")
	e.fog_density=.0172
	e.fog_light_energy=.664
	e.fog_sun_scatter=.019
	g.eye.far=128.
	g.ui.lens.set_shader_parameter("cold",.152)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.date_card="八月十四    ·    镇上    ·    2001 年 9 月 30 日"
	g.ui.date_time=4.269
	g.ui.hint_time=.0
	g.snd.air.volume_db=-28.
	g.snd.hum.volume_db=-42.
	g.room.enamel.set_shader_parameter("breeze",.472)
	var view=START[g.read.get("batch_at",0)]
	g.place(P+view[0],P+view[1])
	friend.start(g,P,view[2])
	seconds=.0
	compress=.0
	nose=.0
	stamp(.0)
	bell=6.972
	sheet.reset(g.read)
	reset_tins(g.read)
	tear(1. if g.read.has("batch_piece") else .0,g.read.get("batch_bias",0)*.01)
	laces.visible=g.read.has("pouch_laces")
	chalk.visible=g.read.has("batch_flour")
	label(g.read)
	tick(g,.0)

func label(r):
	name_tag.text="\n".join(Paper.ADDRESS.get(r.get("batch_for",""),["暂 缺  一 提"]))

func leave(g):
	if not running:return
	running=false
	friend.stop(g)
	root.hide()
	g.girl.hide()
	g.girl.following=false
	g.eye.far=keep[0]
	g.room.env.fog_light_energy=keep[1]
	g.room.env.fog_sun_scatter=keep[2]
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.focusing=false

func approached(p,id):
	if id in ["moonoven","batch_phone","batch_ledger","batch_hook","batch_crumb","batch_two","batch_towel"]:
		return p.z>.051
	if id in ["batch_stamps","batch_dough","batch_turn","batch_seeds","batch_pump","batch_ticket","batch_team","batch_weight","batch_wrapping","batch_flour","batch_tins"]:
		return p.z<-.336
	return true

func route(p,dest):
	var local=dest-P
	if p.z>1.315 and local.z<.0 and absf(p.x)>.81:
		return P+Vector3(.038,1.241,1.372)
	if p.z< -1.268 and local.z>.0 and absf(p.x)>.754:
		return P+Vector3(.0,1.294,-1.675)
	if p.z*local.z<.0 and absf(p.z)>.414:
		return P+Vector3(.0,1.094,.543*signf(local.z))
	return dest

func reset_tins(r):
	var before=r.get("batch_oven",{})
	for i in 12:
		var grade=r.get("batch_gold",before.get("tint",[]))
		if grade.is_empty():heat[i]=Vector2(.131,.174)
		else:heat[i]=Vector2(grade[2*i],grade[2*i+1])*.001
	for i in 2:
		put_tin(i,float(int(before.get("draw",[false,false])[i])),PI*before.get("spin",[0,0])[i],r.has("batch_gold"))

func put_tin(row,pull,turn,cooling=false):
	var rack=parts["Rack"+str(row)]
	if cooling:
		rack.position=Vector3(3.451,.866,-5.44-.576*row)
		rack.basis=Basis.IDENTITY
	else:
		rack.position=Vector3(-1.184,.966+.407*row+.068*pull,-5.231+.873*pull)
		rack.basis=Basis(Vector3.RIGHT,.292*pull)*Basis(Vector3.UP,turn)
	for k in 6:
		var n=k+6*row
		var obj=parts["Baking"+str(n)]
		obj.basis=rack.basis
		obj.position=rack.transform*Vector3(.251*(k%3-1),.012,.111 if k>2 else -.111)
		mats[n].set_shader_parameter("crust",heat[n])
		mats[n].set_shader_parameter("in_oven",.0 if cooling else 1.-pull*.788)

func stamp(t):
	parts.StampHead.position.y=1.225-.291*t
	parts.PumpCake.scale=Vector3(1.-.169*t,1.-.351*t,1.-.169*t)

func tear(t,bias):
	var amount=smoothstep(.121,.88,t)
	for side in [-1.,1.]:
		var part=parts.LeftBite if side<0. else parts.RightBite
		part.position=TEA+Vector3(.111*side*amount+.038*bias*amount,sin(t*PI)*(.063+side*bias*.03)+.032*amount,.044*amount*side*bias)
		part.rotation=Vector3(amount*.171,side*amount*.692,-side*(sin(PI*t)*.383+.055*amount))
	for i in glow.size():
		var line=glow[i]
		line.visible=t>.123 and t<.51+.124*i
		if line.visible:
			var pos=Vector3(.0,.032,-.059+i*.046)
			var a=parts.LeftBite.transform*pos
			var b=parts.RightBite.transform*pos
			line.rotation=Quaternion(Vector3.UP,(b-a).normalized()).get_euler()
			line.scale=Vector3(.0029,(b-a).length(),.0029)
			line.position=a.lerp(b,.5)
	for i in knots.size():
		var f=clampf((t-.01*i-.141)*2.18,.0,1.)
		knots[i].visible=f>.13
		if f>.13:
			knots[i].position=TEA+Vector3((i%3-1)*(.017+i*.002)*f,sin(f*PI)*.079+.006+.112*(1.-f),(.132-.013*i)*f)
	crumb.visible=t>.131
	crumb.position=TEA+Vector3(bias*.173*t,.014+minf(.192,.147*(1.-t)+sin(t*TAU)*.058),.177*t)
	crumb.rotation.y=t*9.7

func tick(g,dt):
	if not running:return
	seconds+=dt
	if nose!=compress:
		nose=move_toward(nose,compress,dt*3.661)
		stamp(smoothstep(.0,1.,nose))
	for j in 2:
		bulbs[j].light_energy=.512+.018*sin(seconds*7.+j)+.039*sin(seconds*3.17-j)
	if g.ui.game or g.focusing:return
	if not g.locked:friend.walk(g,P,dt)
	var here=g.player.position-P
	if g.phase=="moonoven" and not g.locked:
		var stop=(1 if here.x<.74 else 2) if here.z< -1.42 else (3 if here.x>=1.351 else 0)
		# A blank bookmark already means the shop door. Loading it must
		# not count as a walk back from one of the three work tables.
		if stop!=g.read.get("batch_at",0) and (here.z< -1.5 or here.z>.392):
			g.read["batch_at"]=stop
	bell-=dt
	if bell<.0:
		bell=12.935
		g.snd.fx("rack",-31. if here.z>.0 else -24.,.818)
