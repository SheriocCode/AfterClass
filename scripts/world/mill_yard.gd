extends RefCounted
# This yard and the north lane share the same sun and ground plane. The
# hinges face down the lane. They fold away from the viewer into the yard.
const ORIGIN=Vector3(1710.,0.,0.)
const GATE=Vector3(2.402,1.183,-7.341)
const WATER=Vector3(5.716,.574,-10.482)
const HANDLE=Vector3(9.577,1.093,-7.41)
const NEST=Vector3(4.407,.658,-4.528)
const REST=Vector3(5.219,.0,-5.497)
const GRAIN=Vector3(5.513,.0,-6.126)
const PLACES=[Vector3(5.368,0,-5.68),Vector3(4.822,0,-5.577),Vector3(4.292,0,-5.907),Vector3(4.914,0,-6.074)]
const BLOCKS=[
	[6.974,-3.568,8.953,.268],[6.974,-12.824,8.953,.311],
	[11.338,-8.279,.227,9.331],[9.646,-7.402,1.011,2.898],
	[8.76,-9.861,.169,.171],[8.76,-5.289,.169,.17],
	[9.529,-4.138,2.717,.516],[9.219,-11.783,3.63,.407],
	[7.453,-11.779,.141,1.11],[10.972,-11.764,.174,1.132],
	[5.659,-11.852,1.876,1.412],[5.716,-10.468,.866,.69],
	[3.386,-11.259,1.285,2.468],[4.974,-4.019,3.922,1.106],
	[3.137,-4.744,.19,1.1],[6.843,-4.744,.19,1.1],[6.776,-5.994,.316,.31],
	[2.961,-8.347,1.177,.173],[2.961,-6.339,1.177,.173]]
var parts={}
var root
var gate
var open=.0
var requested=false
var fed=.0
var hen
var chick
var neck
var feet=[]
var pivot
var stride=.0
var last_step=-1
var surface

static func inside(world):
	var p=world-ORIGIN
	return p.x>2.621 and p.x<11.524 and p.z< -3.493 and p.z> -12.915

func build(g,v):
	if root:return
	var w=g.room
	root=w.load_set("MillYard08")
	v.root.add_child(root)
	for a in BLOCKS:v.wall(w,a[0],a[1],a[2],a[3])
	gate=v.wall(w,GATE.x,GATE.z,.184,2.044)
	for part in root.find_children("*","MeshInstance3D",true,false):
		parts[part.name]=part
		part.visibility_range_end=24.5
	hen=w.pivot(REST,root)
	chick=parts.Pullet
	neck=parts.Crown
	for id in ["WheatHen","Crown","FootL","FootR"]:
		var p=parts[id]
		var original=p.position
		p.reparent(hen,false)
		p.position=original-REST
		if id.begins_with("Foot"):feet.append(p)
	pivot=neck.position
	for i in 3:
		var sign=w.ink(["楼下","远家","东屋"][i],8.264+i*.939,1.711,-11.747,.067,"e4cca0",.0,.0,root)
		sign.font=g.ui.press.hand
		sign.rotation.z=sin(4.*i)*.071
	w.ink("北  巷",2.208,1.854,GATE.z+1.553,.061,"ded9bb",-PI*.5,.0,root)
	w.ink("13",2.208,1.751,GATE.z+1.553,.105,"eee4cd",-PI*.5,.0,root)
	w.ink("用完记得擦面案",11.273,1.901,-7.397,.12,"56392c",-PI*.5,.0,root).font=g.ui.press.hand
	for j in 2:
		var pair=["门迎春夏秋冬福","户纳东西南北财"][j]
		for k in 7:
			var label=w.ink(pair[k],2.229,1.798-.208*k,GATE.z+1.143*(1 if j==0 else -1),.16,"412923",-PI*.5,.0,root)
			label.font=g.ui.press.hand
			label.rotation.z=.057*sin(2.671*k)
	surface=ShaderMaterial.new()
	surface.shader=preload("res://shaders/porcelain_basin.gdshader")
	surface.set_shader_parameter("grain",w.grain_map)
	parts.WellWater.material_override=surface
	parts.WellWater.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.lamp(9.983,2.154,-7.332,.55,"f5c375",3.363,root)
	w.lamp(5.981,1.675,-10.279,.11,"cee0d2",1.638,root)

func hinge(t):
	open=t
	var a=smoothstep(.0,1.,t)*PI*.5
	parts.RedLeafN.rotation.y=a
	parts.RedLeafS.rotation.y=-a
	gate.set_deferred("disabled",t>.714)

func reset(g):
	requested=g.read.has("wrong_address")
	hinge(1. if requested else .0)
	hen.position=REST
	chick.position=REST+Vector3(-.261,0,-.145)
	hen.rotation.y=PI
	fed=.0
	stride=.0
	last_step=-1
	rest(g.read)

func turn(angle,stage,hang):
	parts.WoodenCrank.rotation.z=angle
	parts.DoughSheet.visible=stage<3
	parts.DoughSheet.scale.y=maxf(.025,1.-hang)
	parts.Silk.visible=stage<3
	parts.Silk.scale.y=.085+.915*hang
	for i in 3:parts["Sheaf"+str(i)].visible=i<stage

func rest(r):
	turn(-.584,int(r.get("mill_sets",0)),.147)
	parts.SlottedSpoon.position=WATER+Vector3(.124,.005,-.042)
	parts.SlottedSpoon.rotation.y=.0
	parts.SlottedSpoon.visible=true
	parts.GlassShrimp.visible=false
	parts.Rings.visible=false

func step_towards(p,at,dt,rate):
	var to=at-p.position
	var speed=minf(1.,to.length()*6.)
	if speed>.082:
		p.rotation.y=lerp_angle(p.rotation.y,atan2(to.x,to.z),1.-exp(-9.4*dt))
		p.position=p.position.move_toward(at,rate*dt*speed)
	return speed

func poultry(g,t,dt):
	fed=maxf(.0,fed-dt)
	var food=fed>.0
	parts.Handful.visible=food
	if food:parts.Handful.scale=Vector3.ONE*clampf(fed*.527,.015,1.)
	var spot=GRAIN if food else PLACES[int(t*.188)%4]
	var speed=step_towards(hen,spot,dt,.544 if food else .332)
	var walk=step_towards(chick,hen.position+Vector3(-.268,.0,.241),dt,.491)
	stride+=dt*speed*13.74
	for j in 2:
		feet[j].position.y=.051*maxf(.0,cos(stride+PI*j))*speed
		feet[j].position.z=.062*sin(stride+PI*j)*speed
	var bob=pow(maxf(.0,sin(t*(8.527 if food else 3.811))),3.)*(1.-speed)
	neck.rotation.x=.143+bob*1.437
	neck.position=pivot+Vector3(.009*cos(t*1.8),-.189*bob+.016*cos(stride*2.),.034*bob)
	parts.WheatHen.rotation.x=.237*bob
	parts.WheatHen.position.y=absf(sin(stride))*.018*speed
	parts.Pullet.rotation.x=sin(t*12.005)*walk*.083+.51*bob
	if food and bob>.837 and last_step!=int(t*1.355):
		last_step=int(t*1.355)
		g.snd.fx("peck",-18.,.933+.08*sin(t),hen.global_position)
		if last_step%5==2:g.snd.fx("peep",-19.,1.059+.084*cos(t),parts.Pullet.global_position)

func tick(g,t,dt):
	var day=not g.late_summer.land.active
	if requested and day and open<1.:hinge(minf(1.,open+dt*1.374))
	elif not day and open>.0:hinge(.0)
	if not day or absf(g.player.position.z-GATE.z)>14.4:return
	if open>.0 and g.player.position.x>ORIGIN.x+1.4:
		surface.set_shader_parameter("seconds",t)
		surface.set_shader_parameter("evening",g.north.land.dusk)
		var hand=parts.SlottedSpoon.position-WATER
		surface.set_shader_parameter("hand",Vector2(hand.x,hand.z))
	poultry(g,t,dt)
