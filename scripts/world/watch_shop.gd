extends RefCounted
const Beat=preload("res://scripts/play/pendulum.gd")
const HERE=Vector3(3400.,0.,0.)
const DECK=Vector3(.071,1.329,-1.043)
const DIAL=Vector3(.303,1.531,-1.024)
const CENTRE=Vector3(.0,1.324,-1.052)
const START=Vector3(.829,.0,1.948)
const DUST=Color(.956,.788,.467,.193)
var node
var parts={}
var flicker
var elapsed=.0
var arm=.0
var hinges=[]
var plate
var wall_shadow
var same=false

func label(g,word,v,h,c,ay=.0,hand=false):
	var t=g.room.ink(word,v.x,v.y,v.z,h,c,ay,.0,node)
	if hand:t.font=g.ui.press.hand
	return t

func build(g):
	if node:return
	node=g.room.load_set("Watchmaker07")
	g.add_child(node)
	node.position=HERE
	node.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in node.find_children("*","MeshInstance3D",true,false):
		parts[String(part.name)]=part
		if part.name.begins_with("Hinge"):hinges.append(part)
	var w=g.room
	w.solid(HERE.x,-.08,.0,6.5,.16,6.12)
	for f in [[.0,-1.108,3.139,1.173],[.0,-2.712,6.57,.394],[.0,2.931,6.57,.392],
		[3.149,.0,.32,6.29],[-3.149,.0,.322,6.29],[-2.796,-.134,.691,3.857],
		[2.695,-1.139,.773,.825],[-.654,2.606,5.07,.525]]:
		w.solid(HERE.x+f[0],.704,f[1],f[2],1.482,f[3])
	# The facing shop, the school tag and the class date are kept in local
	# coordinates, so they survive the number of other rooms in the world.
	label(g,"旧  菜  站      小  饭  桌",Vector3(3.41,3.053,11.44),.328,"8a3222",PI)
	label(g,"代   修    钟   表",Vector3(-.607,2.403,2.602),.118,"cba45f",PI)
	label(g,"开    饭",Vector3(1.182,1.153,-1.353),.042,"794325",.0,true)
	label(g,"县 中   机 房",Vector3(2.328,1.458,-2.547),.019,"652622")
	for side in [-1,1]:
		preload("res://scripts/world/clock_type.gd").mark(g,node,DIAL*Vector3(side,1.,1.))
	for i in 3:
		label(g,["早","正","迟"][i],DIAL+Vector3((i-1)*.222,.229 if i==1 else .042,-.009),.022,"e9c779",.0,true)
	label(g,"校   时",Vector3(-.303,.971,-1.249),.036,"c39557",.0,true)
	plate=label(g,"等  取",Vector3(.303,.971,-1.249),.036,"c39557",.0,true)
	wall_shadow=w.sun.duplicate()
	node.add_child(wall_shadow)
	wall_shadow.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	wall_shadow.light_color=Color("ffe1ac")
	wall_shadow.light_energy=.896
	wall_shadow.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	wall_shadow.directional_shadow_max_distance=7.45
	wall_shadow.shadow_normal_bias=.242
	wall_shadow.shadow_bias=.025
	wall_shadow.look_at(wall_shadow.global_position+Vector3(-.433,-.526,-.967),Vector3.UP)
	flicker=w.lamp(-.547,1.685,-.587,.481,"ffda83",2.334,node)
	w.lamp(1.644,2.463,.572,.437,"ede7ce",3.317,node)
	w.lamp(-2.421,2.071,.472,.242,"ffe6b4",2.626,node)
	w.lamp(.48,2.407,2.24,.473,"efffdb",3.347,node)
	var dust=CPUParticles3D.new()
	dust.amount=105
	dust.lifetime=7.3
	dust.preprocess=7.
	dust.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents=Vector3(2.357,1.296,1.514)
	dust.direction=Vector3(.467,.147,.853)
	dust.spread=36.
	dust.gravity=Vector3(.0,-.004,.0)
	dust.initial_velocity_min=.031
	dust.initial_velocity_max=.126
	dust.mesh=QuadMesh.new()
	dust.mesh.size=Vector2(.005,.005)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color=DUST
	dust.mesh.material=m
	node.add_child(dust)
	dust.position=Vector3(-.342,1.648,.194)
	node.hide()

func enter(g):
	build(g)
	elapsed=0.
	node.show()
	arm=.0
	sync_wall(g,false)
	var show=preload("res://scripts/play/two_doors.gd").screen(g.read)
	parts.Washing.visible=show=="windows"
	parts.Notes.visible=show in ["private",""]
	parts.Drawing.visible=show=="pair"
	parts.SchoolRed.rotation.z=-PI/2.
	parts.Alarm.rotation.z=-PI*.27
	for piece in [parts.Clock,parts.RegHour]:piece.rotation.z=-700.*TAU/720.
	parts.Minute.rotation.z=-40.*TAU/60.
	parts.RegMinute.rotation.z=-40.*TAU/60.
	plate.text="等  取"
	var env=g.room.env
	env.fog_light_color=Color("a3967b")
	env.fog_density=.013
	env.background_color=Color("c1cdbf")
	env.ambient_light_color=Color("b8caba")
	env.ambient_light_energy=.373
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.lens.set_shader_parameter("cold",.0)
	g.room.enamel.set_shader_parameter("breeze",.421)
	tick(.0)
	set_pair(.0,Beat.MIDDLE,0)

func set_pair(t,left,right):
	for i in 2:
		var pin=parts.Stick if i else parts.Leader
		var bob=parts.Weight if i else parts.Master
		var slot=right if i else left
		var angle=Beat.sweep(t,slot)
		pin.rotation.z=angle
		bob.position=pin.position+Vector3(sin(angle)*Beat.length_m(slot),-cos(angle)*Beat.length_m(slot),.021)
		bob.rotation.z=angle
		var id="Right" if i else "Left"
		var n=Beat.passed(t,slot)
		parts[id+"Gear"].rotation.z=-n*PI/20.-.013*sin(angle)
		parts[id+"Flier"].rotation.z=(n+1)*PI/12.
		parts[id+"Barrel"].rotation.z=-n*PI/17.

func ring_at(minutes):
	parts.Alarm.rotation.z=-minutes*TAU/60.

func sync_wall(g,on):
	same=on
	parts.Owners.visible=not on
	parts.AllDue.visible=on
	g.ui.lens.set_shader_parameter("fright",.52 if on else .0)
	g.ui.lens.set_shader_parameter("cold",.64 if on else .0)
	wall_shadow.light_energy=.213 if on else 1.067
	g.room.env.ambient_light_color=Color("7899a6" if on else "b8caba")
	g.room.env.ambient_light_energy=.306 if on else .411
	if not on:
		arm=.0
		parts.SchoolRed.rotation.z=-PI*.5

func tick(dt):
	elapsed+=dt
	for i in hinges.size():
		hinges[i].rotation.z=.233*sin(elapsed*5.02) if same else .235*sin(i*1.731+elapsed*(4.147+.353*sin(i*.67)))
	flicker.light_energy=.065 if same else .456+.012*cos(elapsed*2.468)
	parts.Stop.rotation.z=-floorf(elapsed)*TAU/60.
	if arm>0.:
		arm=maxf(.0,arm-dt)
		parts.SchoolRed.rotation.z=-PI*.5+.057*sin(elapsed*21.)*arm

func leave(g):
	node.hide()
	g.room.enamel.set_shader_parameter("breeze",.0)
