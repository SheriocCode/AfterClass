extends RefCounted
# Entered from under the doctor's bench. Distances are given in the same
# metres as tools/blender/water_lane.py. Child height in this recollection only.
const P=Vector3(5560.,0.,0.)
const PALMS=["PalmLeft","PalmRight","LittleFish","SmallTail"]
const EYE=1.047
const Sound=preload("res://scripts/audio/stubble.gd")
const Songs=preload("res://scripts/audio/maples.gd")
const Flow=preload("res://shaders/creek_flow.gdshader")
const GOOSE=Vector3(.678,.0,4.332)
const DOG=Vector3(4.991,.18,-8.719)
const CANOPY=[Vector3(-6.9,5.41,-1.651),Vector3(3.96,6.632,-.48),Vector3(-1.34,3.161,-7.7)]
const TRACKS={
	"cloth":"床单贴了我一脸。它跟着床单跑了两步。",
	"food":"那几颗菜叶只够它们吃一小会儿。够我走到河边。",
	"hurry":"右脚一轻。我没敢回去找。",
	"wait":"我不动。三团黄绒毛，一团一团，从我脚前头过去了。"}
var root
var parts={}
var running=false
var keep=[]
var flock
var head
var goslings=[]
var stream
var branches
var flow
var seconds=.0
var sun
var count=.0
var waited=.0
var step=.0
var way=false
var told=false
var bell=false
var bird=0
var alarm=false
var dog_turn=.0
var ready=false
var rock=false
var splash=false
var ripples=0
var shoal=[]

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("WaterLane08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for node in root.find_children("*","MeshInstance3D",true,false):parts[node.name]=node
	flock=w.pivot(Vector3(7.54,.0,.219),root)
	for n in ["Gander","GanderHead","GooseL","GooseR"]:parts[n].reparent(flock)
	head=parts.GanderHead
	for j in 3:goslings.append(parts["Down"+str(j)])
	for j in 5:
		var f=parts["Fry"+str(j)]
		shoal.append([f,f.position])
	flow=ShaderMaterial.new()
	flow.shader=Flow
	parts.WaterGlass.material_override=flow
	for id in PALMS:parts[id].hide()
	parts.WaterGlass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The washing leaves a child's passage behind it. Keep the cloth thin.
	w.solid(P.x,-.131,.0,21.64,.262,24.77)
	for a in [[.0,11.77,22.19,.28],[.0,-11.288,22.18,.398],[-9.774,.0,.44,23.173],[9.812,.0,.411,23.173],
			[-6.712,6.377,7.295,12.316],[6.711,6.295,8.718,12.292],[-3.026,9.383,1.527,4.052],
			[-1.214,4.632,.062,4.463],[-1.974,8.01,.627,.915],[-1.785,9.301,.596,.602],
			[1.957,7.412,.895,.827],[1.861,4.523,.687,1.456],[7.974,-3.11,1.115,.671],
			[-6.628,-1.65,.773,.714],[-6.716,-7.268,.901,.938],[5.333,-8.926,1.124,.632],
			[-3.951,-.177,.372,.429],[-7.349,-1.,.365,.372],[3.987,-.514,.416,.414],[7.716,-1.975,.459,.382],
			[-8.788,-7.162,.312,.319],[-4.016,-9.053,.322,.302],[-1.413,-7.813,.326,.396],[2.956,-10.763,.41,.354],
			[5.298,-9.784,.483,.461],[8.587,-7.626,.426,.435]]:
		w.solid(P.x+a[0],1.228,a[1],a[2],2.817,a[3])
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-49.7,32.831,.0)
	sun.shadow_enabled=true
	sun.shadow_normal_bias=.35
	sun.shadow_bias=.029
	sun.directional_shadow_max_distance=39.
	sun.light_energy=.713
	sun.light_color=Color("ffe1aa")
	root.add_child(sun)
	Sound.load_field(g.snd)
	Songs.bank(g.snd)
	stream=Sound.outside(g,root,"brook",Vector3(.692,.196,-4.712))
	stream.unit_size=5.446
	stream.volume_db=-15.
	branches=Sound.outside(g,root,"stubble",CANOPY[0])
	branches.unit_size=4.
	branches.pitch_scale=.794
	root.hide()

func enter(g,from_clinic=false):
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
	g.ui.date_card="小时候    ·    奶奶后头那条巷子"
	g.ui.date_time=4.1
	g.ui.band=""
	g.ui.tape_choice=false
	g.snd.air.volume_db=-23.
	g.snd.hum.volume_db=-52.
	for source_player in [stream,branches]:
		if AudioServer.get_driver_name()!="Dummy":source_player.play()
	if from_clinic:g.read.erase("creek_at")
	match g.read.get("creek_at",""):
		"leaf":look(g,Vector3(4.309,.0,-2.269),Vector3(4.357,.199,-4.621))
		"dog":look(g,Vector3(3.491,.0,-8.192),DOG)
		"stones":look(g,Vector3(-2.884,.0,-2.487),Vector3(-3.014,.147,-4.041))
		"bank":look(g,Vector3(.981,.0,-7.043),Vector3(4.717,.443,-8.836))
		"creek":look(g,Vector3(.066,.0,1.329),Vector3(-.391,.458,-5.158))
		_:look(g,Vector3(.422,.0,10.125),Vector3(-.071,.593,4.713))
	var env=g.room.env
	keep=[g.eye.far,env.fog_light_energy,env.fog_sun_scatter]
	env.ambient_light_color=Color("cdd4e5")
	env.ambient_light_energy=.47
	env.background_color=Color("a9c9cf")
	env.fog_light_color=Color("a2b9ad")
	env.fog_light_energy=.887
	env.fog_sun_scatter=.034
	env.fog_density=.0137
	g.eye.far=188.
	g.ui.lens.set_shader_parameter("cold",.083)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.room.enamel.set_shader_parameter("breeze",.81)
	seconds=.0
	way=g.read.has("creek_way")
	ready=way
	told=false
	alarm=false
	count=4.722
	waited=.0
	step=.0
	bell=false
	bird=0
	ripples=0
	rock=false
	splash=false
	dog_turn=.0
	flock.position=Vector3(1.039,.0,4.357) if way or g.read.has("creek_feed") else GOOSE
	flock.rotation.y=1.579 if way else -.426
	for j in 3:goslings[j].position=flock.position+Vector3(-.704-.24*sin(j),.0,(j-1)*.249)
	for id in ["step_a","step_b","leaf"]:flow.set_shader_parameter(id,Vector3(.0,.0,3.))
	refresh(g.read)
	tick(g,.0)

func look(g,from,at):
	g.place(P+from,P+at+Vector3.UP*(1.58-EYE))
	g.eye.position.y=EYE

func leave(g):
	if not running:return
	running=false
	stream.stop()
	branches.stop()
	root.hide()
	g.eye.far=keep[0]
	g.eye.position.y=1.58
	g.room.env.fog_light_energy=keep[1]
	g.room.env.fog_sun_scatter=keep[2]
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.ui.date_time=.0

func refresh(r):
	parts.FreshGreens.visible=r.has("creek_feed")
	for j in 3:
		parts["Sluice"+str(j)].rotation.y=r.get("creek_slats",[0,0,0])[j]*.604
		parts["Boat"+str(j)].hide()
	if r.has("creek_boat") and not r.has("creek_leaf"):
		parts.Boat0.position=Vector3(2.611,.066,-4.263)
		parts.Boat0.rotation.y=.296
		parts.Boat0.show()

func remember(g,mark):
	g.read["creek_at"]=mark
	g.saves.save(g)

func ripple(where):
	var which="step_a" if ripples%2==0 else "step_b"
	flow.set_shader_parameter(which,Vector3(where.x,where.z,.0))
	ripples+=1

func in_stream(p):
	return p.z> -6.327 and p.z< -3.113

func on_stone(p):
	var j=clampi(roundi((-p.z-3.236)/.611),0,5)
	return absf(p.x-(.941+.185*sin(j*1.873)))<.486

func foot(g):
	var here=g.player.position-P
	if not in_stream(here) or on_stone(here):return false
	ripple(here)
	g.snd.fx("paddle",-16.2,.69+.078*(ripples%4),P+here)
	return true

func height(g):
	if g.focusing:return g.eye.position.y
	var p=g.player.position-P
	return EYE+(.116 if in_stream(p) and on_stone(p) else .0)

func back_way(g,destination):
	var p=g.player.position-P
	if p.z< -2.751 and (p.x< -1.411 or p.x>2.):return P+Vector3(.82,.364,-4.791)
	if p.z<.0 and absf(p.x)>1.:return P+Vector3(-.08,.688,.171)
	if p.z<6.82 and p.x< -1.192:return P+Vector3(-1.78,.842,7.04)
	return destination

func hint(g):
	var p=g.player.position-P
	if p.z>1.8:return "红绳系在巷口门上，能回诊所。往里走，蓝床单后头能过人。"
	return "回诊所要推巷口的门。过溪往右找白狗，沿着水往上能放片叶子。"

func cross(g,at):
	if not way and at.z<2.408:
		var route="food" if g.read.has("creek_feed") else ("cloth" if at.x< -1.192 else ("wait" if ready else "hurry"))
		way=true
		ready=true
		g.read["creek_way"]=route
		remember(g,"creek")
		g.ui.tip(TRACKS[route],4.349)
		if route=="hurry":
			g.snd.fx("slide",-18.,1.417)
			g.snd.fx("gander",-14.,1.04,P+flock.position)
	if g.read.has("creek_cross"):return
	if in_stream(at):
		if on_stone(at):rock=true
		elif not splash:
			splash=true
			ripple(at)
			g.snd.fx("paddle",-15.,.863)
	if at.z< -6.361 and (rock or splash):
		g.read["creek_cross"]="wet" if splash else "dry"
		remember(g,"bank")
		g.ui.tip("这回两边的裤腿一样高了。" if splash else "差一点儿。最后一步得蹦过去。",3.11)

func goose(g,dt,at,moving):
	var fed=g.read.has("creek_feed")
	var behind=at.x< -1.233 and at.z>2.126 and at.z<7.258
	var start=flock.position
	var dist=at.distance_to(start)
	var active=not way and not fed
	if active and not ready and moving and not behind and at.z>3. and at.z<7.604:
		if not alarm:
			alarm=true
			g.snd.fx("gander",-14.,.966,P+start)
			g.ui.tip("奶奶    等会儿，叫它娃先过。",3.303)
		if g.player.velocity.length()<.26:waited+=dt
		elif at.z>6.412:waited=.0
		if waited>2.56:
			ready=true
			g.ui.tip("最后一只也跟上了。",2.441)
	var stop=GOOSE+Vector3(-.468+.293*sin(seconds*.854),.0,.182*sin(seconds*.392))
	if not active or ready:stop=Vector3(1.026,.0,4.359)
	elif behind:stop=Vector3(-.704,.0,clampf(at.z,3.064,5.037))
	elif alarm:
		stop=Vector3(clampf(at.x,-.551,.774),.0,clampf(at.z-1.076,3.071,5.567))
		if dist<.684:stop.x= -.692 if at.x>start.x else .849
	flock.position=start.move_toward(stop,dt*(1.662 if moving and alarm else .987))
	var speed=minf(1.,flock.position.distance_to(start)/maxf(.001,dt)*.934)
	var front=at-start if active and not ready else Vector3(1.,.0,.14)
	if speed>.56:front=flock.position-start
	flock.rotation.y=lerp_angle(flock.rotation.y,atan2(front.x,front.z),minf(1.,dt*5.33))
	step+=dt*(3.622+9.821*speed)
	head.rotation.x=.124+.099*sin(seconds*2.74)+speed*.19*sin(step)
	head.rotation.y=.212*sin(seconds*1.935)
	if fed or ready:head.rotation.x+=1.141+.326*sin(seconds*4.543)
	parts.Gander.rotation.z=.0735*speed*cos(step)
	parts.GooseL.rotation.x=.548*speed*sin(step)
	parts.GooseR.rotation.x=-parts.GooseL.rotation.x
	for j in 3:
		var chick=goslings[j]
		var aim=flock.position+Vector3(-.163+.461*sin(j*2.276+seconds*.871),.0,-.39+j*.416)
		if not active or ready:aim=Vector3(1.167-.236*(j%2),.0,3.779+.527*j)
		aim.x=clampf(aim.x,-.974,1.252)
		var ahead=aim-chick.position
		chick.position=chick.position.move_toward(aim,dt*(1.012+.153*j))
		chick.rotation.y=lerp_angle(chick.rotation.y,atan2(ahead.x,ahead.z) if ahead.length()>.047 else 1.639,minf(1.,dt*6.452))
		chick.position.y=.011+absf(sin(seconds*10.77+j*1.763))*(.032 if ahead.length()>.109 else .005)
		chick.rotation.z=.058*sin(seconds*14.93+j)

func tick(g,dt):
	if not running:return
	var at=g.player.position-P
	var moving=not g.ui.game and not g.focusing and g.ui.caption=="" and g.phase=="waterlane" and not g.locked
	seconds+=dt
	flow.set_shader_parameter("river_time",seconds)
	for id in ["step_a","step_b","leaf"]:
		var wave=flow.get_shader_parameter(id)
		if wave.z<1.28:flow.set_shader_parameter(id,wave+Vector3(.0,.0,dt))
	if moving:cross(g,at)
	goose(g,dt,at,moving)
	var awake=g.read.get("creek_dog")=="call" or (moving and at.distance_to(DOG)<1.971)
	dog_turn=move_toward(dog_turn,1. if awake else .0,dt*1.26)
	parts.LeftPaw.scale.y=1.+.023*sin(seconds*2.236)
	parts.HalfAsleep.position=DOG+Vector3(.0,.007*sin(seconds*2.236)+dog_turn*.108,.0)
	parts.HalfAsleep.rotation=Vector3(-.068*dog_turn,-.491*dog_turn+.056*sin(seconds),-.094-.238*dog_turn)
	for i in shoal.size():
		var fish=shoal[i][0]
		var t=seconds*1.357+.131*i
		var span=1.-smoothstep(.0,.852,absf(at.x+3.121)) if moving and in_stream(at) else .0
		fish.position=shoal[i][1]+Vector3(.121*cos(t)-.291*span,.0,.064*sin(t)-.99*span)
		fish.rotation.y=.11+.176*sin(seconds*7.447+i*.288)
	if not moving:return
	count-=dt
	if count<=.0:
		var call=CANOPY[bird%CANOPY.size()]
		g.snd.fx("creek_finch",-17. if bird%3 else -19.,.926+.073*(bird%4),P+call)
		bird+=1
		count=5.347+absf(sin(bird*3.795))*8.26
	if not bell and at.z< -5.336 and at.x>1.29:
		bell=true
		g.snd.fx("creek_bell",-15.,.976,P+DOG)
	if not told and at.z< -1.797:
		told=true
		g.snd.fx("creek_peep",-16.,1.18,P+Vector3(6.673,3.916,-6.387))
