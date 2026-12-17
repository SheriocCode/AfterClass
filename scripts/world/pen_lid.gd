extends RefCounted
# The pen cap covers just the interlined character. A cap is 45 mm long.
# At the other desk (or if no one answered) it sits beside a worn scratch.
var cap
var shadow
var moving=false
var covered=false
var age=.0
var origin
var active=false

func install(w,desk,point):
	var wear=w.pivot(point,desk)
	# The same groove in both years. It extends beyond the end of the cap.
	var line=[[-41.,-10.],[-29.,-10.52],[-22.,-10.43],[-7.,-11.24],[4.,-11.53],[11.,-11.85]]
	for i in range(1,line.size()):
		var a=Vector2(line[i-1][0],line[i-1][1])
		var b=Vector2(line[i][0],line[i][1])
		var p=(a+b)*.0005
		var rot=Vector3(.0,-(b-a).angle(),.0)
		w.box(p.x,.000084,p.y,(b-a).length()*.001,.000085,.00037,"634727",wear,rot)
		w.box(p.x,.000101,p.y+.00028,(b-a).length()*.001,.00011,.00019,"b48d61",wear,rot)

func begin(g,mark,has_note):
	# The empty room sits on the street scene 150 m away. Its furniture
	# stays visible without either the old classroom or the optional stamp.
	origin=mark.global_position
	var desk=mark.get_parent()
	if not cap:
		cap=g.room.load_set("PenLid06")
		desk.add_child(cap)
		for part in cap.find_children("*","MeshInstance3D",true,false):
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shadow=MeshInstance3D.new()
		shadow.mesh=PlaneMesh.new()
		shadow.mesh.size=Vector2(.064,.026)
		shadow.material_override=g.room.shadow_mat
		shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		desk.add_child(shadow)
	active=true
	covered=has_note
	cap.show()
	shadow.show()
	if covered:pose(.0)
	else:measure()

func measure():
	place(Vector3(-.041,.00642,-.0174),.04,.23)

func place(at,yaw,roll):
	cap.rotation=Vector3(roll,yaw,0.)
	cap.global_position=origin+at
	shadow.rotation.y=yaw
	shadow.global_position=cap.global_position+cap.global_basis.x*.0225+Vector3(.0011,-at.y+.00066,.0007)

func pose(t):
	# Perspective from above the front left corner hides the last few mm.
	var rest=Vector3(.0136,.00642,.01325)
	var to=Vector3(.042,.00642,.00715)
	var d=lerpf(1.5,1.081,t)
	var twist=-.27+.68*t+.055*sin(PI*t)
	place(rest.lerp(to,t),d,twist)

func line(g):
	if not active or not covered:return
	g.ui.pocket.slide_lid=not g.timeline.is_empty() and g.timeline[0].begins_with("陈小满的字|")

func slide(g):
	g.ui.pocket.slide_lid=false
	covered=false
	g.snd.fx("pencil",-15,.694,origin)
	age=.0
	moving=g.bob
	if not moving:pose(1.)
	return moving

func tick(dt):
	if not moving:return false
	age+=dt
	var t=clampf(age/.46,0.,1.)
	pose(smoothstep(.0,1.,t))
	moving=t<1.
	return not moving

func finish(g):
	active=false
	moving=false
	covered=false
	g.ui.pocket.slide_lid=false
	if cap:
		cap.hide()
		shadow.hide()
