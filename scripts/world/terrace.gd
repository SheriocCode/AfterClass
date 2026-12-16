extends RefCounted
# An October seen from below the top rail of a farm tricycle.
const P=Vector3(4070.,.0,.0)
const ROW=Vector3(-3.61,.0,1.644)
const ASH=Vector3(-7.555,.0,-4.655)
const BERRY=Vector3(4.478,.0,-3.184)
const CART=Vector3(1.43,.0,-8.378)
const DAD=Vector3(-7.599,.0,-6.548)
const WATER=Vector3(7.54,.0,.219)
const HEIGHT=1.183
const Sound=preload("res://scripts/audio/stubble.gd")
var up=preload("res://scripts/world/upland.gd").new()
var root
var parts={}
var running=false
var keep=[]
var sun
var light
var smoke=[]
var dust=[]
var time=.0
var body
var wing=.0
var stepping=.0
var return_time=.0
var goose_track=false
var rustle
var stream
var glow
var floor_shadow
var marks=[]
var heap=[]
var stones=[]

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("October08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for node in root.find_children("*","MeshInstance3D",true,false):parts[node.name]=node
	body=w.pivot(WATER,root)
	for n in ["Gander","GanderHead","GooseL","GooseR"]:parts[n].reparent(body)
	floor_shadow=haze(w,Vector3(0,.031,.0),Vector3(.469,.007,.729),Color("36251151"))
	for i in 12:
		var a=parts["Loam%02d"%i]
		var b=parts["Under%02d"%i]
		marks.append(a)
		heap.append(a.transform)
		stones.append(b)
	w.solid(P.x-.69,-.123,.0,20.38,.246,20.541)
	up.build(g,self)
	for q in [[9.337,.0,.387,20.918],[-.771,-9.84,20.774,.524],[-.709,9.914,20.826,.586],
			[4.467,-3.28,1.174,1.113],[5.223,-4.991,1.48,2.194],[6.049,-6.488,1.311,2.003],
			[-7.511,-4.627,1.488,1.386],[-7.211,-6.561,1.994,.587],[-8.868,-4.659,1.154,.863],
			[-7.024,.643,1.569,1.062],[-5.074,.965,.864,.739],[-3.61,1.643,1.235,.912],
			[1.383,-8.312,2.779,1.354],[-1.971,-8.716,1.794,.543],[5.191,6.969,3.412,5.013],
			[8.969,6.684,.587,.576],[8.849,-6.741,.533,.549]]:
		w.solid(P.x+q[0],1.128,q[1],q[2],2.653,q[3])
	var coal=ASH+Vector3.UP*.426
	light=w.lamp(coal.x,coal.y,coal.z,.71,"ff9a49",2.939,root)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-22.1,43.,.0)
	sun.shadow_enabled=true
	sun.shadow_normal_bias=.492
	sun.shadow_bias=.047
	sun.directional_shadow_max_distance=51.
	sun.light_energy=.708
	sun.light_color=Color("ffce93")
	root.add_child(sun)
	for j in 18:smoke.append(haze(w,Vector3.ZERO,Vector3.ONE,Color("eadabb18")))
	for j in 32:dust.append(haze(w,Vector3.ZERO,Vector3(.011,.013,.015),Color("f5da8d96")))
	Sound.load_field(g.snd)
	rustle=Sound.outside(g,root,"stubble",Vector3(4.44,.763,5.44))
	stream=Sound.outside(g,root,"brook",Vector3(9.326,.177,1.06))
	glow=Sound.outside(g,root,"fieldfire",ASH+Vector3.UP*.274)
	root.hide()

func haze(w,at,sz,c):
	var a=w.oval(at.x,at.y,at.z,1.,1.,1.,"897e6a",root)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=c
	a.material_override=mat
	a.scale=sz
	a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return a

func enter(g):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.mist.hide()
	g.girl.hide()
	g.dad.stand(false)
	g.dad.show()
	g.dad.position=P+DAD
	g.dad.rotation.y=.26
	g.dad.following=true
	g.dad.feeling=.181
	g.late=true
	g.focusing=false
	root.show()
	running=true
	g.ui.date_card="北巷后头    ·    我还够不着车沿那年"
	g.ui.date_time=4.376
	g.ui.band=""
	g.ui.tape_choice=false
	g.snd.air.volume_db=-19.3
	g.snd.hum.volume_db=-46.
	for source in [rustle,stream,glow]:
		if AudioServer.get_driver_name()!="Dummy":source.play()
	g.place(P+Vector3(.537,.0,7.522),P+Vector3(-3.918,.976,-.224))
	g.eye.position.y=HEIGHT
	var env=g.room.env
	keep=[g.eye.far,env.fog_light_energy,env.fog_sun_scatter]
	env.ambient_light_color=Color("c2c9d5")
	env.ambient_light_energy=.494
	env.background_color=Color("a6b7c5")
	env.fog_light_color=Color("a8a8ad")
	env.fog_light_energy=.893
	env.fog_sun_scatter=.027
	env.fog_density=.00968
	g.eye.far=337.
	g.ui.lens.set_shader_parameter("cold",.015)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.room.enamel.set_shader_parameter("breeze",1.091)
	body.position=WATER
	stepping=.0
	return_time=.0
	goose_track=false
	up.reset(g)
	update_objects(g.read)
	tick(g,.0)

func update_objects(r):
	var uncovered=r.get("field_loam",0)
	for j in marks.size():
		marks[j].transform=heap[j]
		marks[j].visible=(uncovered&(1<<j))==0
		stones[j].visible=true
		stones[j].position.y=heap[j].origin.y+(.052 if j==2 and (uncovered&4) else .0)
	parts.HalfLeft.hide()
	parts.HalfRight.hide()
	for j in 3:
		var t=parts["Baked"+str(j)]
		t.show()
		t.rotation=Vector3.ZERO
		t.position=ASH+Vector3(.303*(j-1),.259,.106 if j==1 else -.042)
		if r.get("field_hot",-1)==j:t.hide()

func leave(g):
	if not running:return
	running=false
	for source in [rustle,stream,glow]:source.stop()
	root.hide()
	g.dad.stride=.0
	g.dad.hide()
	g.dad.following=false
	g.eye.far=keep[0]
	g.eye.position.y=1.58
	g.room.env.fog_light_energy=keep[1]
	g.room.env.fog_sun_scatter=keep[2]
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.ui.date_time=.0

func gander(g,dt,foot):
	var dist=foot.distance_to(body.position)
	var runs=g.ui.caption=="" and not g.focusing and not g.ui.game
	var by_water=foot.x>6.79 and foot.z> -4.616 and foot.z<4.025
	if runs and not goose_track and return_time<=.0 and by_water and dist<2.487:
		goose_track=true
		return_time=3.84
		g.snd.fx("gander",-15.,1.017,P+body.position)
		if not g.read.has("field_goose"):
			g.ui.tip("父亲    拖鞋不要了？往哪儿跑？",3.47)
			g.read["field_goose"]=true
	if runs:return_time=maxf(.0,return_time-dt)
	if return_time<1.16 or not by_water:goose_track=false
	var goal=(foot-Vector3(.041,foot.y,.0)) if goose_track else WATER
	var rel=goal-body.position
	var gap=.826 if goose_track else .16
	var speed=minf(1.769 if goose_track else .69,maxf(.0,rel.length()-gap)*2.68) if runs else .0
	stepping=move_toward(stepping,speed,dt*4.86)
	if rel.length()>.02:
		body.position=body.position.move_toward(goal,stepping*dt)
		body.rotation.y=lerp_angle(body.rotation.y,atan2(rel.x,rel.z),1.-exp(-dt*8.743))
	wing+=dt*stepping*12.29
	var roll=minf(1.,stepping)
	parts.GanderHead.rotation.x=.112+.096*sin(time*3.)+.18*roll*sin(wing)+(.58 if goose_track else .0)
	parts.GanderHead.rotation.y=.18*sin(time*2.331)
	parts.Gander.rotation.z=.061*roll*cos(wing)
	parts.GooseL.rotation.x=.536*roll*sin(wing)
	parts.GooseR.rotation.x=-.536*roll*sin(wing)
	floor_shadow.position=body.position+Vector3.UP*.03
	floor_shadow.rotation.y=body.rotation.y

func tick(g,dt):
	time+=dt
	up.tick(g,dt)
	var foot=g.player.position-P
	gander(g,dt,foot)
	light.light_energy=.815+.086*sin(27.932*time)+.13*sin(13.967*time)
	for j in smoke.size():
		var cloud=smoke[j]
		var a=fposmod(time*.438+j*.2264,1.)
		var wide=.136+a*.854
		var wave=j*1.489+time
		cloud.position=ASH+Vector3(.359*cos(wave)+a*a*.918,.283+1.28*a,.231*sin(wave)+.441*a*a)
		cloud.scale=Vector3(wide,wide*.817,wide*.826)
		cloud.material_override.albedo_color=Color(.829,.798,.704,.081*sin(PI*a))
	for j in dust.size():
		var a=fposmod(time*.157+j*.12576,1.)
		var mote=dust[j]
		mote.position=Vector3(-9.95+17.83*a,1.13+.859*cos(4.733*j+time*1.827),-7.53+15.1*fposmod(j*.3843,1.)+.484*sin(j+time*.945))
		mote.material_override.albedo_color=Color(.976,.818,.473,.588*sin(a*PI))
