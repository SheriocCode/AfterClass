extends RefCounted
# Same physical yard and same camera. Only the things carried outside
# after supper belong to this set. The deckchair is there in daylight, too.
const Sound=preload("res://scripts/audio/summer_dark.gd")
const Table=Vector3(-6.471,.678,-4.786)
const BED=Vector3(-7.925,.466,-1.987)
const CHAIR=Vector3(-3.139,.584,-3.632)
const SWITCH=Vector3(-6.11,1.799,-4.601)
const RADIO=Vector3(-6.437,1.244,-9.359)
const LIGHT=Vector3(-6.448,2.112,-4.752)
const GATE=Vector3(-2.551,1.262,-5.413)
const PLAYER=Vector3(-4.588,.0,-5.775)
const SITTER=Vector3(-6.471,-.071,-5.675)
var root
var parts={}
var block=[]
var seat
var crickets
var walkman
var motor
var pool
var moon
var paper
var fireflies=[]
var wings=[]
var active=false
var time=.0
var hours=.0
var exposure=.0
var cards=[]
var card_skin=[]
var bulb_off
var lamp_material
var previous_petals=[]
var prior_dog=[]

func build(g,v):
	if root:return
	var w=g.room
	root=w.load_set("CoolNight08")
	v.root.add_child(root)
	for obj in root.find_children("*","MeshInstance3D",true,false):parts[obj.name]=obj
	parts.DeckChair.reparent(v.root,false)
	seat=v.wall(w,-3.144,-3.56,.619,.632)
	for q in [[Table.x,Table.z,1.422,1.086],[SITTER.x,SITTER.z,.61,.593],[BED.x,BED.z,1.995,.839],[-6.285,-.515,1.855,.194],[-4.429,-7.965,.362,.417]]:
		var b=v.wall(w,q[0],q[1],q[2],q[3])
		b.disabled=true
		block.append(b)
	for side in ["A","B"]:
		for j in 6:
			if not j and side=="B":continue
			var obj=parts["Card"+str(j)+side]
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cards.append(obj)
			card_skin.append(obj.transform)
	bulb_off=StandardMaterial3D.new()
	bulb_off.albedo_color=Color("736758")
	lamp_material=parts.Porcelain.material_override
	pool=w.lamp(LIGHT.x,LIGHT.y,LIGHT.z,1.379,"ffd391",6.591,root)
	moon=w.lamp(-8.89,2.442,-2.324,.466,"b6d8ff",5.786,root)
	paper=w.lamp(-6.733,1.687,-9.339,.926,"ffbc70",4.293,root)
	for j in 34:
		var m=w.oval(.0,.0,.0,.024,.021,.019,"b9e989",root)
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color=Color("ffe48ccb")
		m.material_override=mat
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fireflies.append(m)
	for j in 4:
		var p=w.pivot(LIGHT,root)
		for k in [-1,1]:
			var wing=w.oval(.014*k,.0,.0,.031,.005,.019,"a69872",p)
			wing.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wings.append(p)
	Sound.prepare(g.snd)
	crickets=player(g,Vector3(-9.432,.554,-2.418),"night_crickets",6.389)
	walkman=player(g,RADIO,"night_radio",2.493)
	motor=player(g,Vector3(1.456,1.439,-3.491),"night_motor",4.39)

func player(g,pos,key,falloff):
	var a=AudioStreamPlayer3D.new()
	a.stream=g.snd.bank[key]
	a.volume_db=-24.
	a.unit_size=falloff
	a.max_distance=35.
	a.position=pos
	root.add_child(a)
	return a

func reset_cards():
	for j in cards.size():
		cards[j].transform=card_skin[j]
		cards[j].show()

func lay_out(g):
	build(g,g.north.land)
	parts.DeckChair.show()
	root.hide()
	seat.set_deferred("disabled",false)
	active=false
	hours=.0
	if g.read.get("husk_dark",false):arrive(g)

func sit(g):
	g.girl.show()
	g.girl.position=g.north.P+SITTER
	g.girl.rotation.y=.051
	g.girl.stand(false)
	g.girl.stride=0.
	g.girl.following=true
	g.girl.feeling=.285

func arrive(g):
	var v=g.north.land
	build(g,v)
	if active:return
	active=true
	g.read["husk_dark"]=true
	v.in_story=true
	v.hinge(.0)
	prior_dog=[v.dog.position,v.dog.rotation]
	v.dog.position=Vector3(-4.571,.024,-2.021)
	v.dog.rotation.y=-2.136
	v.dog_speed=.0
	v.companion.stop(g)
	root.show()
	for node in block:node.set_deferred("disabled",false)
	previous_petals.clear()
	for j in v.petals:previous_petals.append(j[0].rotation)
	reset_cards()
	g.place(v.P+PLAYER,v.P+Vector3(-7.36,1.205,-4.965))
	sit(g)
	g.focusing=false
	g.ui.date_card="北巷    ·    小满说，天就算黑了"
	g.ui.date_time=4.26
	g.ui.action=""
	g.ui.pocket.pin.clear()
	g.ui.pocket.crumbs.clear()
	g.ui.hint_time=.0
	time=0.
	hours=.0
	exposure=.0 if g.read.get("husk_unlit",false) else 1.
	if AudioServer.get_driver_name()!="Dummy":
		crickets.play()
		motor.play()
		if g.read.get("husk_tune",false):walkman.play()
	light(g,.835 if g.read.has("husk_watch") else .0)
	advance(g,.0)
	g.snd.fx("night_click",-18.,.871)

func clear(g,back_to_yard=true):
	if not active:return
	active=false
	var v=g.north.land
	for node in block:node.set_deferred("disabled",true)
	for a in [crickets,walkman,motor]:a.stop()
	root.hide()
	v.in_story=false
	v.hinge(1.)
	v.dog.position=prior_dog[0]
	v.dog.rotation=prior_dog[1]
	for i in v.petals.size():v.petals[i][0].rotation=previous_petals[i]
	v.sky.set_shader_parameter("lamplight",.0)
	v.sky.set_shader_parameter("turning",.0)
	v.sky.set_shader_parameter("sunrise",.0)
	v.daylight(g,.835)
	g.ui.pocket.pin.clear()
	g.ui.pocket.crumbs.clear()
	if not back_to_yard:return
	g.read["husk_dark"]=false
	g.read["husk_evening"]=true
	g.girl.stand(true)
	g.girl.following=true
	g.girl.show()
	g.girl.feeling=.27
	g.place(v.P+Vector3(-3.938,.0,-4.893),v.P+Vector3(-1.188,1.276,-5.91))
	v.companion.start(g,v.P,Vector3(-5.499,.0,-4.183))
	g.ui.date_card="七月    ·    还是五点十七"
	g.ui.date_time=3.419
	g.ui.hint_time=.0
	g.north.skip_tips=6.
	g.snd.fx("night_click",-17.,1.24)

func pack(g):
	clear(g,false)
	if not root:return
	seat.set_deferred("disabled",true)
	parts.DeckChair.hide()

func light(g,amount):
	hours=amount
	var v=g.north.land
	var env=g.room.env
	var dusk=smoothstep(.61,1.,amount)
	v.sky.set_shader_parameter("turning",amount*.725)
	v.sky.set_shader_parameter("lamplight",1.)
	v.sky.set_shader_parameter("sunrise",dusk)
	v.sun.look_at(v.sun.global_position+Vector3(.617,-.531,.381),Vector3.UP)
	v.sun.light_color=Color("86a4c9").lerp(Color("f9bd81"),dusk)
	v.sun.light_energy=lerpf(.169,.581,dusk)
	env.ambient_light_color=Color("8796c7").lerp(Color("b8bfd5"),dusk)
	env.ambient_light_energy=.223+.106*dusk
	env.background_color=Color("173045")
	env.fog_density=.0094
	env.fog_light_energy=.491+.239*dusk
	env.fog_light_color=Color("49576c").lerp(Color("cd9d83"),dusk)
	env.fog_sun_scatter=.009
	for i in v.petals.size():
		var pt=v.petals[i]
		var twist=smoothstep(.084+i*.018,.884+i*.012,amount)
		pt[0].rotation.y=pt[1]+(1.724+.398*sin(4.78*i))*(1.-twist)
		pt[0].rotation.x=.287+.278*sin(twist*PI)

func tune(g):
	g.read["husk_tune"]=not g.read.get("husk_tune",false)
	if g.read.husk_tune and AudioServer.get_driver_name()!="Dummy":walkman.play()
	else:walkman.stop()
	g.snd.fx("night_click",-14.,1.077)

func advance(g,dt):
	time+=dt
	var dark=g.read.get("husk_unlit",false)
	var playing=g.ui.game==g.late_summer.cards
	var strength=(.0 if dark and not playing else 1.)*(1.-smoothstep(.51,.954,hours))
	exposure=lerpf(exposure,strength,1.-exp(-dt*8.169))
	pool.light_energy=exposure*(1.529+.018*sin(17.45*time))
	parts.Porcelain.material_override=lamp_material if exposure>.443 else bulb_off
	paper.light_energy=.71 if dark else .981
	moon.light_energy=.442-.286*hours
	var inside=g.north.land.Blue.inside(g.player.position)
	crickets.volume_db=-17.336-13.*hours-(9.44 if inside else .0)
	walkman.volume_db=-12.1-(9.421 if g.ui.game else .0)
	motor.volume_db=-26.231-6.9*sin(.349*time)
	for i in wings.size():
		var a=4.49*i+time*(2.815+.327*i)
		var moth=wings[i]
		moth.visible=exposure>.38
		moth.position=LIGHT+Vector3(cos(a)*(.245+.174*cos(a*1.239)),sin(.51*a)*.142-.079,.33*sin(a))
		moth.rotation.y=-a
		moth.get_child(0).rotation.z=1.02*sin(41.*time+i)
		moth.get_child(1).rotation.z=-moth.get_child(0).rotation.z
	for j in fireflies.size():
		var a=1.389*j+time*.828
		var z=-4.619+3.418*cos(j*4.7)+.33*cos(a*.616)
		var x=-9.263+.801*sin(a)
		if j>23:
			x=-7.017+2.696*sin(j*4.1)+.596*cos(a)
			z=-1.476+.386*sin(a)
		var bit=fireflies[j]
		bit.position=Vector3(x,1.336+.858*sin(j*3.13)+.37*cos(a*.823),z)
		var flicker=smoothstep(.22,.859,cos(a*2.66))*(1.-hours)
		bit.material_override.albedo_color=Color(.981,.891,.416,flicker*.89)
		bit.visible=flicker>.107
