extends RefCounted
const P=Vector3(3300.,0.,0.)
const WALK=preload("res://scripts/play/raindrops.gd")
const FOLD=Vector3(2.96,.017,-4.309)
const GRIP=Vector3(.58,.76,1.091)
const NAMES=["周远家长","赵小满家长"]
const HEIGHT=[.382,.237,.504]
var root
var parts={}
var coat
var row=[]
var spray
var paving
var clock=.0
var drops=.0
var grey=.0
var rain
var light
var faces
var ripples=[]
var drips=[]
var splash=[.0,.0,.0]
var leaves=[]

func wall(w,x,z,a,b):
	w.solid(P.x+x,1.5,z,a,3.,b)

func make(g):
	if root:return
	var w=g.room
	root=w.load_set("RainPath07")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for m in root.find_children("*","MeshInstance3D",true,false):parts[m.name]=m
	root.hide()
	w.solid(P.x,-.082,3.233,10.228,.164,6.977)
	wall(w,.0,6.434,10.162,.331)
	wall(w,.0,.326,10.162,.296)
	wall(w,1.466,1.181,1.62,.463)
	wall(w,-1.248,.9,.848,.532)
	for s in [-1.,1.]:
		wall(w,s*4.977,3.31,.4,6.99)
		wall(w,s*3.671,2.99,2.28,1.461)
		wall(w,s*2.69,.454,.603,.66)
		w.lamp(s*2.51,2.669,3.385,.889,"e1e5c1",5.824,root)
		w.lamp(s*2.696,3.92,-28.52,1.754,"ffd392",8.4,root)
		for z in [-4.203,-16.421,-25.35]:
			if s==1. and z==-4.203:continue
			leaves.append(w.lamp(s*2.599,4.254,z,1.466,"f7daa4",7.72,root))
		var msg="县\n第\n一\n中\n学" if s<0 else "考\n生\n通\n道"
		w.ink(msg,s*2.696,2.097,-28.621,.307,"412b25",0,0,root)
	w.ink("高 考 期 间    请 保 持 安 静",.0,3.443,-27.854,.344,"f3e4c5",0,0,root)
	w.ink("收 发 室",3.928,2.548,-11.573,.216,"302b27",-PI*.5,0,root)
	w.ink("赵  吴",-.003,.867,-.693,.032,"302320",.0,1.142,parts.SharedRoof).font=g.ui.press.hand
	w.ink("借   伞   登   记",-1.246,1.057,.779,.033,"383824",.084,-PI*.5,root)
	w.ink("7\n县中\n东门",2.24,2.094,-37.43,.137,"503c31",0,0,root)
	w.ink("晚 自 习\n凭 证 出 楼",2.68,2.173,.786,.109,"453932",0,0,root)
	w.ink("失 物\n招 领",1.608,.675,1.214,.061,"432c20",0,-PI*.5,root)
	var lamp=w.lamp(2.51,2.339,-11.584,1.433,"fff0ce",5.44,root)
	lamp.shadow_enabled=true
	lamp.shadow_bias=.063
	lamp.shadow_normal_bias=.61
	w.lamp(3.649,1.758,-9.766,.665,"ffba73",2.854,root)
	w.lamp(-3.63,2.217,-3.573,.635,"bfc5df",6.364,root)
	faces=w.lamp(-.149,1.945,-25.838,.443,"ffc69f",3.628,root)
	w.lamp(-1.658,2.68,-8.971,.753,"b1cadd",6.316,root)
	light=w.lamp(.19,2.123,2.48,.656,"ffe2b5",3.687,root)
	light.shadow_enabled=true
	parts.PocketBrolly.rotation.z=-.198
	parts.SharedRoof.hide()
	parts.AbsentRoof.hide()
	# Every second placard from the parents' meeting has changed names.
	for j in 5:
		for s in [-1,1]:
			var place=parts.AbsentRoof.duplicate()
			root.add_child(place)
			place.position=Vector3(s*1.966,.0,-16.68-1.987*j)
			place.rotation.y=-s*(.338+.04*j)
			place.scale=Vector3(1.156,1.559,1.156)
			var words=w.ink(NAMES[0 if s==-1 else 1],.0,.64,.096,.071,"6d282a",0,0,place)
			words.scale.y=.847
			row.append([place,words])
	paving=ShaderMaterial.new()
	paving.shader=preload("res://shaders/rain_paving.gdshader")
	parts.RainPaving.material_override=paving
	spray=ShaderMaterial.new()
	spray.shader=preload("res://shaders/yard_rain.gdshader")
	make_rain()
	for j in 3:
		var basin=parts["Pan"+str(j)]
		var hoop=TorusMesh.new()
		hoop.inner_radius=.18
		hoop.outer_radius=.193
		hoop.rings=32
		hoop.ring_segments=5
		var ring=water(basin,hoop,"c4ded5")
		ring.position.y=HEIGHT[j]-.127
		ring.hide()
		ripples.append(ring)
		var bead=SphereMesh.new()
		bead.radius=.013
		bead.height=.056
		bead.radial_segments=9
		bead.rings=4
		drips.append(water(basin,bead,"dae0cd"))

func water(parent,shape,tone):
	var piece=MeshInstance3D.new()
	piece.mesh=shape
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var finish=StandardMaterial3D.new()
	finish.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.albedo_color=Color(tone)
	piece.material_override=finish
	parent.add_child(piece)
	return piece

func make_rain():
	var rand=RandomNumberGenerator.new()
	rand.seed=27628
	var streak=QuadMesh.new()
	streak.size=Vector2(.011,.196)
	# Short sections keep culling useful as the camera advances.
	for j in 5:
		var drops_node=MultiMeshInstance3D.new()
		root.add_child(drops_node)
		drops_node.position=Vector3(.0,.0,-3.479-6.347*j)
		var mesh=MultiMesh.new()
		mesh.transform_format=MultiMesh.TRANSFORM_3D
		mesh.use_custom_data=true
		mesh.mesh=streak
		mesh.instance_count=1274
		for i in mesh.instance_count:
			var p=Vector3(rand.randf_range(-5.124,4.8),.0,rand.randf_range(-3.173,3.173))
			var basis=Basis(Vector3.BACK,-.133) if i%3 else Basis(Vector3.UP,-PI*.5).rotated(Vector3.RIGHT,.077)
			mesh.set_instance_transform(i,Transform3D(basis,p))
			mesh.set_instance_custom_data(i,Color(rand.randf(),.0,rand.randf()))
		drops_node.multimesh=mesh
		drops_node.custom_aabb=AABB(Vector3(-6.,-.37,-3.39),Vector3(12.,6.92,7.47))
		drops_node.material_override=spray
		drops_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pin(g,foyer):
	if coat:return
	make(g)
	coat=parts.PocketBrolly.duplicate()
	foyer.add_child(coat)
	coat.position=FOLD
	coat.rotation=Vector3(-.094,.118,.199)
	coat.scale=Vector3.ONE*1.047
	g.room.lamp(.07,.749,.363,.301,"f5c582",.918,coat)

func enter(g):
	make(g)
	root.show()
	parts.SharedRoof.hide()
	parts.PocketBrolly.show()
	for pair in row:pair[0].hide()
	clock=.0
	drops=.0
	grey=.0
	g.snd.air.volume_db=-29.
	g.snd.hum.volume_db=-38.
	if not g.snd.bank.has("rain"):g.snd.bank.rain=g.snd.synth("rain")
	if not is_instance_valid(rain):rain=g.snd.loop("rain",-23.)
	rain.pitch_scale=.934
	var w=g.room
	w.enamel.set_shader_parameter("breeze",1.264)
	var env=w.env
	env.fog_light_color=Color("465970")
	env.fog_sun_scatter=.014
	env.background_color=Color("445774")
	env.ambient_light_color=Color("a5b8d4")
	env.ambient_light_energy=.373
	env.fog_density=.04
	idle(g)
	tick(g,.0,.0,false)

func idle(g):
	g.girl.show()
	g.girl.stand(true)
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.following=true
	g.girl.feeling=.32
	g.girl.position=P+Vector3(1.571,.0,1.917)
	g.girl.rotation.y=-.649
	g.girl.stride=.0
	g.girl.update_contact()
	g.focusing=false
	parts.PocketBrolly.show()
	parts.SharedRoof.hide()
	g.place(P+Vector3(-.245,0.,3.967),P+Vector3(.519,1.202,.72))

func leave(g):
	if not root or not root.visible:return
	if is_instance_valid(rain):rain.queue_free()
	root.hide()
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.lens.set_shader_parameter("cold",.0)
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.girl.stride=.0
	g.girl.speaking=false
	g.focusing=false

func tick(g,dt,d,playing):
	clock+=dt
	grey=smoothstep(11.7,16.476,d)*(1.-smoothstep(21.558,25.72,d))
	drops+=dt*(1.-grey*1.82)
	spray.set_shader_parameter("travel",drops)
	paving.set_shader_parameter("seconds",clock)
	paving.set_shader_parameter("nightmare",grey)
	g.ui.lens.set_shader_parameter("cold",.137+grey*.504)
	g.ui.lens.set_shader_parameter("fright",.114*grey)
	g.room.env.fog_density=.029+grey*.045
	g.room.env.fog_light_color=Color("465974").lerp(Color("364964"),grey)
	g.room.env.ambient_light_energy=.336-grey*.109
	paving.set_shader_parameter("feet",Vector2(g.girl.position.x-P.x,g.girl.position.z))
	for item in leaves:item.light_energy=1.627-grey*.915
	var brolly=parts.SharedRoof
	var shelter=brolly.position+brolly.basis.y
	spray.set_shader_parameter("canopy",Vector2(shelter.x,shelter.z) if playing else Vector2(-100.,-100.))
	var sig=1. if playing and WALK.cover(d) else .0
	rain.volume_db=move_toward(rain.volume_db,(-25. if d==.0 else -19.)-grey*5.-sig*5.,dt*9.)
	rain.pitch_scale=1.-.156*grey
	for i in row.size():
		var place=row[i][0]
		var t=smoothstep(11.01+i*.47,13.45+i*.417,d)*(1.-smoothstep(23.477,25.942,d))
		place.visible=t>.018
		place.position.y=-2.144*(1.-t)
		place.rotation.z=.048*sin(clock*1.117+.116*i)
	for i in 3:
		var h=HEIGHT[i]-.134
		var f=fmod(.454*i+clock*(1.32-.239*i),1.)
		drips[i].position.y=lerpf(2.07-.091*i,h,f*f)
		splash[i]=maxf(.0,splash[i]-dt)
		var wide=1.-splash[i]/.449 if splash[i]>.0 else f*2.13
		ripples[i].visible=wide<1.
		if ripples[i].visible:
			var scale_x=maxf(.04,wide*(1.517 if i==1 else 1.))
			ripples[i].scale=Vector3(scale_x,.37 if splash[i]==.0 else 2.14,scale_x)

func hit(i):
	splash[i]=.449

func under(g,x,d,angle,by_her):
	var roof=parts.SharedRoof
	roof.position=Vector3(.428 if not by_her else x-.131,1.108,-d-.223)
	roof.rotation=Vector3(-.051,.0,asin(clampf((angle-roof.position.x)*-1.,-.525,.565)))
	roof.show()
	parts.PocketBrolly.hide()
	var c=g.girl
	c.following=false
	c.position=P+Vector3(x,.0,-d-.798)
	c.rotation.y=PI-.079*sin(d*1.75)+.537*smoothstep(10.336,13.379,d)*(1.-smoothstep(14.,15.95,d))
	c.steps=d*5.471
	c.update_contact()
