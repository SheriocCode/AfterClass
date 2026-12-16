extends RefCounted
# From behind the cloth. The two women share a single pair of wellies.
# Feet keep their contact point until the other sole has touched down.
const P=Vector3(5050.,0.,0.)
const LEFT=[-.17,.013,.198]
const GAP=.392
const COUNT=7
const END=[-1.072,-1.29,-.946]
const PAN=Vector3(.752,.116,-1.035)
var root
var parts={}
var rain
var active=false
var before=[]
var streaks
var drop
var rings=[]
var marks=[]
var nudge=.0
var landings=0

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Tassels08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	var blue=w.lamp(-.136,1.17,-3.87,2.57,"b7ddea",5.48,root)
	blue.shadow_enabled=true
	blue.shadow_bias=.046
	blue.shadow_normal_bias=.32
	w.lamp(.991,1.01,-.822,.53,"f5c592",3.067,root)
	w.lamp(-.371,.53,.372,.15,"ffdc9a",1.736,root)
	for i in 4:
		var shadow=MeshInstance3D.new()
		var plane=PlaneMesh.new()
		plane.size=Vector2(.172,.324)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/sole.gdshader")
		shadow.mesh=plane
		shadow.material_override=mat
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(shadow)
		marks.append(shadow)
	if not g.snd.bank.has("rain"):g.snd.bank.rain=g.snd.synth("rain")
	rain=AudioStreamPlayer.new()
	root.add_child(rain)
	rain.stream=g.snd.bank.rain
	rain.volume_db=-21.
	rain.pitch_scale=.953
	make_drops()

func make_drops():
	var rng=RandomNumberGenerator.new()
	rng.seed=306
	var wire=BoxMesh.new()
	wire.size=Vector3(.003,.129,.003)
	var water=StandardMaterial3D.new()
	water.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	water.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	water.albedo_color=Color(.749,.823,.836,.46)
	wire.material=water
	streaks=MultiMesh.new()
	streaks.transform_format=MultiMesh.TRANSFORM_3D
	streaks.mesh=wire
	streaks.instance_count=252
	for j in streaks.instance_count:
		streaks.set_instance_transform(j,Transform3D(Basis(Vector3.BACK,.069),Vector3(rng.randf_range(-1.47,1.47),rng.randf_range(-.02,2.7),rng.randf_range(-5.62,-3.679))))
	var node=MultiMeshInstance3D.new()
	root.add_child(node)
	node.multimesh=streaks
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sphere=SphereMesh.new()
	sphere.radius=.004
	sphere.height=.032
	sphere.radial_segments=7
	sphere.rings=5
	sphere.material=water
	drop=MeshInstance3D.new()
	drop.mesh=sphere
	root.add_child(drop)
	for j in 2:
		var ring=MeshInstance3D.new()
		root.add_child(ring)
		var hoop=TorusMesh.new()
		hoop.outer_radius=.067
		hoop.inner_radius=.063
		hoop.rings=22
		hoop.ring_segments=5
		hoop.material=water
		ring.mesh=hoop
		ring.position=PAN-Vector3.UP*.034
		rings.append(ring)

func enter(g):
	before=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.snd.air.volume_db,g.room.env.ambient_light_energy,g.room.env.ambient_light_color]
	build(g)
	active=true
	nudge=.0
	root.show()
	g.town.lane.root.hide()
	g.girl.hide()
	g.room.env.ambient_light_energy=.384
	g.room.env.ambient_light_color=Color("a4b9c9")
	g.snd.air.volume_db=-44.
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	if not g.snd.silent:rain.play()
	visitor(0)
	move(g,0,.0,.0,.0,.0)

func leave(g):
	if not active:return
	active=false
	rain.stop()
	root.hide()
	g.town.lane.root.show()
	g.player.transform=before[0]
	g.eye.transform=before[1]
	g.eye.fov=before[2]
	g.girl.visible=before[3]
	g.snd.air.volume_db=before[4]
	g.room.env.ambient_light_energy=before[5]
	g.room.env.ambient_light_color=before[6]
	g.focusing=false
	g.town.delay=4.7
	before.clear()

func visitor(i):
	for k in 3:
		for j in 2:
			parts["Shoe%d%d"%[k,j]].visible=k<=i
			parts["Leg%d%d"%[k,j]].visible=k<=i
		parts["Coat%d"%k].visible=k<=i
	marks[2].visible=i==2
	marks[3].visible=i==2
	landings=0

func weather(g,time,dt):
	for j in streaks.instance_count:
		var xf=streaks.get_instance_transform(j)
		xf.origin.y=wrapf(xf.origin.y-dt*(3.73+.428*(j%5)),-.047,2.7)
		streaks.set_instance_transform(j,xf)
	var flow=fmod(time+.81,2.666)
	drop.visible=flow<.557
	drop.position=PAN+Vector3.UP*(1.516-flow*flow*4.88)
	for j in 2:
		var scale=flow-.552-.115*j
		rings[j].visible=scale>.0 and scale<.71
		if rings[j].visible:rings[j].scale=Vector3(1.,.55,1.)*(.126+2.7*scale)
	if flow>=.558 and flow-dt<.558:g.snd.fx("tin",-28.,1.718,P+PAN)

func step_aside(i,t):
	# First the pail goes past the bench. The two matching boots are
	# neighbours only after the last arrival, with the cloth shoes outside.
	if i==0:return
	for prior in i:
		var j0=Vector3(LEFT[prior],.0,END[prior])
		var end=Vector3(-1.149,.0,-.274) if prior==0 else Vector3(-.243,.0,-1.075)
		var num=5 if prior==0 else 2
		var taken=clampf((t-.07)/.281,.0,float(num)) if prior==i-1 else float(num)
		var k=floori(taken)
		var f=taken-k
		var centre=Vector3.ZERO
		for j in 2:
			var sign=j*2.-1.
			var step=k if k%2!=j else k-1
			var moved=f if k%2==j and k<num else .0
			var progress=lerpf(clampi(step,0,num-1),mini(step+2,num-1),smoothstep(.0,1.,moved))/float(num-1)
			var a=-.919*sin(sqrt(progress)*PI*.73) if not prior else .149*progress
			var p=j0.lerp(end,progress)+Vector3(.112*sign,.078*sin(moved*PI)+.001,-sign*.054).rotated(Vector3.UP,a)
			var shoe=parts["Shoe%d%d"%[prior,j]]
			var leg=parts["Leg%d%d"%[prior,j]]
			shoe.position=p
			shoe.rotation=Vector3(.099*sin(PI*moved),a+sign*.151,.0)
			leg.position=p
			leg.rotation=Vector3(.054,a,sign*.064)
			centre+=p*.5
		parts["Coat%d"%prior].position=centre
		if not prior:
			var lift=smoothstep(.055,.337,t) if i==1 else 1.
			parts.SoyPail.position=centre+Vector3(.362*(1.-lift),.135*lift,-.011+.287*lift)
			parts.PailHand.position=parts.SoyPail.position
		if prior==1:
			pair_shadow(0,parts.Shoe10)
			pair_shadow(1,parts.Shoe11)

func pair_shadow(j,shoe):
	var m=marks[j+2]
	m.position=Vector3(shoe.position.x,.0036,shoe.position.z+.036)
	m.rotation.y=shoe.rotation.y

func pose(g,i,elapsed):
	var stride=clampf((elapsed-.41)/GAP,.0,float(COUNT))
	var stride_i=floori(stride)
	if stride_i>landings:
		landings=stride_i
		var boot=i==0 or (i==1)==(landings%2==0)
		if boot:g.snd.fx("paddle",-21.4,.81+.036*(landings%3))
		g.snd.fx("step",-19. if boot else -17.,.677 if boot else 1.081)
	var between=stride-stride_i
	var shift=Vector3.ZERO
	for j in 2:
		var s=2.*j-1.
		var swing=stride_i%2==j and stride_i<COUNT
		var foot=stride_i-1 if stride_i%2==j else stride_i
		var rest=clampi(foot,0,COUNT-1)
		var next=clampi(foot+2,0,COUNT-1)
		var f=lerpf(float(rest),float(next),smoothstep(.0,1.,between) if swing else .0)/(COUNT-1)
		var lift=sin(PI*between) if swing else .0
		var a=lerpf(-3.731,END[i],f)
		var x=lerpf(-.04,LEFT[i],f)+s*(.092+.02*smoothstep(.76,1.,f))
		var toe=Vector3(x,.098*lift+.001,a-s*.054)
		var shoe=parts["Shoe%d%d"%[i,j]]
		var leg=parts["Leg%d%d"%[i,j]]
		shoe.position=toe
		shoe.rotation=Vector3(.227*sin(TAU*between)*lift,.151*s,.0)
		marks[j].position=Vector3(x,.0036,toe.z+.036)
		marks[j].rotation.y=shoe.rotation.y
		marks[j].scale=Vector3.ONE*(1.-.42*lift)
		leg.position=toe
		leg.rotation.x=clampf((lerpf(-3.731,END[i],stride/COUNT)-toe.z)*1.13,-.397,.397)
		shift+=toe*.5
	parts["Coat%d"%i].position=shift
	if i==0:
		var lower=smoothstep(2.946,3.24,elapsed)
		parts.SoyPail.position=shift+Vector3(.362,(.141+.026*cos(stride*PI))*(1.-lower),-.011+.066*(1.-lower)*sin(stride*PI))
		parts.PailHand.position=parts.SoyPail.position
	else:step_aside(i,elapsed)

func move(g,i,t,time,dx,dt):
	weather(g,time,dt)
	pose(g,i,t)
	var glimpse=.0
	if g.bob:glimpse=.0046*sin(1.67*time)
	var eye=Vector3(dx*.219,.206+glimpse,.801)
	var at=Vector3(dx*.468+.017,.264,-2.65)
	g.hold_view(P+eye-Vector3.UP*1.58,P+at,38.)
	nudge=move_toward(nudge,.0,dt*2.)
	for k in 3:
		for j in 4:
			var knot=parts["Knot%d%d"%[k,j]]
			knot.rotation.z=.079*sin(time*2.71+j*.363-2.13*k)+nudge*sin(time*14.+.13*j)*.51
