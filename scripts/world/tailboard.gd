extends RefCounted
# The two rough lips of the bridge get two separate thumps per axle.
# Local +Z points towards home. We sit with our back to the driver.
const P=Vector3(4750.,0.,0.)
const SURFACE=[13.,38.,41.93,48.513,55.875,62.16,69.89,78.,87.]
const BED=["CargoBed","WarmPacket","Steady","CookingString","BlueBow","Pink","Pear"]
const DOG=["Yellow","Puppy","PawLeft","PawRight","HindLeft","HindRight","Plume"]
const Foley=preload("res://scripts/audio/county_road.gd")
const FILM=preload("res://shaders/soap.gdshader")
const LENGTH=22.6
const MAX_SOAP=46
var root
var parts={}
var bed
var dog
var gait=0.
var bubbles=[]
var next=0
var audio
var wheels
var old_wind
var on_road=false
var speed=.0
var z=.0
var start=7.5
var jolt=0.
var joined=false
var chase=.0
var saw_shadow=false
var air=Vector3.ZERO

static func bend(at):
	return 8.75*smoothstep(5.,31.,at)-4.2*smoothstep(71.,99.,at)

static func angle(at):
	return atan((bend(at+.25)-bend(at-.25))*2.)

static func path(at,side=.0):
	return Vector3(bend(at)+side,.0,at)

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Tailboard08")
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	g.add_child(root)
	root.position=P
	bed=w.pivot(Vector3.ZERO,root)
	dog=w.pivot(Vector3.ZERO,root)
	for part in root.find_children("*","MeshInstance3D",true,false):
		parts[part.name]=part
		if part.name in BED:part.reparent(bed,false)
		elif part.name in DOG:part.reparent(dog,false)
	w.ink("河 湾 桥",bend(73.)-3.482,2.274,73.064,.361,"f8efce",.0,.0,root)
	for row in [[-1.,-6.,"小 卖 部"],[1.,-6.,"月  饼"],[1.,3.,"中 医"],[-1.,3.,"理 发"]]:
		var x=bend(row[1])+4.469*row[0]
		var a=-row[0]*PI/2.
		w.ink(row[2],x,2.744,row[1],.338,"fcdfa8",a,.0,root)
	for sign in [[1.,1.49,"诊所"],[-1.,-1.83,"小卖部"],[-1.,-10.45,"修车"],[1.,-14.381,"豆腐"],[-1.,9.049,"裁缝"],[1.,18.21,"月饼"],[-1.,24.516,"补胎"],[1.,85.,"小铺"]]:
		var color="63382b" if sign[1] in [1.49,-14.381,24.516] else "f0e6b8"
		for j in sign[2].length():
			var h=2.398+((sign[2].length()-1)*.5-j)*.481
			w.ink(sign[2][j],bend(sign[1])+sign[0]*3.326,h,sign[1]+.064,.429,color,.0,.0,root)
	var sky=g.town.lane.sky_light.duplicate()
	root.add_child(sky)
	sky.rotation_degrees=Vector3(-31.,-135.,.0)
	sky.light_energy=.854
	sky.directional_shadow_max_distance=36.
	var sphere=SphereMesh.new()
	sphere.radius=1.
	sphere.height=2.
	sphere.radial_segments=24
	sphere.rings=14
	var film=ShaderMaterial.new()
	film.shader=FILM
	var pool=CylinderMesh.new()
	pool.radial_segments=13
	pool.height=.002
	pool.top_radius=1.
	pool.bottom_radius=1.
	var ink=StandardMaterial3D.new()
	ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.albedo_color=Color(.196,.172,.117,.29)
	for i in MAX_SOAP:
		var orb=mesh_for(sphere,film)
		var shade=mesh_for(pool,ink)
		bubbles.append({"sphere":orb,"spot":shade,"left":.0,"r":.1,"v":Vector3.ZERO,"age":.0})
	Foley.warm(g.snd)
	audio=AudioStreamPlayer.new()
	audio.stream=g.snd.bank.putput
	root.add_child(audio)

func mesh_for(mesh,mat):
	var view=MeshInstance3D.new()
	view.mesh=mesh
	view.material_override=mat
	view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(view)
	view.hide()
	return view

func load_up(g):
	g.town.lane.root.hide()
	g.girl.hide()
	g.ui.dot=false
	g.ui.date_time=.0
	g.ui.hint_time=.0
	build(g)
	old_wind=g.snd.air.volume_db
	on_road=true
	joined=false
	chase=.0
	saw_shadow=false
	wheels=false
	parts.WarmPacket.visible=g.read.has("town_cake")
	next=0
	for b in bubbles:
		b.sphere.hide()
		b.spot.hide()
		b.left=.0
	root.show()
	speed=.0
	gait=.0
	z=start
	jolt=.0
	dog.position=path(.9,3.788)
	dog.rotation=Vector3.ZERO
	travel(g,.0,.0,.0)
	dog.hide()
	hands(.0,.0,.0,.0)
	g.snd.fx("flywheel",-14.,.964)

func start_motor(g):
	wheels=true
	if not g.snd.silent and AudioServer.get_driver_name()!="Dummy":audio.play()

func arrive(g):
	# Skipping never fires all the intervening axle sounds at once.
	z=start+4.51*18.66
	wheels=true
	joined=true
	dog.position=path(z-5.36)
	dog.rotation.y=angle(z)
	travel(g,LENGTH,.0,.0)

func put_down(g):
	if not on_road:return
	on_road=false
	audio.stop()
	g.snd.air.volume_db=old_wind
	g.eye.rotation.z=.0
	g.focusing=false
	root.hide()

func run(t,old_z,dt):
	# Integral of a ramp, cruise, coast. The bed comes to rest beyond the
	# river so that the last few lines can play at the reader's own pace.
	var n=clampf(t-.52,.0,21.36)
	var forward=n*n/4.8 if n<2.4 else n-1.2
	if n>18.36:forward-=(n-18.36)*(n-18.36)/6.
	z=start+4.51*forward
	speed=4.51*minf(1.,minf(n/2.4,(21.36-n)/3.))
	if dt>0.:air=(path(z)-path(old_z))/dt

func travel(g,t,dt,lean):
	var old_z=z
	run(t,old_z,dt)
	var rev=smoothstep(.0,3.1,speed)
	if not wheels and t>=1.39:start_motor(g)
	audio.pitch_scale=.732+.218*rev+.034*sin(t*1.713)
	audio.volume_db=-15.6-9.*smoothstep(19.,LENGTH,t)
	g.snd.air.volume_db=old_wind+4.2*rev
	for lip in SURFACE:
		for axle in [lip-.882,lip+.483]:
			if old_z<axle and z>=axle:
				var hard=lip in [41.93,69.89,87.]
				jolt=1. if hard else .36
				g.snd.fx("bedslap",-13.6 if hard else -20.8,1.084 if axle<lip else .838)
	var curve=angle(z)
	var across=angle(z+3.)-angle(z-3.)
	bed.position=path(z)
	bed.position.y=.005*rev*sin(t*16.2)+jolt*.037
	bed.rotation=Vector3(.012*rev*sin(t*4.1)+jolt*.031,curve,-across*.124+.013*sin(t*5.176)*rev)
	parts.BlueBow.rotation.x=rev*(.553+.302*sin(t*6.7))
	parts.BlueBow.rotation.z=.287*sin(t*3.6)+.33*across
	var eye=bed.position+Vector3(.057+lean*.047,.0,.068).rotated(Vector3.UP,curve)+Vector3.UP*1.523
	var pitch=-.144
	if g.bob:
		eye.y+=bed.position.y*.529+.007*sin(t*7.27)
		pitch+=bed.rotation.x*.72
	var yaw=angle(z-1.174)-.091*lean
	var look=Vector3(.0,sin(pitch),-cos(pitch)).rotated(Vector3.UP,yaw)
	g.hold_view(P+eye-Vector3.UP*1.58,P+eye+look*3.,57.2)
	if g.bob:g.eye.rotation.z=bed.rotation.z*.484
	jolt=move_toward(jolt,.0,dt*4.47)
	if t>1.72:run_dog(g,t,dt)

func run_dog(g,t,dt):
	var hide=41.0<z and z<73.
	dog.visible=not hide
	if hide:return
	var after=z>=73.
	var last=dog.position
	var at=z-5.172-.668*sin(t*1.472)
	var side=.624*sin(t*1.847)+.145
	if after:
		var emerge=smoothstep(73.,83.,z)
		at=lerpf(73.64,z-5.36,emerge)
		side=lerpf(-2.84,side-.183,emerge)
	else:
		side+=3.22*(1.-smoothstep(9.,16.,z))
		side-=4.6*smoothstep(35.,40.8,z)
	if after and not joined and z>=78.1:
		g.snd.fx("wuff",-20.,1.041)
		joined=true
	if t-dt<3.65 and t>=3.65:g.snd.fx("wuff",-19.8,1.146)
	# Follow one of the shadows on the road, gently enough that a new
	# bubble never flips the dog around. Leave the verge clear at the fork.
	var want=.0
	var nearest=1.762
	if (z>16. and z<34.8) or (after and z>83.):
		for b in bubbles:
			if not b.spot.visible:continue
			var point=b.spot.position
			var distance=absf(point.z-at-.55)
			if distance<nearest:
				nearest=distance
				want=clampf(point.x-bend(point.z)-side,-.983,.985)
				saw_shadow=true
	chase=move_toward(chase,want,dt*1.976)
	var q=path(at,side+chase)
	var offset=q-last
	var race=clampf(offset.length()/maxf(dt,.001)/3.4,.0,1.)
	var pace=clampf(offset.length()/maxf(dt,.001),.0,6.77)
	gait+=dt*pace*3.085
	dog.rotation.y=lerp_angle(dog.rotation.y,atan2(offset.x,offset.z) if pace>.25 else angle(z),1.-exp(-dt*7.87))
	dog.position=q+Vector3.UP*(.009+race*.053*absf(sin(gait)))
	for i in 4:
		var wave=sin(gait+[.0,.711,PI+.534,PI+.072][i])
		parts[DOG[2+i]].rotation.x=wave*.814*race
	parts.Yellow.rotation.x=sin(gait*2.)*.061*race
	parts.Plume.rotation.z=sin(t*10.411)*.743
	parts.Puppy.rotation.y=.12*sin(t*2.663)+.228*(want-chase)
	parts.Puppy.rotation.x=.078+.095*sin(2.*gait)*race-.192*(1.-race)+.311*absf(chase)

func hands(t,steer,height,friend):
	var h=smoothstep(.0,1.,height)
	parts.Pink.position=Vector3(.134+.198*steer,lerpf(.948,1.453,h)+h*.017*sin(t*4.013),-.442-.123*h)
	parts.Pink.rotation=Vector3(-.221+h*.168,.093*steer,.242+.31*steer)
	parts.Pear.position=Vector3(-.254+.056*sin(t*2.34),lerpf(.826,1.476,friend)+.036*sin(t*3.04),-.599)
	parts.Pear.rotation=Vector3(-.192,.241,-.276-.144*sin(t*1.771))
	parts.Pear.visible=friend>.01

func birth(index,r,offset):
	var b=bubbles[next]
	next=(next+1)%MAX_SOAP
	var local=parts.Pink.position if index==0 else parts.Pear.position
	local+=Vector3(offset*.01,.0,-r*.76)
	b.sphere.position=bed.transform*local
	b.r=r
	b.left=4.36+1.137*sin(next*2.33)
	b.age=.0
	b.v=Vector3(.687*offset,.1+.36*sin(next*7.19),-.14*absf(offset)).rotated(Vector3.UP,bed.rotation.y)+air*(.51+.079*cos(next*8.))
	b.sphere.show()
	b.spot.show()

func breeze(t,dt):
	for b in bubbles:
		if b.left<=.0:continue
		b.left-=dt
		b.age+=dt
		if b.left<=.0:
			b.sphere.hide()
			b.spot.hide()
			continue
		var o=b.sphere
		var a=b.age
		var wobble=b.r*139.+2.*t
		var draft=Vector3(-.253+.28*cos(wobble),.148+.213*sin(wobble),-.243)
		b.v=b.v.lerp(draft,1.-exp(-dt*1.163))
		o.position+=b.v*dt
		var r=b.r*lerpf(.285,1.,smoothstep(.0,.146,a))*lerpf(.76,1.,smoothstep(.0,.132,b.left))
		o.scale=Vector3(r,r,r)
		o.scale.y*=1.+.074*sin(wobble*2.8)*exp(-a*1.214)
		b.spot.position=Vector3(o.position.x-.44*o.position.y,.024,o.position.z-.293*o.position.y)
		b.spot.scale=Vector3(r*1.138,1.,r*1.262)
		b.spot.visible=absf(b.spot.position.x-bend(b.spot.position.z))<3.034
