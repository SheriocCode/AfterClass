extends RefCounted
# Separate childhood geometry. The camera follows the ramp, but desktop
# hit tests and sound positions use the same heights as the meshes.
const Sound=preload("res://scripts/audio/stubble.gd")
const Bells=preload("res://scripts/audio/fair_sounds.gd")
const P=Vector3(4420.,0.,.0)
const EYE=1.094
const POLE=Vector3(3.194,1.339,4.776)
const TIN=Vector3(2.143,2.763,-15.853)
const SHADE=Vector3(2.243,2.709,-16.407)
const TREE=Vector3(3.83,2.7,-17.067)
const BRONZE=Vector3(-2.16,2.7,-17.854)
const SUN=Vector3(.645,-1.,-.477)
var root
var parts={}
# The pocket sketch can open before this set has been visited.
var boulders:Array[AABB]=[]
var lights=[]
var paper=[]
var streams=[]
var specks=[]
var mounts=[]
var grain=[]
var sun
var shine
var running=false
var t=.0
var saved=[]
var bell=.0
var rng=RandomNumberGenerator.new()
var skirt
var held=false

static func height(z):
	return clampf((-2.-z)*.27,.0,2.7)

func disc(at,diameter,colour,sharp=.28):
	var b=MeshInstance3D.new()
	b.mesh=PlaneMesh.new()
	b.mesh.size=Vector2.ONE
	b.position=at
	b.scale=Vector3(diameter,1.,diameter*.847)
	var m=ShaderMaterial.new()
	m.shader=preload("res://shaders/chinks.gdshader")
	m.set_shader_parameter("light",colour)
	m.set_shader_parameter("sharpness",sharp)
	m.set_shader_parameter("angle",rng.randf_range(.0,6.28))
	b.material_override=m
	b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(b)
	return b

func prop(w,at,sz,c):
	var a=w.oval(at.x,at.y,at.z,1.,1.,1.,"e8e1c9",root)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=c
	a.material_override=mat
	a.scale=sz
	a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return a

func wall(w,x,z,width,depth):
	w.solid(P.x+x,height(z)+.413,z,width,4.142,depth)

func partitions(w):
	for j in range(16):
		var stone=parts["OldStone%02d"%j]
		var size=stone.get_aabb()
		size.position+=stone.position
		boulders.append(size)
		var center=size.get_center()
		wall(w,center.x,center.z,size.size.x*.739,size.size.z*.767)
		disc(Vector3(center.x,.002,center.z),size.size.x*1.477,Color("30241456"),.686)
	for q in [[-6.57,-5.371,.353,36.194],[8.129,2.943,.372,18.553],[1.358,11.234,15.379,.556],
			[-3.581,4.811,.612,2.703],[7.909,4.823,.594,2.687],[-3.529,7.719,.476,.46],[-2.82,6.323,.417,.441],
			[-5.716,7.923,.421,.437],[-3.471,2.267,.492,.631],[5.614,7.573,.53,.506],[4.391,-1.164,.499,.537],
			[3.184,4.762,2.602,.86],[2.753,6.192,.44,.395],[-5.518,6.837,.361,.399],[-4.367,6.759,.449,.381],
			[-2.778,3.133,.527,.538],[1.733,6.767,.404,.406],[-2.248,7.137,.392,.37],
			[TREE.x,TREE.z,1.053,1.027],[-2.168,-17.86,1.251,1.148],[-5.18,-14.512,.437,.471],
			[-.01,-21.636,6.37,.69],[-.038,-22.263,13.773,.447]]:
		wall(w,q[0],q[1],q[2],q[3])
	for s in [-1,1]:
		wall(w,s*4.646,-12.744,5.652,.55)
		wall(w,s*3.782,-7.086,3.268,10.144)
		wall(w,s*6.557,-17.468,.432,11.889)
		wall(w,s*1.789,-13.503,.442,1.813)
		wall(w,s*4.615,-13.684,2.231,.721)

func build(g):
	if root:return
	rng.seed=19940523
	var w=g.room
	root=w.load_set("StoneFair08")
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	g.add_child(root)
	for mesh in root.find_children("*","MeshInstance3D",true,false):parts[mesh.name]=mesh
	partitions(w)
	w.ink("河   湾   庙",.0,5.669,-12.421,.411,"d8b271",.0,.0,root)
	w.ink("风    调    雨    顺",.0,6.268,-22.477,.337,"ca9e62",.0,.0,root)
	for s in [-1,1]:
		var letters="门迎四季平安福" if s>0 else "地涌千家稻谷香"
		for j in letters.length():
			w.ink(letters[j],s*2.021,5.019-.268*j,-12.676,.221,"dba662",.0,.0,root)
	sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.look_at(sun.global_position+SUN,Vector3.UP)
	sun.light_color=Color("fff2cd")
	sun.light_energy=.647
	sun.shadow_enabled=true
	sun.shadow_normal_bias=.618
	sun.shadow_bias=.054
	sun.directional_shadow_max_distance=45.
	sun.shadow_blur=1.357
	w.lamp(.06,4.613,-23.66,.636,"ffe2ae",5.887,root)
	var dome=MeshInstance3D.new()
	dome.mesh=SphereMesh.new()
	dome.mesh.radius=302.
	dome.mesh.height=604.
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://shaders/midsummer.gdshader")
	sky.set_shader_parameter("grain",w.grain_map)
	sky.set_shader_parameter("light_axis",-SUN.normalized())
	dome.material_override=sky
	dome.position=Vector3(0.,0.,-11.)
	root.add_child(dome)
	Bells.build(g.snd)
	Sound.load_field(g.snd)
	for k in [["cicadas",TREE+Vector3.UP*3.,-12.],["stubble",Vector3(3.063,1.276,-7.733),-21.],["brook",Vector3(-6.731,.11,5.56),-13.4]]:
		var s=Sound.outside(g,root,k[0],k[1])
		s.volume_db=k[2]
		streams.append(s)
	# A lower branch throws shade across the sunlit join of the paving
	# stones. Its soft contour keeps the five bright specks visible there.
	var shadow=disc(SHADE+Vector3(-.654,.002,.08),4.592,Color("19263189"),.438)
	shadow.material_override.render_priority=-2
	for i in 48:
		var a=i*2.397
		var r=1.58+sqrt(i/49.)*2.318
		var pos=SHADE+Vector3(cos(a)*r,.001,sin(a)*r*.819)
		var spot=disc(pos,rng.randf_range(.054,.438),Color("ffdf8e65"),.452)
		grain.append([spot,pos])
	for j in 5:
		var spot=disc(SHADE,.146,Color("ffe1a4d2"),.233)
		spot.material_override.render_priority=1
		lights.append(spot)
		spot.hide()
	for j in range(3):
		var fleck=disc(TIN,.067,Color("fff3bcf6"),.215)
		fleck.material_override.render_priority=2
		mounts.append(fleck)
		fleck.hide()
	for j in range(17):
		var mote=prop(w,Vector3.ZERO,Vector3.ONE*.04,Color("e0dbb916"))
		specks.append(mote)
	for i in range(6):
		var slip=w.box(.0,.0,.0,.064,.013,.031,"ab3421",root)
		paper.append(slip)
	shine=w.lamp(.0,.0,.0,.18,"ffd473",.887,root)
	skirt=disc(TIN,.324,Color("321e1245"),.51)
	skirt.hide()
	root.hide()

func enter(g):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.mist.hide()
	g.girl.hide()
	g.dad.hide()
	g.late=true
	g.focusing=false
	g.ui.date_card="河湾    ·    过会那天"
	g.ui.date_time=4.141
	g.ui.band=""
	g.ui.tape_choice=false
	g.snd.air.volume_db=-21.7
	g.snd.hum.volume_db=-53.1
	var env=g.room.env
	saved=[g.eye.far,env.fog_light_energy,env.fog_sun_scatter]
	g.eye.far=328.
	env.ambient_light_color=Color("cfdee2")
	env.ambient_light_energy=.497
	env.fog_light_color=Color("bdc8c2")
	env.fog_light_energy=.827
	env.fog_sun_scatter=.018
	env.background_color=Color("95b7cb")
	env.fog_density=.00659
	g.ui.lens.set_shader_parameter("cold",.033)
	g.ui.lens.set_shader_parameter("fright",.0)
	g.room.enamel.set_shader_parameter("breeze",.719)
	root.show()
	running=true
	held=false
	t=.0
	bell=11.4
	for channel in streams:
		if g.snd.audible:channel.play()
	g.place(P+Vector3(.0,.0,10.774),P+Vector3(-1.114,2.381,-3.976))
	g.eye.position.y=EYE
	reset(g.read)
	tick(g,.0)
	g.ui.tip("奶奶说的红提篮，搁在山门里头。",4.813)

func leave(g):
	if not running:return
	root.hide()
	running=false
	for channel in streams:channel.stop()
	g.eye.position.y=1.58
	g.eye.far=saved[0]
	g.room.env.fog_light_energy=saved[1]
	g.room.env.fog_sun_scatter=saved[2]
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.ui.date_time=.0

func shift(turn,left,right,step):
	parts.Pole.rotation.z=turn
	for i in 2:
		var basket=parts.RedLoad if i==0 else parts.BlueLoad
		var x=left*-.126 if i==0 else right*.126
		var y=-.067*pow(x/1.34,2)
		basket.position=POLE+Basis(Vector3.BACK,turn)*Vector3(x,y,.0)
		basket.rotation.z=step*(1. if i==0 else -.69)
		basket.rotation.y=.041*sin(t*.7+i)

func reset(r):
	parts.CaneFound.visible=not r.has("fair_cane")
	parts.GlimmerTin.position=TIN
	shine.light_energy=.0
	skirt.hide()
	for j in mounts.size():
		mounts[j].position=TIN+Vector3(.071*cos(j*TAU/3),.031,.064*sin(j*TAU/3))
		mounts[j].visible=j<r.get("fair_spots",0)
	for b in lights:b.hide()
	parts.RedLoad.visible=true
	parts.BlueLoad.visible=r.get("fair_load","")!="two"
	if r.has("fair_load"):shift(0.,r.get("fair_left",6),r.get("fair_right",9),.0)
	else:shift(.094,8,8,.0)
	held=false

func tick(g,dt):
	t+=dt
	if not g.focusing and not g.ui.game:g.player.position.y=height(g.player.position.z)
	bell-=dt
	if bell<.0:
		bell=32.7
		g.snd.fx("valleybell",-19.,.988,P+Vector3(.0,6.1,-13.2))
	if not held and not g.read.has("fair_load"):shift(.102+.014*sin(t*1.977),8,8,.011*sin(t*2.817))
	for i in grain.size():
		var x=grain[i]
		x[0].position=x[1]+Vector3(.103*sin(.861*t+i*5.33),.0,.044*cos(t*.614+i*2.56))
	for i in specks.size():
		var p=specks[i]
		var k=fposmod(i/17.+t*.194,1.)
		p.position=BRONZE+Vector3(.113+.538*k*k+.063*cos(t+i),1.919+k*2.279,-.161+.16*sin(k*4.+t*.331))
		p.scale=Vector3(.108+.312*k,.181+k*.477,.132+.291*k)*sin(k*PI)
	for i in paper.size():
		var f=fposmod(t*.179+i*.27,1.)
		var b=paper[i]
		b.position=Vector3(-1.913+4.*f,-.049+.212*sin(PI*f)+.029*sin(t*7.83+i),-14.681+cos(i*14.9)+.104*sin(t))
		b.position.y+=2.7
		b.rotation=Vector3(f*6.+i,t*.66+i*2.,t*4.11+i*14.8)
