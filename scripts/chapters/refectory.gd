extends RefCounted
# Breakfast is on the way to class, with three visible queues and no mandatory stop.
# The plate, bowl and tipped broth are real objects. Turning and stopping produce
# an impulse and the soup settles. Only the conversation changes if some spills.
const CENTER=Vector3(680.,0.,0.)
const EXIT=Vector3(9.421,1.412,-.836)
const COUNTER=["griddle","tofu","millet"]
const FOODS=["烙饼拌汤","豆腐脑","小米粥"]
const PLACES=["hairpin","abacus","inkpen"]
const SEATS=[Vector3(-6.039,.796,.394),Vector3(2.42,.796,3.436),Vector3(-1.624,.796,6.442)]
const CARD=Vector3(8.895,.989,5.531)
const TARGETS={
	"breakfast":[CENTER+EXIT,"回教室看成绩","从东门回班，也可以先去窗口买份早饭",2.62],
	"griddle":[CENTER+Vector3(-5.548,1.16,-5.29),"要份烙饼拌汤","",2.43],
	"tofu":[CENTER+Vector3(.148,1.16,-5.29),"要碗豆腐脑","",2.43],
	"millet":[CENTER+Vector3(5.818,1.16,-5.29),"打碗小米粥","",2.43],
	"hairpin":[CENTER+SEATS[0],"谁把发卡搁这儿了","",2.13],
	"abacus":[CENTER+SEATS[1],"看看算了一半的账","",2.17],
	"inkpen":[CENTER+SEATS[2],"看红笔圈起来的题","",2.17],
	"washup":[CENTER+CARD,"托盘底下有张饭卡","",2.18],
	"lostlist":[CENTER+Vector3(7.611,2.141,9.219),"读窗口调价单","",2.36],
	"twocents":[CENTER+Vector3(-9.13,1.884,-5.541),"看小黑板","",2.282]}
const LESS=Vector3(-.098,.126,-.023)
const COST=["0.60","1.00","0.50"]
const LINE_VARIANTS={"price":["刷卡机|本次消费，%s 元。",COST]}
var root
var nodes={}
var board=[]
var glow=[]
var tray
var ticket
var queue_card
var clock
var clock_needle
var soup_vapor
var water
var sun
var running=false
var carrying=false
var sitting=false
var chosen=-1
var place=-1
var age=0.
var delta=Vector2.ZERO
var force=Vector2.ZERO
var last_move=Vector3.ZERO
var last_yaw=0.
var shake=0.
var spill=0.
var sounded=false
var remember_pose=[]
var has_been={}
var streams=[]

func add_text(g,title,x,y,z,height,color,angle=.0,rot=.0,host=null,face=null,flat=true):
	var node=g.room.ink(title,x,y,z,height,color,angle,rot,root if host==null else host)
	node.shaded=not flat
	node.font=face if face else g.ui.press.sign
	node.outline_size=0
	return node

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Breakfast06")
	g.add_child(root)
	root.position=CENTER
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for item in root.find_children("*","MeshInstance3D",true,false):
		nodes[item.name]=item
	for id in ["BlueWall","SchoolDining","DoorFrame","LongBottle","WaitingBreakfast"]:
		nodes[id].hide()
	tray=w.pivot(Vector3.ZERO,root)
	var dishes=[]
	for i in range(3):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/trayware.gdshader")
		mat.set_shader_parameter("region",i)
		mat.set_shader_parameter("grain",w.grain_map)
		dishes.append(mat)
	for id in ["ServingDish","Share0","Share1","Share2","Porridge0","Porridge1","Porridge2","Spilled","GreenCard"]:
		nodes[id].reparent(tray,false)
		nodes[id].material_override=dishes[0 if id.begins_with("Share") else (1 if id.begins_with("Porridge") else 2)]
	tray.hide()
	ticket=nodes.GreenCard
	add_text(g,"餐    卡",.17,.051,.047,.009,"253674",.174,-PI*.5,ticket,g.ui.press.hand)
	add_text(g,"县第一中学",.177,.051,.022,.0076,"ffedaf",.174,-PI*.5,ticket)
	soup_vapor=steam(g,-.098,.284,-.023,.117,.332,.298,tray)
	water=w.lamp(.154,.396,.371,.144,"ffe9bb",.7,tray)
	water.shadow_enabled=false
	queue_card=nodes.OtherCard
	queue_card.material_override=dishes[2].duplicate()
	queue_card.material_override.set_shader_parameter("region",3)
	queue_card.position=CARD
	queue_card.rotation.y=-1.373
	add_text(g,"县第一中学    餐卡",0.,.00193,-.012,.0092,"fef6d1",0.,-PI*.5,queue_card)
	add_text(g,"BC    190245",.009,.00195,.011,.0063,"103941",0.,-PI*.5,queue_card,g.ui.press.mono)
	var sticker=w.pivot(Vector3.ZERO,queue_card)
	sticker.rotation.x=PI
	for i in 3:
		add_text(g,["周一     2.00","周二     2.00","周三     3.50"][i],-.006,.00217,.0142*(i-1),.0077,"2d4055",[-.026,.032,-.042][i],-PI*.5,sticker,g.ui.press.hand)
	# The glass panels cast no false shadows. They aren't scored or collectible.
	tables(g)
	write_walls(g)
	light(g)
	sound(g)
	for b in [[0.,-5.449,21.,.734],[0.,9.493,21.,.458],[9.718,1.,.632,18.6],[-9.813,1.,.414,18.6],[9.182,5.036,.995,4.921],[-7.226,9.097,3.178,1.039]]:
		w.solid(680.+b[0],1.,b[1],b[2],2.12,b[3])
	for x in [-8.349,-2.834,2.834,8.319]:
		w.solid(680.+x,.499,-3.542,.185,1.14,3.092)
	for x in [-4.115,4.115]:
		for z in [.74,5.813]:w.solid(680.+x,1.371,z,.571,3.,.563)
	print("BREAKFAST_READY ",nodes.size())

func copied(g,name,at,angle=.0,mat=null):
	var node=MeshInstance3D.new()
	node.mesh=nodes[name].mesh
	node.material_override=g.room.enamel if mat==null else mat
	root.add_child(node)
	node.position=at
	node.rotation.y=angle
	return node

func tables(g):
	var pp=StandardMaterial3D.new()
	pp.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	pp.albedo_color=Color(.71,.853,.767,.131)
	pp.roughness=.344
	var key=0
	var rng=RandomNumberGenerator.new()
	rng.seed=1113
	for z in [.602,3.608,6.614]:
		for x in [-8.355,-6.397,-1.974,1.986,6.397,8.357]:
			var at=Vector3(x,0,z)
			copied(g,"SchoolDining",at)
			copied(g,"DoorFrame",at)
			copied(g,"BlueWall",at,0.,pp).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var key_table=key in [1,9,14]
			if not key_table:
				if key%3!=1:copied(g,"WaitingBreakfast",at+Vector3(.36 if key%2 else -.367,.795,.194),rng.randf_range(-.159,.217))
				if key%4!=2:copied(g,"LongBottle",at+Vector3(.542 if key%2 else -.51,.795,-.2),.517)
			g.room.solid(x+CENTER.x,.462,z,1.76,.912,.887)
			for s in [-1.,1.]:
				for k in [-1.,1.]:
					g.room.solid(x+CENTER.x+.481*s,.25,z+.75*k,.353,.542,.436)
			key+=1

func steam(g,x,y,z,width,height,alpha,host):
	var steam_node=MeshInstance3D.new()
	var screen=QuadMesh.new()
	screen.size=Vector2(width,height)
	steam_node.mesh=screen
	steam_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var plume=ShaderMaterial.new()
	plume.shader=preload("res://shaders/steam.gdshader")
	plume.set_shader_parameter("grain",g.room.grain_map)
	plume.set_shader_parameter("soot",Color(.994,.925,.788,alpha))
	steam_node.material_override=plume
	host.add_child(steam_node)
	steam_node.position=Vector3(x,y,z)
	return steam_node

func write_walls(g):
	var w=g.room
	var h=g.ui.press.hand
	var digi=g.ui.press.mono
	for k in range(3):
		var x=5.68*(k-1)
		add_text(g,["01","02","03"][k],x-1.943,2.736,-5.354,.46,"913a2a")
		add_text(g,["烙 饼     拌 汤","豆  腐  脑","小 米 粥     馒 头"][k],x+.406,2.757,-5.392,.456,"ffe8ac")
		board.append(add_text(g,COST[k],x+.559,1.354,-5.221,.09,"ff8242",.0,.0,root,digi))
		add_text(g,"刷 卡",x+.559,1.223,-5.186,.035,"fff1c1")
		add_text(g,["吃多少，买多少","请自备餐具","一人一卡"][k],x+1.725,.648,-5.217,.117,"e5e3bb")
		add_text(g,"排 队 提 醒",x-1.763,.653,-5.17,.072,"ffeac1")
		add_text(g,"买饭请排队\n\n自带搪瓷缸",x-1.765,.432,-5.194,.06,"613521",.0,.0,root,h)
		for j in range(4):
			var stock=[["拌汤","烙饼","加鸡蛋","小菜"],["豆腐脑","油条","茶叶蛋","丸子"],["小米粥","馒头","花卷","咸菜"]][k][j]
			var cost=[["1.0","1.0","1.0","0.5"],["1.5","1.0","1.5","0.5"],["0.5","1.0","1.0","0.5"]][k][j]
			var xc=x-1.89+j*1.257
			add_text(g,stock,xc-.132,1.864,-5.767,.157,"422d22")
			add_text(g,cost,xc+.404,1.864,-5.767,.094,"932d22",0.,0.,root,digi)
		for j in range(3):
			steam(g,x+(j-1)*.33,1.935+j*.04,-5.875+j*.221,.764,1.425,.39,root)
		steam(g,x-2.224,1.66,-5.865,1.12,1.064,.319,root)
	for s in [-1,1]:
		add_text(g,"本 周 供 应" if s<0 else "温 馨 提 示",9.244*s,2.534,-5.457,.148,"fdde96",.0,.0,root,h)
		for j in range(5):
			var line=["早上七点开","烙饼拌汤","黄米面油糕","豆面抿须儿","周六也开"] if s<0 else ["饭卡挂失","捡到饭卡","请交给左侧","一号窗口","报上学号"]
			add_text(g,line[j],9.244*s,2.381-j*.241,-5.452,.121,"ebebb9",.0,.0,root,h)
	for x in [-4.115,4.115]:
		for z in [.74,5.813]:
			for side in [-1,1]:add_text(g,"单\n向\n就\n座" if side<0 else "节\n约\n粮\n食",x,2.548,z+.273*side,.111,"ece6c6",PI if side<0 else 0.)
	add_text(g,"东    门        教  学  楼   →",9.366,2.686,-.828,.308,"f7f0cd",-PI*.5)
	add_text(g,"安 全 出 口   ↑",9.268,3.231,-.806,.151,"91fec1",-PI*.5)
	add_text(g,"县第一中学     一 食 堂     失 物 招 领",0,3.087,9.264,.432,"ffe1a6",PI)
	add_text(g,"餐    具    回    收",9.441,2.401,5.066,.338,"fae9bb",-PI*.5)
	add_text(g,"餐 费 调 整 告 知 书",7.578,2.552,9.18,.118,"f6d594",PI)
	for i in 5:
		add_text(g,["汤\n免\n费","饼\n一\n元","饭\n卡","找\n一\n窗","退\n差\n额"][i],8.419-i*.418,2.137,9.198,.099,"683f2e",PI,0.,root,h)
	for z in [-3.53,1.947]:
		add_text(g,"请 留 意",9.508,2.571,z,.084,"ffe2b1",-PI*.5)
		add_text(g,"一人一卡\n\n离席带走\n随身物品",9.511,2.144,z,.081,"60452d",-PI*.5,.0,root,h)
	add_text(g,"周远   早",1.283,.848,3.539,.035,"5c4738",.214,-PI*.5,root,h)
	add_text(g,"早读   测验",-2.309,.868,6.449,.031,"faf0c7",-.092,-PI*.5,root,h)
	add_text(g,"留个座",-7.056,.884,.53,.033,"954633",-.237,-PI*.5,root,h)
	add_text(g,"借一下",1.265,.87,3.6,.024,"536987",.155,-PI*.5,root,h)
	clock=w.pivot(Vector3(0,3.779,-5.292),root)
	w.tube(Vector3(0,0,-.116),Vector3(0,0,0),.989,"442a1e",clock)
	w.tube(Vector3(0,0,0),Vector3(0,0,.021),.917,"eee1bd",clock)
	for i in 12:
		var a=i*PI/6.
		w.box(.39*sin(a),.39*cos(a),.031,.022,.072,.018,"3b3326",clock,Vector3(0,0,-a))
	var a=7.61*PI/6.
	w.box(.119*sin(a),.119*cos(a),.045,.044,.264,.019,"3b3326",clock,Vector3(0,0,-a))
	a=37.*PI/30.
	w.box(.172*sin(a),.172*cos(a),.067,.023,.411,.02,"4c4735",clock,Vector3(0,0,-a))
	clock_needle=w.pivot(Vector3(0,0,.088),clock)
	w.box(0,.13,0,.012,.527,.01,"a12a1b",clock_needle)
	w.tube(Vector3(0,0,.08),Vector3(0,0,.104),.074,"be4423",clock)

func light(g):
	var w=g.room
	sun=w.sun.duplicate()
	root.add_child(sun)
	sun.light_color=Color("ffd59b")
	sun.light_energy=.998
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=36.
	sun.look_at(sun.global_position+Vector3(1.,-.237,.34),Vector3.UP)
	for x in [-7.57,-2.54,2.54,7.579]:
		for z in [-2.051,2.672,6.713]:
			var l=w.lamp(x,3.063,z,.768 if z<0 else .558,"e1efd0" if z<2.7 else "d1edd7",5.677,root)
			l.shadow_enabled=false
			glow.append(l)
	for i in range(3):
		w.lamp(-5.68+i*5.68,2.21,-4.753,.689+(.173 if i==1 else 0.),"ffe4af",3.471,root).shadow_enabled=false
		w.lamp(-9.06,2.11,-3.176+i*4.113,.621,"ffd8a8",5.984,root).shadow_enabled=false
	var shafts=ShaderMaterial.new()
	shafts.shader=preload("res://shaders/rays.gdshader")
	shafts.set_shader_parameter("grain",w.grain_map)
	for i in 7:
		var v=MeshInstance3D.new()
		var m=QuadMesh.new()
		m.size=Vector2(5.44,13.017)
		v.mesh=m
		root.add_child(v)
		v.position=Vector3(-3.47,1.967,-4.023+2.21*i)
		var down=Vector3(1.,-.237,.34).normalized()
		var side=down.cross(Vector3.UP).normalized()
		v.basis=Basis(side,-down,side.cross(-down))
		v.material_override=shafts
		v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func sound(g):
	if not g.snd.bank.has("hiss"):g.snd.bank.hiss=g.snd.synth("hiss")
	var hiss=g.snd.loop("hiss",-45.)
	hiss.pitch_scale=.757
	hiss.stop()
	streams.append(hiss)
	for k in ["clatter","charge","spill"]:
		if not g.snd.bank.has(k):g.snd.bank[k]=g.snd.synth(k)

func enter(g):
	build(g)
	var w=g.room
	g.last_bus.off()
	g.morning.dispose(g)
	g.term.street.hide()
	w.hide()
	g.dad.hide()
	g.girl.hide()
	g.mist.hide()
	root.show()
	running=true
	age=0.
	g.late=true
	g.focusing=false
	g.ui.date_card="三    早读以后   ·   一食堂     07:37"
	g.ui.date_time=4.2
	g.ui.journal_tip=0.
	g.ui.lens.set_shader_parameter("cold",.031)
	g.ui.lens.set_shader_parameter("fright",0.)
	w.env.ambient_light_energy=.391
	w.env.ambient_light_color=Color("cee3da")
	w.env.fog_density=.0064
	w.env.fog_light_color=Color("ddd3b8")
	w.env.background_color=Color("ffdfa0")
	g.snd.air.volume_db=-33.
	g.snd.hum.volume_db=-32.
	if AudioServer.get_driver_name()!="Dummy":
		for s in streams:s.play()
	g.place(CENTER+Vector3(.043,0.,6.282),CENTER+Vector3(-1.586,1.558,-5.55))
	g.eye.fov=66.
	sounded=false
	tray.hide()
	queue_card.visible=not g.read.has("meal_pick")
	chosen=clampi(int(g.read.get("dish",-1)),-1,2)
	place=clampi(int(g.read.get("meal_place",-1)),-1,3)
	carrying=chosen>=0 and place<0
	sitting=false
	shake=0.
	force=Vector2.ZERO
	delta=Vector2.ZERO
	last_yaw=g.player.rotation.y
	last_move=Vector3.ZERO
	spill=clampf(float(g.read.get("meal_spill",0.)),0.,1.)
	nodes.Spilled.visible=spill>.05
	has_been.clear()
	if chosen>=0 and chosen<3:
		serve(chosen)
		if carrying:g.place(CENTER+Vector3((chosen-1)*5.68,0.,-4.),CENTER+Vector3(0,1.,3.614))
		elif place>=0 and place<3:set_seat(place)

func leave(g):
	if not running:return
	running=false
	root.hide()
	g.ui.bike_talk=0.
	g.ui.bike_tip=""
	g.ui.hint_time=0.
	for s in streams:s.stop()

func serve(key):
	chosen=key
	tray.show()
	for j in 3:
		nodes["Porridge"+str(j)].visible=j==key
		nodes["Share"+str(j)].visible=j==key
	soup_vapor.show()
func set_seat(id):
	tray.position=SEATS[id]
	tray.rotation=Vector3(0.,PI-.033,.0)
	tray.scale=Vector3.ONE
	nodes["Porridge"+str(chosen)].rotation=Vector3.ZERO
	nodes["Porridge"+str(chosen)].position=LESS

func offer(g,all):
	if not running or g.phase!="breakfast":return
	if chosen<0:
		for k in COUNTER:all.append(k)
	if place<0:
		for k in PLACES:
			if carrying or not g.read.has("read_"+k):all.append(k)
	for k in ["lostlist","twocents","washup"]:
		if not g.read.has("read_"+k):all.append(k)

func action(id):
	if carrying:
		if id in PLACES:return ["在窗边坐下","坐李佳旁边","坐值班老师那桌"][PLACES.find(id)]
		if id=="breakfast":return "换个袋子带回班里"
	return TARGETS[id][1]

func clue():
	if carrying:return "挑个座。窗边是小满的书，过道是李佳的账本，最后一排有把红笔。也能直接回班。"
	if place<0:return "窗户对面是回班的东门。三处窗口都在打早饭，也可以先去看看谁占了座。"
	return "从写着「东门」的绿牌底下回教室。"

func say_near(g,who,txt,duration=3.69):
	g.ui.bike_speaker=who
	g.ui.pedal_text=txt
	g.ui.bike_talk=duration
	g.ui.remember(who,txt)

func reset_tray(g):
	force=Vector2.ZERO
	delta=Vector2.ZERO
	last_yaw=g.player.rotation.y
	last_move=Vector3.ZERO
	shake=0.
	sounded=false
	serve(chosen)
	tray_motion(g,1./60.)

func steady():
	return Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_physical_key_pressed(KEY_C)

func tray_motion(g,dt):
	# Damped sloshing. Impulses come from changes in velocity in player space.
	var vel=g.player.get_real_velocity() if g.player.velocity.length()>.03 else Vector3.ZERO
	var acceleration=g.player.basis.inverse()*(vel-last_move)
	var turn=angle_difference(last_yaw,g.player.rotation.y)
	var soft=steady()
	var scale_speed=.324 if soft else 1.
	if dt>.0:
		force+=Vector2(-acceleration.x*.718+clampf(turn,-.381,.381)*2.338,-acceleration.z*.646)*scale_speed
		force=force.limit_length(4.286)
		if g.bob:force.y+=sin(g.step*7.767)*vel.length()*.017*scale_speed
		force-=(delta*93.+force*(10.1 if soft else 4.318))*dt
		delta=(delta+force*dt).limit_length(.285)
	last_move=vel
	last_yaw=g.player.rotation.y
	var amount=delta.length()
	shake=maxf(.0,shake-dt)
	if amount>.168:
		spill=minf(1.,spill+dt*3.56)
		if not sounded:
			sounded=true
			g.snd.fx("clatter",-14,1.33)
			say_near(g,"食堂阿姨","嗳，别跑！袖子上那点儿，凉水搓。",4.)
		if shake<=.0:
			g.snd.fx("spill",-18,.91+amount)
			shake=.56
		if spill>.05:nodes.Spilled.show()
		g.read.meal_spill=spill
	var tilt=g.eye.rotation.x
	var bob=sin(g.step*7.)*minf(1.,vel.length()) if g.bob else 0.
	var pose=Vector3(.046+delta.x*.037,-.239-delta.y*.029+.0057*bob,-.466)
	var level=clampf(-tilt*.148,-.038,.052)
	pose.y+=level
	# When leaning in to read a notice, lower the tray under the line of sight.
	if g.eye.fov<60.:pose.y-=(60.-g.eye.fov)*.005
	var turn_basis=Basis.from_euler(Vector3(.278+delta.y*.347,.062,-delta.x*.351))
	tray.global_transform=g.eye.global_transform*Transform3D(turn_basis.scaled(Vector3.ONE*.796),pose)
	var liquid=nodes["Porridge"+str(chosen)]
	liquid.rotation=Vector3(delta.y*.754,0.,-delta.x*.762)
	liquid.position=LESS-Vector3.UP*(spill*.013+amount*.019)
	liquid.scale=Vector3(1.-spill*.059,1.,1.-spill*.059)

func advance(g,dt):
	if not running or g.west.active:return
	age+=dt
	var pos=g.player.position-CENTER
	clock_needle.rotation.z=-floorf(age)*PI/30.
	streams[0].volume_db=lerpf(-34.,-19.,smoothstep(1.46,5.16,-pos.z))
	if g.focusing or g.ui.caption!="" or g.locked:return
	if carrying:tray_motion(g,dt)
	if pos.z<1.95 and not has_been.has("window") and chosen<0:
		has_been.window=true
		say_near(g,"一号窗口","拌汤出锅了。谁要没葱花那碗？")
		g.snd.fx("clatter",-17,1.123,CENTER+Vector3(-5.72,1.,-5.723))
	if pos.z>5.01 and carrying and not has_been.has("pen"):
		has_been.pen=true
		say_near(g,"班主任","坐吧。我这儿不提考试。")
	if pos.x<-4.851 and pos.z> -2.36 and not has_been.has("pin") and place<0:
		has_been.pin=true
		say_near(g,"赵小满","蓝书包那儿。我把发卡压书上了。")
	if pos.x>6.17 and pos.z>2.5 and not has_been.has("card") and not g.read.has("meal_pick"):
		has_been.card=true
		say_near(g,"李佳","谁饭卡又搁回收台上了？")
	if pos.x>5.26 and pos.z> -2.01 and pos.z<1.513 and not has_been.has("leave"):
		has_been.leave=true
		g.snd.fx("chime",-19,.864,CENTER+EXIT)
	if sin((age-dt)*.97-.37)<0. and sin(age*.97-.37)>=0.:
		g.snd.fx("clatter",-17,.786,CENTER+Vector3(9.,1.17,4.93))

func remember(g,at,to,angle):
	remember_pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.hold_view(CENTER+at,CENTER+to,angle)

func put_back(g):
	if remember_pose.is_empty():return
	g.player.transform=remember_pose[0]
	g.eye.transform=remember_pose[1]
	g.eye.fov=remember_pose[2]
	g.player.velocity=Vector3.ZERO
	g.focusing=false
	remember_pose=[]
	if carrying:reset_tray(g)

func use(g,id):
	g.ui.hint_time=0.
	g.ui.guide=Vector2.ZERO
	g.ui.action=""
	g.ui.bike_talk=0.
	g.active=""
	g.pending="breakfast"
	g.timeline=[]
	tip_id=""
	g.read["read_"+id]=true
	if id=="breakfast":
		g.read.breakfast=true
		g.pending="rank"
		if carrying:
			g.read.meal_place=3
			g.read.meal_spill=spill
			g.timeline=["食堂阿姨|别端搪瓷碗上楼。来，我给你换个袋。","周远|她拿个杯子给我灌到离盖儿还剩一指。","食堂阿姨|慢点儿上去。考完了，分儿还跑得了？"]
		elif place<0:
			g.timeline=["李佳|不吃啦？","周远|家里吃过了。","李佳|那你捎句话。那谁给你空的位子，我先坐了啊。"]
		else:
			g.timeline=["值周生|别跑，楼道里刚拖过！"]
		g.timeline+=["!exam_day","班主任|月考成绩贴前头了。看完记得把名次抄下来，晚上让家长签字。"]
	elif id in COUNTER:
		chosen=COUNTER.find(id)
		var x=(chosen-1)*5.68
		remember(g,Vector3(x+.216,-.112,-4.259),Vector3(x+.176,1.259,-5.52),47.)
		g.snd.fx("clatter",-11,.966)
		g.timeline=[
			["一号窗口|烙饼还有半张脆的，给你还是给刚才那个女生？","周远|给她吧，我想往拌汤里泡。","一号窗口|她也是这么说的。","周远|那掰开吧。", "一号窗口|就等你这句话。"],
			["二号窗口|豆腐脑要啥？","周远|丸子，多搁点儿醋。","二号窗口|小满前脚刚给你捎走一碟。","周远|她说给我的？","二号窗口|一勺一勺往里倒。她吃得了？"],
			["三号窗口|稀的稠的？","周远|稠的。等会儿，还能往里加点儿稀的吗？","三号窗口|你们三班的真是，熬粥还得按你们的比例。","周远|我妈说太稠顶一上午，太稀顶一节操。"]][chosen].duplicate()
		g.timeline+=["!punch_meal",LINE_VARIANTS.price[0]%COST[chosen],"!lift_meal"]
	elif id in PLACES:
		var i=PLACES.find(id)
		var p=SEATS[i]
		if carrying:
			place=i
			carrying=false
			sitting=true
			g.read.meal_place=i
			g.read.meal_spill=spill
			set_seat(i)
			remember(g,Vector3(p.x+.147,-.215,p.z-.572),p+Vector3(-.207,.106,.046),55.)
			g.snd.fx("clatter",-9,.832)
			g.timeline=table_story(g,i)+["!settle_meal"]
		else:
			var props=[Vector3(-7.053,.878,.461),Vector3(1.207,.861,3.523),Vector3(-2.409,.864,6.478)][i]
			remember(g,props+Vector3(.192,-.951,-.391),props,41.)
			g.timeline=[
				["周远|书缝里别着一只小黄卡子。","赵小满|我上趟水房。回来看见你坐别人那儿，我就把你那半张饼吃了。"],
				["李佳|一道题，十块钱过三天，怎么吃能有一顿带鸡腿？","周远|数学题？","李佳|嗯。我自己出的。"],
				["周远|班主任的红笔。一张写着她自己名字的卷子。","班主任|看什么？只许你们做题啊。"]][i].duplicate()+["!food_back"]
	else:
		g.timeline=side_story(g,id)+["!food_back"]
	g.advance()

func table_story(g,id):
	match id:
		0:
			var trade=["赵小满|我这半张是外圈。脆的我咬一口，剩下的归你。","赵小满|那一小碟醋让我碰翻了。你看，我这袖子能就着吃。","赵小满|你看，我帮你拿了个小勺。你找找，沉底了。"][chosen]
			var lines=[trade,"周远|你不把发卡戴上？","赵小满|等会儿再戴。"]
			lines.append("赵小满|餐巾纸在书底下。咱俩袖口一个样了。" if spill>.051 else "赵小满|你往旁边挪挪，给我匀点儿太阳。")
			lines+=["周远|洗手的时候，我看见她对着玻璃，把刘海往两边分。",
				"赵小满|你家有小剪子吗？我昨晚拿剪书皮的，一下剪豁了。",
				"周远|……怪不得你头一回坐我右边。","赵小满|看着很傻吗？","周远|我才发现。","赵小满|那我今天坐回去。"]
			return lines
		1:
			var lines=["李佳|坐这儿。我不想答第三遍了。","周远|答什么？",
				"李佳|我饭卡上多了六十。你要也有，千万别说是我让你查的。"]
			if g.read.has("west_slate"):lines+=["周远|三百碗绿豆粥？","李佳|被你看见了啊。我后来把作文换成隔壁宿舍捡钥匙了。"]
			elif g.read.has("read_lostlist"):lines+=["周远|调价单写着退差额。","李佳|我去窗口算了，绿豆粥一碗退两毛，得喝三百碗。"]
			else:lines+=["周远|跟窗口说过没？","李佳|说了。阿姨说绿豆粥便宜了，补退以前的。我也没喝过三百碗啊。"]
			lines+=["李佳|班里说要采访一个受帮助的学生。问了两遍了。","周远|你给我借一下计算器。",
				"李佳|干吗？","周远|弄个错题。某同学早上喝了一百五十升绿豆粥，问他前两节课举了几次手。",
				"李佳|……滚。","周远|她一边笑，一边把计算器调成了静音。"]
			return lines
		_:
			return ["班主任|你那碗，别放卷子上。","周远|老师，这题你也写错了？",
				"班主任|嗯。刚刷卡机上的钱我都看成分数了。","周远|是这顿早饭的钱？",
				"班主任|余额。一百三十六。挺高的吧。","周远|那您拿红笔圈起来干吗？",
				"班主任|我姑娘四年级。我说你这个题太简单，人家非让我自己做一遍。",
				"班主任|我答应她了，做错一道，家长签字。","周远|您找谁签？",
				"班主任|中午回去找我妈。我还得听她念上一顿。"]

func side_story(g,id):
	if carrying:tray.hide()
	match id:
		"washup":
			g.read.meal_pick=true
			g.notices.update(g)
			remember(g,CARD+Vector3(-.08,-1.389,0.),CARD-Vector3(0.,.013,0.),31.)
			g.snd.fx("tin",-16,.64)
			var opening="周远|就是黑板上那张。背后果然有一串数字。" if g.read.has("lanyard") else "周远|有张饭卡，背面贴着胶布。"
			return [opening,"!flip_meal_card","周远|周一，两块。周二，两块。周三，三块五。",
				"食堂阿姨|别对着光看啦，替人家留点儿秘密。","周远|我朝反面扣好，推了过去。",
				"食堂阿姨|周三有炸鸡腿，连我都记着。你猜怎么着，买完了拿回去，得让全宿舍一人掰一口。"]
		"lostlist":
			remember(g,Vector3(7.439,.152,7.975),Vector3(7.579,2.15,9.126),49.)
			return ["调价单|绿豆粥由每碗五角下调为三角。多收部分退回本人饭卡。",
				"铅笔字|我第一次吃饭为什么也退了钱？","红笔字|上学期碗大。"]
		_:
			remember(g,Vector3(-9.,.156,-4.168),Vector3(-9.243,2.068,-5.445),59.)
			return ["周远|早饭的小黑板上有人拿粉笔添了一句，周六也开。","王杰|我爸说上礼拜六他退休，一下起得比我还早。",
				"王杰|我们俩在路上磨蹭了半天。到校门口，他问我，这个食堂家长能不能也办张卡？"]

func event(g,cmd):
	match cmd:
		"punch_meal":
			var x=(chosen-1)*5.68
			g.hold_view(CENTER+Vector3(x+.34,-.163,-4.796),CENTER+Vector3(x+.547,1.251,-5.219),42.)
			g.snd.fx("charge",-12,1.164)
			board[chosen].text=["36.40","29.00","41.00"][chosen]
			board[chosen].modulate=Color("ebff8b")
		"lift_meal":
			g.read.dish=chosen
			g.snd.fx("slide",-11,.936)
			remember_pose=[]
			var x=(chosen-1)*5.68
			g.place(CENTER+Vector3(x,0.,-4.054),CENTER+Vector3(x*.83,1.,3.59))
			g.eye.fov=66.
			g.focusing=false
			carrying=true
			g.ui.tip("按住 Shift 端稳了走。H 看看哪儿给你留了座。",5.776)
			reset_tray(g)
		"settle_meal":
			sitting=false
			g.snd.fx("chair",-15,.908)
			g.focusing=false
			g.eye.fov=66.
			var p=SEATS[place]
			g.place(CENTER+Vector3(p.x,0.,p.z-1.286),CENTER+EXIT)
			remember_pose=[]
			g.ui.tip("早饭吃完了。东门在三号窗口旁边。",4.)
		"flip_meal_card":
			var move=queue_card.create_tween().set_trans(Tween.TRANS_SINE)
			move.tween_property(queue_card,"position",CARD+Vector3.UP*.046,.218)
			move.parallel().tween_property(queue_card,"rotation:x",PI,.507).set_delay(.113)
			move.tween_property(queue_card,"position",CARD+Vector3.UP*.013,.123)
			g.snd.fx("paper",-18,1.26)
		"food_back":
			if g.read.has("meal_pick"):queue_card.hide()
			put_back(g)
	return false

func recall(g,id):
	var seat=g.read.get("meal_place",-1)
	match id:
		"slip":
			if seat==2:
				g.timeline.insert(1,"周远|老师，您说过不提考试的。")
				g.timeline.insert(2,"班主任|我说我在食堂不提。")
				g.timeline.insert(3,"班主任|……让我把话问完。")
		"gate":
			if seat==1:g.timeline.insert(2,"李佳|快。红笔借我一下。我把你那道绿豆粥的题印到班报上了，没署真名。")
		"camera":
			if seat==0:g.timeline.insert(1,"赵小满|周远，你站到我左边来。今年我自己剪的，还是剪豁了。")

var aim=0
var tip_id=""
func guide(g):
	var choices=["breakfast"]
	if carrying:choices=["hairpin","abacus","inkpen","breakfast"]
	elif chosen<0:choices+=COUNTER
	if not g.read.has("paw_mark"):choices.append("calico")
	if g.ui.hint_time<=0. or tip_id not in choices:aim=0
	else:aim=posmod(aim+1,choices.size())
	tip_id=choices[aim]
	var phrases={
		"breakfast":"教室在东门外，三号窗口右转。",
		"calico":"三号窗口回头看，柱子下的木箱子上趴着只猫。",
		"griddle":"最左边一号，烙饼刚出锅。",
		"tofu":"中间窗口，豆腐脑可以加丸子。",
		"millet":"东门旁边的三号窗口，小米粥和馒头。",
		"hairpin":"小满在窗边。暖气旁、放着书的那张桌子。",
		"abacus":"李佳的计算器贴着胶布，中间过道东侧。",
		"inkpen":"回收台对面，最后一排。老师红笔没盖笔帽。"}
	g.ui.tip(phrases[tip_id]+("  再按 H 换一处" if choices.size()>1 else ""),5.24)
func direct(g):
	if tip_id=="" or g.ui.hint_time<=0. or g.active==tip_id:return
	var local=g.eye.to_local(g.spots[tip_id][0])
	var p=Vector2(local.x,-local.y) if local.z<0 else Vector2(signf(local.x) if absf(local.x)>.05 else 1.,0.)
	g.ui.guide=p
