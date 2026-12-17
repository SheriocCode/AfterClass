extends RefCounted
# Four physical flights. In the well each x,z has two possible heights.
# Choose the one connected to the player's last landing, never the far one.
const P=Vector3(5770.,0.,0.)
const RISE=1.49
const PAN=Vector3(3.986,6.866,-1.451)
const PAPER=Vector3(-.654,5.312,-3.881)
const BIKE=Vector3(2.916,.873,9.448)
const ROOM=Vector3(4.944,5.96,2.737)
const LOOK=Vector3(3.624,7.135,-1.493)
const HIGH=Vector3(-.812,5.96,2.617)
const START=[Vector3(-.164,.0,3.037),Vector3(.848,1.49,-2.971),Vector3(-.919,2.98,3.03),Vector3(.648,4.47,-2.922),HIGH,ROOM,Vector3(-.031,.0,8.734)]
const FACES=[Vector3(.987,.771,1.45),Vector3(1.481,1.67,-3.455),Vector3(-1.414,4.416,4.447),PAPER,Vector3(-.826,5.62,-3.812),LOOK,BIKE]
const GIRL=Vector3(3.186,5.96,.638)
var root
var parts={}
var props=[]
var flakes=[]
var bulbs=[]
var ice=[]
var running=false
var time=.0
var keep=[]
var pulse=.0
var lamp
var tower
var grade=5
var flat_light
var odds=preload("res://scripts/world/landing_motion.gd").new()
var spoon_rest
var ringtime=.0

func shape(w,x,z,width,depth,y=4.,h=10.):
	var item=w.solid(P.x+x,y,z,width,h,depth)
	props.append(item)

func glass(p,w,h):
	var pane=MeshInstance3D.new()
	pane.mesh=QuadMesh.new()
	pane.mesh.size=Vector2(w,h)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pane.position=p
	pane.material_override=ShaderMaterial.new()
	pane.material_override.shader=preload("res://shaders/porter_glass.gdshader")
	root.add_child(pane)

func snow(w,point,area):
	var q=w.flakes.duplicate()
	root.add_child(q)
	q.position=point
	q.emission_box_extents=area
	q.direction=Vector3(-.181,-1.,.129)
	q.gravity=Vector3(.08,-.173,-.042)
	q.amount=918
	q.lifetime=9.94
	q.preprocess=8.248
	q.mesh=q.mesh.duplicate()
	q.mesh.material=q.mesh.material.duplicate()
	q.mesh.material.albedo_color=Color("f4f2ef")
	q.show()
	flakes.append(q)

func label_at(g,words,x,y,z,h,c,ry=.0,rx=.0,hand=false):
	var q=g.room.ink(words,x,y,z,h,c,ry,rx,root)
	if hand:q.font=g.ui.press.hand
	return q

func words_on_doors(g):
	for j in 3:
		for s in [-1,1]:
			if s<0 or j<2:label_at(g,"福",1.961*s,1.564+2.*RISE*j,3.187,.253,"e6bc5e",-s*PI*.5,.0,true)
			label_at(g,str(j+1)+("01" if s<0 else "02"),1.921*s,2.314+2.*RISE*j,3.187,.123,"e1d8ae",-s*PI*.5)
	for i in 6:
		label_at(g,str(i/2+1)+("01" if i%2==0 else "02"),-1.227+(1-i%3)*.418,1.302+(i/3)*.398,4.487,.079,"d9cda9",PI)
	for i in 2:
		var z=4.774
		var y=3.958+2.*RISE*i
		label_at(g,["贰","叁"][i],.736,y+.796,z,.572,"824736",PI)
		label_at(g,"层",.298,y+.66,z,.219,"804637",PI)
		label_at(g,"轻  声  慢  步",.464,y+.293,z,.108,"75473c",PI)
	label_at(g,"小  满",-.656,5.307,-3.896,.046,"f8d187",-.061,-PI*.5,true)
	label_at(g,"二 楼 半",-.981,5.137,-3.606,.064,"412818",.0,.0,true)
	label_at(g,"先   敲   两   下",-.021,2.544,5.795,.123,"a84e39")
	label_at(g,"送    馍", -2.734,.614,9.231,.139,"edc46e",-.154,.0,true)
	label_at(g,"一 车 间",5.522,13.795,-21.924,.501,"e1caa9")
	for p in [[-1.938,5.677,-3.129,PI*.5,"小满   七岁"],[-1.936,5.819,-3.125,PI*.5,"八岁"],[-1.936,5.961,-3.129,PI*.5,"快九岁"]]:
		label_at(g,p[4],p[0],p[1],p[2],.054,"363728",p[3],.0,true)

func obstacles(w):
	for a in [[-2.067,.191,.212,9.612],[2.062,-.9,.213,7.201],[2.062,4.361,.212,1.314],
			[.0,-4.394,4.198,.203],[.0,.0,.374,3.074],
			[-1.398,4.762,1.292,.405],[1.433,4.838,1.349,.213],
			[1.317,4.421,.691,.943],[-1.33,4.393,.72,.962]]:
		shape(w,a[0],a[1],a[2],a[3])
	shape(w,2.055,3.153,.209,1.294,2.16,6.1)
	for i in 2:shape(w,1.028 if i else -1.028,1.349,2.006,.121,6.841 if i else .882,1.81)
	for a in [[.0,4.872,4.161,.198,3.164,1.921],[.0,4.872,4.161,.198,6.612,1.921],
			[-.652,-3.9,1.552,.577,4.856,.832],[1.444,-3.559,.658,.892,4.807,.731],
			[-1.432,-3.871,.956,.776,1.847,.869],[1.457,-3.77,.887,.835,1.714,.496],
			[1.535,4.242,.852,.814,3.467,1.046],[-1.481,4.142,.881,.791,6.471,.934],
			[-1.757,2.128,.407,.841,3.156,.474]]:
		shape(w,a[0],a[1],a[2],a[3],a[4],a[5])
	for a in [[5.184,4.887,6.433,.198],[5.205,-1.913,6.416,.217],[8.32,1.509,.201,6.798],
			[4.088,-1.447,2.155,.777],[5.441,-1.217,.227,1.61],[5.441,1.386,.216,.578],[7.782,1.549,.907,.226],
			[2.81,.241,.72,.911],[2.833,-1.232,.707,.891],[7.168,-.492,.761,1.389],
			[7.918,2.917,.701,2.338],[3.399,4.238,1.966,.991],[5.269,4.209,1.776,.932]]:
		shape(w,a[0],a[1],a[2],a[3],6.823,1.809)
	for a in [[-4.527,6.322,6.117,3.474],[4.54,6.342,6.189,3.471],[-1.164,5.002,.713,1.348],
			[1.171,5.002,.718,1.348],[.0,12.983,15.985,.387],[-6.731,10.483,.251,6.493],[6.615,10.471,.293,6.46],
			[2.88,9.411,1.896,.699],[3.862,8.627,.936,1.082],[-2.837,8.873,1.567,.887],[-4.838,9.047,1.56,2.137],[5.443,11.704,.425,.422]]:
		shape(w,a[0],a[1],a[2],a[3],.886,1.886)
	# Direct surface sampling. Godot slide queries only see the walls.

func lit(w,p,power,radius,tint):
	var o=w.lamp(p.x,p.y,p.z,power,tint,radius,root)
	o.light_specular=.0
	o.omni_attenuation=.804
	return o

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("HalfStorey08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	obstacles(w)
	words_on_doors(g)
	odds.settle(g,self)
	for y in [1.49,4.47]:
		glass(Vector3(.0,y+1.787,-4.389),2.938,1.832)
		lit(w,Vector3(.16,y+1.524,-3.628),1.12,5.047,"c3dff6")
	glass(Vector3(4.112,7.713,-1.911),2.132,1.637)
	glass(Vector3(6.764,7.713,-1.911),1.617,1.633)
	for i in 5:
		var h=RISE*i+2.278
		var z=3.139 if i%2==0 else -2.561
		var b=lit(w,Vector3(.0,h,z),.816,4.76,"ffc67d")
		bulbs.append(b)
	lamp=lit(w,Vector3(-.568,5.604,-3.821),.205,1.573,"ffd486")
	flat_light=lit(w,Vector3(3.878,7.913,-.783),.831,4.64,"fce8cc")
	lit(w,Vector3(6.34,8.146,3.278),.903,4.501,"ffd896")
	lit(w,Vector3(6.915,7.56,-1.358),.789,3.62,"a6c2d4")
	lit(w,Vector3(.0,1.881,5.162),.738,4.01,"adbcc7")
	lit(w,Vector3(.73,3.047,9.156),1.076,4.538,"e4edfb")
	lit(w,Vector3(-2.716,2.62,8.326),1.279,5.402,"f3ae65")
	tower=DirectionalLight3D.new()
	tower.rotation_degrees=Vector3(-28.3,151.277,.0)
	tower.shadow_enabled=true
	tower.shadow_normal_bias=.228
	tower.shadow_bias=.029
	tower.directional_shadow_max_distance=37.
	tower.light_energy=.85
	tower.light_color=Color("ffe5bd")
	root.add_child(tower)
	snow(w,Vector3(.0,10.394,-8.018),Vector3(10.,1.,3.114))
	snow(w,Vector3(1.5,7.521,10.95),Vector3(9.,2.22,2.033))
	parts.MendedRight.hide()
	parts.PearWater.material_override=clear_coat(Color("5382929b"))
	for j in 8:
		var shard=parts["IcePetal"+str(j)]
		shard.material_override=clear_coat(Color("cbe2db93"))
		shard.hide()
		ice.append(shard)
	spoon_rest=parts.LittleSpoon.transform
	reset_pears()
	root.hide()

func clear_coat(tint):
	var mat=StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=tint
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=1.
	return mat

func reset_pears(skip=-1):
	for j in 3:
		var fruit=parts["Pear"+str(j)]
		fruit.position=PAN+Vector3((j-1)*.109,.107,.048 if j==1 else -.044)
		fruit.rotation=Vector3(.116+sin(j*1.27)*.211,.462+j*.614,.611-j*.597)
		fruit.visible=j!=skip
	for shard in ice:shard.hide()

const Companion=preload("res://scripts/world/footpath.gd")
const Tune=preload("res://scripts/audio/banister.gd")
const MARKS=[
	[-.076,0,8.929],[-.091,0,5.917],[.0,0,3.262],[1.103,0,2.07],
	[1.103,0,1.349],[1.103,1.49,-1.35],[1.116,1.49,-2.39],[-1.017,1.49,-2.356],
	[-1.107,1.49,-1.349],[-1.107,2.98,1.349],[-1.113,2.98,2.382],[1.099,2.98,2.383],
	[1.103,2.98,1.349],[1.103,4.47,-1.35],[1.117,4.47,-2.413],[-1.015,4.47,-2.364],
	[-1.067,4.47,-1.349],[-1.067,5.96,1.349],[-1.041,5.96,2.321],[.223,5.96,3.163],
	[2.071,5.96,3.174],[3.941,5.96,3.069],[4.017,5.96,.248],[3.186,5.96,.638],
	[5.756,5.96,2.611],[6.388,5.96,.87],[6.351,5.96,-.463],
	[1.654,.0,9.247],[-2.318,.0,10.118],[-.622,4.47,-3.061],[.201,2.98,3.45]]
const LINKS=[[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23],[21,24,25,26],[22,25],[27,0,28],[15,29],[10,30,11]]
var friend=Companion.new(MARKS,LINKS)
var earlier=Vector3.ZERO
var pings=[]
var spoke=false

func enter(g):
	build(g)
	running=true
	time=.0
	spoke=false
	pings.clear()
	ringtime=.0
	pulse=.0
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.mist.hide()
	g.dad.hide()
	g.dad.following=false
	g.girl.show()
	g.girl.stand(true)
	g.girl.hold_item=""
	g.girl.feeling=.338
	g.girl.following=true
	g.focusing=false
	g.late=true
	root.show()
	for b in props:b.set_deferred("disabled",false)
	for flake in flakes:flake.emitting=true
	var e=g.room.env
	keep=[g.eye.far,e.fog_light_energy,e.fog_sun_scatter]
	e.ambient_light_color=Color("bcc9d9")
	e.ambient_light_energy=.431
	e.background_color=Color("95aabf")
	e.fog_light_color=Color("aec0bf")
	e.fog_density=.0146
	e.fog_light_energy=.864
	e.fog_sun_scatter=.031
	g.eye.far=127.
	g.ui.lens.set_shader_parameter("cold",.233)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.date_card="二楼半     ·     2002 年元旦"
	g.ui.date_time=4.268
	g.ui.hint_time=.0
	g.snd.air.volume_db=-28.
	g.snd.hum.volume_db=-41.
	Tune.bank(g.snd)
	grade=g.read.get("loft_at",5)
	g.place(P+START[grade],P+FACES[grade])
	earlier=g.player.position-P
	var where=[3,7,11,15,19,22,28][grade]
	friend.start(g,P,GIRL if grade==5 else friend.graph.get_point_position(where))
	parts.LittleSpoon.transform=spoon_rest
	parts.LittleSpoon.visible=not g.read.get("loft_carry",false)
	odds.reset(g)
	cuffs(g.loft.Reply.pending(g.read,"cuff"))
	reset_pears(g.read.get("loft_ate",-1))
	hints(g)

func leave(g):
	if not running:return
	g.ui.margin_note=""
	running=false
	end_wave(g)
	for b in props:b.set_deferred("disabled",true)
	for flake in flakes:flake.emitting=false
	root.hide()
	g.girl.hide()
	g.girl.following=false
	friend.stop(g)
	g.room.show()
	g.eye.far=keep[0]
	g.room.env.fog_light_energy=keep[1]
	g.room.env.fog_sun_scatter=keep[2]
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.focusing=false

static func level(p):
	if p.z>4.982:return 6
	if p.x>2.23 and p.y>4.92:return 5
	return clampi(roundi(p.y/RISE),0,4)

static func surface(p):
	if p.z>=1.35:
		if p.z>4.99:return .0
		return clampi(roundi(p.y/(2.*RISE)),0,2)*2.*RISE
	if p.x>2.031:return 4.*RISE
	if p.z<=-1.35:return RISE if p.y<2.*RISE else RISE*3.
	var along=(1.35-p.z)/2.7 if p.x>.0 else 1.+(p.z+1.35)/2.7
	var turn=clampi(roundi((p.y/RISE-along)*.5),0,1)
	return (2.*turn+along)*RISE

func approached(p,key):
	# Disallow actions through a floor, around the well or past a wall.
	if key=="halfstorey" or key.begins_with("loft_yard"):return p.z>7.667
	if key in ["loft_pear","loft_fan","loft_bed","loft_two","loft_tower","loft_case"]:
		return p.y>5.83 and p.x>2.107
	if key=="loft_spoon":return p.y>5.67 and p.z>1.216
	if key=="loft_meter":return p.y>5.8 and p.x<2.044
	if key in ["loft_strip","loft_book","loft_sill"]:return p.y>4.11 and p.y<4.864 and p.z< -1.153
	if key in ["loft_bun","loft_roof"]:return p.y>1.217 and p.y<1.86 and p.z< -1.185
	if key in ["loft_hook","loft_sign"]:return p.y>2.614 and p.y<3.319 and p.z>1.215
	return p.y<.32 and p.z<5.09

func route(p,end):
	var intended=end-P
	var goal=level(intended-Vector3.UP*.911)
	if intended.z>7.:goal=6
	if intended.x>2.106 and intended.z<4.82:goal=5
	if intended.y>6.278 and intended.z>=1.35 and intended.x<2.:goal=4
	var now=level(p)
	if now==goal and absf(p.x-intended.x)+absf(p.z-intended.z)<2.861:return end
	var n=friend.graph.get_closest_point(p)
	var m=friend.graph.get_closest_point(intended-Vector3.UP*.984)
	var nodes=friend.graph.get_id_path(n,m)
	for id in nodes:
		var q=friend.graph.get_point_position(id)
		if p.distance_to(q)>.936:return P+q+Vector3.UP*.72
	return end

func hint(g):
	var p=g.player.position-P
	if p.z>7.5:return "门口往左，靠近绿车把。想回楼里，再穿一次门洞。"
	if p.z>4.696:return "出门洞找绿色自行车。身后还能上楼。"
	if p.x>2.:return "窗边盆里有冻梨。床尾门出去往楼下走。"
	if p.y<.23:return "推门出去。小满把车停在车库门前。"
	if p.z< -1.35 and p.y>4.1:return "窗台下压着小人书。看完，从盆栽这头下楼。"
	return "顺楼梯往下走。铝勺能敲响栏杆，往窗口那边还有半层。"

func hints(g):
	if grade==5 and not g.read.has("loft_ate"):g.ui.tip("陈小满    窗台上给你留了个黑的。",4.3)
	elif grade==4 and not g.read.get("loft_carry",false):g.ui.tip("楼梯扶手上夹着一把小勺。",3.71)
	elif grade==3 and not g.read.has("loft_page"):g.ui.tip("窗底下有一张小课桌。",3.471)
	elif grade==0:g.ui.tip("陈小满    你先出去，我把灯关了。",3.312)

# Hangers pivot about a fixed bamboo pole. The pocket is on the left
# of the wearer, the right of the jacket as the player sees it.
var waving=[]
var wearing=0
var pulling=false
var pull=.0
var lift=[0.,0.]

func yard_view(g):
	if not waving.is_empty():return
	var girl=g.girl
	waving=[girl.transform,girl.stride,girl.hold_item]
	girl.global_position=P+Vector3(1.666,.0,10.461)
	girl.rotation.y=-2.883
	girl.stride=.0
	girl.show()
	girl.update_contact()

func answer(g):
	if g.girl.rig:
		g.girl.rig.waving_for=.0
		g.girl.rig.mitten=parts.MendedRight

func end_wave(g):
	if waving.is_empty():return
	var girl=g.girl
	if girl.rig:girl.rig.mitten=null
	parts.MendedRight.hide()
	girl.transform=waving[0]
	girl.stride=waving[1]
	girl.hold_item=waving[2]
	girl.update_contact()
	waving.clear()

func cuffs(show_pocket=false):
	wearing=0
	pulling=false
	pull=.0
	lift=[.0,.0]
	parts.PocketGlove.visible=show_pocket
	parts.PocketLining.visible=show_pocket
	pocket_glove()
	parts.PatchLeft.hide()
	parts.PatchRight.hide()

func lift_hand(g,count):
	wearing=count
	parts.PocketGlove.hide()
	parts.PocketLining.hide()
	step_coats(g,.0)

func pocket_glove():
	var jacket=parts.GreenJacket.transform
	parts.PocketLining.transform=jacket
	var turned=jacket*Transform3D(Basis(Vector3.UP,-1.115),Vector3.ZERO)
	# The fingertips slide out of the pocket before the wrist turns.
	var f=smoothstep(.0,1.,pull)
	var a=smoothstep(.0,.41,pull)
	var move=Vector3(.157-.027*f,-.481+.185*f,.115+.092*a+.041*f)
	var turn=Vector3(lerpf(-.674,.138,a),-.31*f,lerpf(2.368,2.78,f))
	var tilt=Basis(Vector3.BACK,turn.z)*Basis(Vector3.UP,turn.y)*Basis(Vector3.RIGHT,turn.x)
	parts.PocketGlove.transform=turned*Transform3D(tilt,move)

func step_coats(g,dt):
	var lean=.014*sin(1.57*time)+.008*sin(2.64*time)
	parts.GreenJacket.rotation=Vector3(lean,.027*sin(1.16*time),lean*.48)
	if parts.PocketGlove.visible:
		if pulling:pull=minf(1.,pull+dt*1.34)
		pocket_glove()
	parts.BlueJacket.rotation=Vector3(-.011*sin(1.924*time),.032*sin(1.22*time+1.6),.008*cos(1.734*time))
	for i in wearing:
		lift[i]=minf(lift[i]+dt*1.62,1.)
		var t=smoothstep(.0,1.,lift[i])
		var s=1. if i else -1.
		var mesh=parts.PatchRight if i else parts.PatchLeft
		var sway=sin(time*2.34+i*1.84)
		var where=Vector3(s*lerpf(.218,.088,t),lerpf(-.413,-.102,t)+.004*sway+.008*i,-.465-.092*i-.011*sway)
		var turn=Vector3(.119+.147*i+.033*sway,s*(.17+.33*(1.-t)),-s*(.167+.258*(1.-t))+.023*sway)
		if not waving.is_empty():
			where.x-=.11+.022*sin(time*5.21)
			where.z-=.374
			turn.z+=.208*sin(time*5.21)
		mesh.global_transform=g.eye.global_transform*Transform3D(Basis.from_euler(turn),where)
		mesh.show()

func step_light(g,dt):
	time+=dt
	step_coats(g,dt)
	odds.step(g,dt)
	for i in bulbs.size():
		var rel=g.player.position.y-(P.y+RISE*i)
		var amount=1.-smoothstep(.416,2.876,absf(rel))
		var aim=(.328+amount*.667)*(.981+.018*sin(5.261*time+i))
		bulbs[i].light_energy=lerpf(bulbs[i].light_energy,aim,1.-exp(-5.*dt))
	if g.ui.game:
		friend.stop(g)
		return
	if not g.focusing:
		for j in 3:
			parts["Pear"+str(j)].position.y=PAN.y+.107+.001*sin(time*1.27+3.178*j)
	for ping in pings.duplicate():
		ping.age+=dt
		ping.bar.rotation.z=sin(47.*ping.age)*.012*exp(-ping.age*11.7)
		if ping.age>.5:
			ping.bar.rotation.z=.0
			pings.erase(ping)
	pulse=maxf(.0,pulse-dt)
	parts.LittleSpoon.visible=not g.read.get("loft_carry",false) or pulse>.0
	if g.ui.caption!="" or g.focusing:return
	friend.walk(g,P,dt)

func walk(g):
	if g.focusing:return
	var p=g.player.position-P
	p.y=surface(p)
	g.player.position=P+p
	var next=level(p)
	if grade!=next and (p.z< -1.547 or p.z>1.547 or next==5):
		grade=next
		hints(g)
	if next!=g.read.get("loft_at",5) and (p.z>1.622 or p.z< -1.608 or next==5):
		g.read["loft_at"]=next
		g.saves.remember_walk(g)
	if g.read.get("loft_carry",false) and g.ui.caption=="":
		strike(g,p,earlier)
	earlier=p

func strike(g,p,before):
	if absf(p.z)>1.485 or absf(p.x)>1.45 or p.distance_to(before)>.788:return
	var flight=clampi(floori(p.y/RISE),0,3)
	var s=1 if flight%2==0 else -1
	if p.x*s<.0:return
	for j in 9:
		var z=s*(1.2-.3*j)
		if not ((p.z<z and before.z>=z) or (p.z>=z and before.z<z)):continue
		var id=flight*9+j
		var bar=parts["Bar%02d"%id]
		Tune.play(g.snd,id,bar.global_position)
		pings.append({"bar":bar,"age":.0})
		var distance=clampi(roundi((time-ringtime)*1000.),66,1183)
		if not g.read.has("loft_rhythm"):g.read["loft_rhythm"]=[]
		var score=g.read.loft_rhythm
		score.append([id,0 if score.is_empty() else distance])
		if score.size()>72:
			score.pop_front()
			score[0][1]=0
		ringtime=time
		parts.LittleSpoon.position=bar.position+Vector3(s*.197,.131,.0)
		parts.LittleSpoon.rotation=Vector3(.59,s*1.574,-s*.219)
		pulse=.142
		if not spoke and score.size()>=4:
			g.ui.tip("陈小满    哎。你再走慢点儿。",3.217)
			spoke=true
