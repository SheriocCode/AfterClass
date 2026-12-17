extends RefCounted
# The younger boy sees the same crate below eye level. Keep this little
# set above the village, inside its summer sky, out of the walking mesh.
const P=Vector3(1710.,68.,0.)
const BASKET=Vector3(-.43,.0,.139)
const START=Vector3(.162,1.029,2.238)
const LOOK=Vector3(-.014,.346,-.047)
const HAND=Vector3(-.246,.557,.542)
const TURN=Vector3(1.16,.968,2.99)
const GAP=Vector3(.824,1.211,3.041)
const BOX=Vector3(1.012,.011,-.635)
const LID=Vector3(.158,.101,.166)
const PAW=Vector3(-.027,.102,.237)

var root
var bird
var body
var box
var cloth
var light
var shell
var m={}
var clock=.0
var before=[]
var resting
var pivot
var bill
var claws=[]
var grain
var shade
var egg_shade
var thumb
var glare

func pin(what,where,at):
	var item=m[what]
	item.reparent(where,false)
	item.position=at
	return item

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("OldStable08")
	g.add_child(root)
	root.position=P
	for part in root.find_children("*","MeshInstance3D",true,false):m[part.name]=part
	grain=m.Rice
	bird=w.pivot(BASKET,root)
	body=pin("Chestnut",bird,Vector3.ZERO)
	pin("Sickles",body,Vector3(.0,.25,-.144))
	pivot=w.pivot(Vector3(.0,.278,.096),body)
	pin("Hackle",pivot,Vector3.ZERO)
	bill=pin("Comb",pivot,Vector3(.0,.188,.081))
	for k in 2:claws.append(pin(["ClawLeft","ClawRight"][k],bird,Vector3.ZERO))
	box=w.pivot(BOX,root)
	box.rotation.y=-.165
	cloth=pin("BlueQuilt",box,Vector3(0.,.078,.002))
	pin("Curled",cloth,Vector3(.015,.166,-.065))
	pin("Paws",cloth,Vector3.UP*.049)
	pin("Snout",cloth,Vector3(-.147,.192,.123))
	pin("Eyes",m.Snout,Vector3.ZERO)
	pin("Lashes",m.Snout,Vector3.ZERO)
	pin("Bridge",cloth,Vector3.ZERO)
	thumb=pin("Thumb",m.Palm,Vector3.ZERO)
	shade=under(w,bird,.623,.695)
	egg_shade=under(w,cloth,.128,.091)
	under(w,root,1.198,1.047).position=BASKET+Vector3.UP*.006
	under(w,root,1.411,1.324).position=BOX
	under(w,cloth,.723,.596).position=Vector3(.0,.067,-.01)
	pin("NearEar",m.Snout,Vector3(-.072,.047,.006))
	pin("FarEar",m.Snout,Vector3(.072,.047,.006))
	resting=m.LittleSun.transform
	shell=ShaderMaterial.new()
	shell.shader=preload("res://shaders/against_sun.gdshader")
	m.LittleSun.material_override=shell
	light=w.sun.duplicate()
	root.add_child(light)
	light.look_at(P+Vector3(-1.,-.534,-.644),Vector3.UP)
	light.directional_shadow_max_distance=7.4
	light.shadow_normal_bias=1.16
	light.shadow_bias=.061
	light.light_color=Color("ffdfac")
	light.light_energy=1.197
	light.show()
	# Soft, short bounce from the low opening. It reaches the corner
	# of the box even with directional shadows disabled.
	var amber=OmniLight3D.new()
	root.add_child(amber)
	amber.position=Vector3(.514,1.287,.865)
	amber.light_color=Color("ffdeac")
	amber.light_energy=.461
	amber.omni_range=3.472
	amber.omni_attenuation=1.147
	glare=MeshInstance3D.new()
	glare.mesh=QuadMesh.new()
	glare.mesh.size=Vector2(3.718,3.718)
	glare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sunspot=ShaderMaterial.new()
	sunspot.shader=preload("res://shaders/between_boards.gdshader")
	glare.material_override=sunspot
	root.add_child(glare)
	glare.position=HAND+(GAP-HAND)*2.31
	glare.look_at(P+HAND,Vector3.UP)
	root.hide()

func under(w,parent,width,depth):
	var n=MeshInstance3D.new()
	n.mesh=PlaneMesh.new()
	n.mesh.size=Vector2(width,depth)
	n.material_override=w.shadow_mat
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

func camera(g,at,look,fov):
	g.hold_view(P+at-Vector3.UP*1.58,P+look,fov)

func enter(g):
	build(g)
	var street=g.north.land
	before=[g.player.transform,g.eye.transform,g.eye.fov,g.eye.near,g.focusing,g.girl.visible,street.sun.visible,g.room.env.ambient_light_energy]
	clock=.0
	root.show()
	g.girl.hide()
	street.sun.hide()
	g.eye.near=.019
	g.room.env.ambient_light_energy=.359
	m.Palm.hide()
	glare.hide()
	egg_shade.hide()
	grain.hide()
	bird.position=BASKET
	bird.rotation.y=.67
	m.LittleSun.transform=resting
	m.LittleSun.show()
	shell.set_shader_parameter("lit",.0)
	camera(g,START,LOOK,43.)
	breathe(.0,.0)
	strut(.0,.0,.0)

func leave(g):
	root.hide()
	g.player.transform=before[0]
	g.eye.transform=before[1]
	g.eye.fov=before[2]
	g.eye.near=before[3]
	g.focusing=before[4]
	g.girl.visible=before[5]
	g.north.land.sun.visible=before[6]
	g.room.env.ambient_light_energy=before[7]
	before.clear()

func breathe(dt,waking):
	clock+=dt
	var snore=sin(clock*2.192)
	m.Curled.scale.y=1.+snore*.039
	m.Snout.position.y=.192+.006*snore+waking*.048
	m.Snout.rotation=Vector3(-.066+waking*.284,-.016+waking*.611,-.136+.009*snore)
	m.Eyes.visible=waking>.33 and absf(sin(clock*2.63))>.096
	m.Lashes.visible=not m.Eyes.visible
	m.NearEar.rotation.z=-.22+.014*snore-waking*.416+.17*pow(maxf(.0,sin(clock*2.16)),25.)
	m.FarEar.rotation.z=.17-.329*waking

func strut(peck,walk,stride):
	var pos=bird.position
	var nest=1.-smoothstep(.013,.392,Vector2(pos.x-BASKET.x,pos.z-BASKET.z).length())
	var lift=.101*nest
	shade.position=Vector3(.0,lift+.004,.0)
	var crouch=nest*.039
	var sway=sin(stride)
	for j in 2:
		var side=2.*j-1.
		claws[j].position=Vector3(side*.069,lift+.033*maxf(.0,cos(stride)*side)*walk,.063*walk*side*sway)
	body.position=Vector3(.0,lift-crouch-.042*peck+.004*sin(clock*3.)+.013*absf(sway)*walk,.0)
	body.rotation=Vector3(.301*peck-.016*cos(clock*3.32),0.,.039*walk*sway)
	m.Sickles.rotation.x=.037*sin(clock*2.07)+peck*.098
	pivot.rotation.x=peck*1.161-.096+.09*sin(clock*2.114)*(1.-peck)
	bill.rotation.x=-.196*peck+.051*sin(clock*3.226)
	bill.rotation.y=(.337*sin(clock*2.373)+.45*pow(maxf(.0,sin(clock*1.469)),8.))*(1.-peck)
	bill.rotation.z=.122*sin(clock*1.59)*(1.-peck)

func over(g,point):
	return g.eye.unproject_position(P+point)

func illumine(g,uv,angle,shine):
	var screen=g.ui.size
	var egg=m.LittleSun
	shell.set_shader_parameter("lit",shine)
	egg.global_position=g.eye.project_position(uv*screen,.247)
	glare.show()
	m.Palm.show()
	m.Palm.global_transform=Transform3D(g.eye.global_basis,egg.global_position)
	thumb.rotation.z=.052*sin(angle*2.)
	egg.global_basis=g.eye.global_basis*Basis.from_euler(Vector3(-.269,angle,.243))
	return g.eye.unproject_position(egg.global_position)

func location(right):
	return cloth.to_global(LID if right else PAW)-P

func bedside(g):
	glare.hide()
	m.Palm.hide()
	egg_shade.show()
	camera(g,BOX+Vector3(-.23,.473,1.032),BOX+Vector3(0.,.251,.189),38.)
