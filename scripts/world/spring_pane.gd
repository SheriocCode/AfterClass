extends RefCounted
# A child at the step, looking south into the spring before the first
# day of school. The camera moves. The player never leaves the July floor.
const HERE=Vector3(1757.,86.,-96.)
const EYE=Vector3(.0,1.065,.0)
const THINGS=["cuff","basin","cat","kite","wheel","bird","wind"]
const OBJECTS=["MissingRight","Ladle","CatGlance","PaperKite","Bell","PaperBird"]
const LIMIT=Vector2(54.,42.)
var root
var parts={}
var open=[]
var marks=[]
var rest=[]
var clock=.0
var rock=.0
var sky=.0

func build(g):
	if root:return
	root=g.room.load_set("SpringPane08")
	g.north.land.root.add_child(root)
	root.global_position=HERE
	for m in root.find_children("*","MeshInstance3D",true,false):parts[m.name]=m
	for s in [-1,1]:
		var yaw=.79 if s<0 else -.08
		var center=Vector3(1.29+s*.898,.0,-7.346)+Vector3(-s*.436,1.559,.067).rotated(Vector3.UP,yaw)
		var lucky=g.room.ink("福",center.x,center.y,center.z,.243,"3a2822",yaw,.0,root)
		lucky.font=g.ui.press.hand
		lucky.rotation.z=.045*s
	parts.Spyglass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.hide()
	for i in OBJECTS.size():
		var p=parts[OBJECTS[i]].position
		rest.append(p)
		var at=p-EYE
		if i==0:at+=Vector3(.0,-.471,.0)
		if i==4:at+=Vector3(-.566,-.269,.0)
		marks.append(Vector2(rad_to_deg(atan2(at.x,-at.z)),rad_to_deg(atan2(at.y,Vector2(at.x,at.z).length()))))
	# The seventh direction is clear sky. It must be reachable with keys alone.
	marks.append(Vector2(-54.,42.))

func enter(g):
	build(g)
	clock=.0
	rock=0.
	sky=g.north.land.dusk
	g.north.land.daylight(g,.316)
	var sun=g.north.land.sun
	sun.light_energy=.817
	sun.look_at(sun.global_position+Vector3(-.89,-.781,-.87),Vector3.UP)
	open=[8.,8.,8.,8.,8.,8.,8.]
	root.show()

func put_away(g):
	root.hide()
	g.north.land.daylight(g,sky)

func nearest(angles):
	var best=6
	var dist=9.8
	for j in marks.size():
		var a=angles.distance_to(marks[j])
		if a<dist:
			best=j
			dist=a
	return best

func tap(which):
	rock=1.
	open[which]=.0

func advance(dt):
	clock+=dt
	rock=move_toward(rock,.0,dt*3.76)
	for j in open.size():open[j]+=dt
	for i in 3:
		var wind=maxf(.0,open[6]-.17*i)
		var sway=-.022*sin(1.704*clock-.5*i)-.187*sin(5.27*wind)*exp(-1.363*wind)
		parts[["Sheet","Towel","Cloth"][i]].rotation.x=sway*(.768+.251*i)
	var t=open[0]
	parts.MissingRight.rotation.x=.073*sin(clock*3.11)+.574*sin(t*9.14)*exp(-t*1.48)
	parts.MissingRight.rotation.z=.06*sin(clock*2.72)+.254*sin(7.31*t)*exp(-t*1.33)
	t=open[1]
	parts.Ladle.rotation.z=.527*sin(t*15.6)*exp(-t*3.21)
	parts.Ripple.visible=t<1.37
	parts.Ripple.scale=Vector3.ONE*(.137+.956*fmod(1.46*t,1.))
	t=open[2]
	parts.CatGlance.rotation.y=-.565+.19*sin(1.069*clock)+1.248*smoothstep(.0,.43,t)*(1.-smoothstep(1.53,2.87,t))
	parts.CatGlance.rotation.x=.28-.526*sin(minf(2.74*t,PI))
	var switch=smoothstep(.16,.84,t)*(1.-smoothstep(2.79,4.51,t))
	parts.CatPawL.rotation.x=-1.07*switch
	parts.CatPawR.rotation.x=-1.07*(1.-switch)
	parts.CatTail.rotation.z=-.207+.19*sin(1.79*clock)-1.471*absf(sin(4.54*t))*exp(-t*.722)
	t=open[3]
	parts.PaperKite.rotation.y=.155*sin(clock*2.701)+.779*sin(t*8.52)*exp(-t*1.42)
	parts.PaperKite.rotation.z=.216+.128*sin(clock*2.03)+.637*sin(9.124*t)*exp(-1.52*t)
	t=open[4]
	parts.FreeWheel.rotation.z=-TAU*(1.-pow(1.-minf(1.,t*.536),2.))
	parts.Bell.rotation.z=.556*sin(t*46.2)*exp(-3.77*t)
	t=open[5]
	var b=minf(1.,t*.61)
	var extent=sin(b*PI)
	parts.PaperBird.position=rest[5]+Vector3(-.4*sin(b*TAU),.743*extent,-.85*extent)
	parts.PaperBird.rotation=Vector3(.379*extent,extent*1.781,extent*.653*cos(t*13.11))
	parts.PaperBird.rotation.y+=.15

func point(g,at,lower):
	var pitch=deg_to_rad(at.y)
	var heading=deg_to_rad(-at.x)
	var angle=Basis(Vector3.UP,heading)*Basis(Vector3.RIGHT,pitch)
	g.eye.global_transform=Transform3D(angle,HERE+EYE)
	var roll=.028*sin(clock*1.132)+.038*rock*sin(rock*17.)
	var view=Transform3D(Basis(Vector3.RIGHT,-lower*.587)*Basis(Vector3.FORWARD,roll),Vector3(.00085*sin(clock*2.),-.255*lower,.0))
	parts.Spyglass.global_transform=g.eye.global_transform*view
	parts.Spyglass.visible=lower<.995
	g.eye.fov=lerpf(48.6,64.3,lower)
