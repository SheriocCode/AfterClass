extends RefCounted
# All measurements are local to the fruit box. The head, right ear nick,
# nib of the left paw and ink marks follow the same frame in both years.
const SCHOOL=Vector3(684.115,.464,.04)
const HOME=Vector3(149.147,.464,3.91)
const PADS=[-.104,.0,.104]
const SIGNERS=["远然","陈小满","它自己"]
const PAW=-.09
const FISH_X=.198
const HIGH=.004
const SLIP=.309
var root
var parts={}
var autographs=[]
var signature
var trace
var light
var clock=.0
var glance=.0
var jump=.0
var tempo=.0
var swat=.0
var rest=.0
var wink=.0
var point=.0
var listen=.0
var adult=false
var sign=""
var shape

func setup(g,adult_box):
	adult=adult_box
	var host=g.term.street if adult else g.meal.root
	var loc=HOME if adult else SCHOOL
	root=g.room.load_set("MealCat07")
	host.add_child(root)
	root.global_position=loc
	root.rotation.y=PI+(.128 if adult else .0)
	if adult:root.scale=Vector3(1.06,1.,1.064)
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	for key in ["LeftEar","RightEar","LeftLid","RightLid"]:
		parts[key].reparent(parts.Tabby,false)
	shape=g.room.solid(loc.x,.389,loc.z,1.03,.795,.783)
	light=g.room.lamp(-.054,.674,.581,.227 if adult else .188,"ffd9a4",1.85,root)
	signature=label(g,"",-.074,-.083,.251,.041,"394746",parts.SoapBox,false)
	if not adult:
		var chit=parts.Chit
		label(g,"稿 费     鱼 壹 条",.016,.00187,-.039,.0188,"924232",chit)
		for i in 3:
			autographs.append(label(g,SIGNERS[i],PADS[i],.00187,.031,.022,"49453c",chit))
		trace=g.room.pivot(Vector3(.0,.0023,-.003),chit)
		# A real stamp stays on the receipt when it slides out from under her.
		var dye=g.room.paint("91372b")
		for pad in [[.0,.003,.0096],[-.012,-.001,.0048],[-.005,-.009,.0053],[.004,-.01,.0051],[.012,-.004,.0046]]:
			var d=MeshInstance3D.new()
			var mesh=CylinderMesh.new()
			mesh.top_radius=pad[2]
			mesh.bottom_radius=pad[2]
			mesh.height=.00019
			mesh.radial_segments=13
			mesh.rings=1
			mesh.material=dye
			d.mesh=mesh
			d.position=Vector3(pad[0],.0001,pad[1])
			d.scale.z=.82
			d.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			trace.add_child(d)
		trace.rotation.y=.144

func label(g,text,x,y,z,h,color,host,flat=true):
	var q=g.room.ink(text,x,y,z,h,color,.0,-PI/2. if flat else .0,host)
	q.shaded=false
	q.font=g.ui.pen if not flat else g.room.serif
	return q

func clear(g,old_box,cat_name,marked):
	if not root:setup(g,old_box)
	root.show()
	if shape.disabled:shape.set_deferred("disabled",false)
	sign=cat_name
	signature.text="征 文 组" if cat_name=="" else cat_name
	clock=.0
	jump=.0
	swat=.0
	wink=.0
	rest=.0
	listen=.0
	point=.0
	parts.Chit.visible=not adult
	if adult:
		parts.LittleFish.position=Vector3(.117,.012,.147)
		parts.LittleFish.rotation.y=.29
		parts.Loaf.scale.x=1.096
		parts.HindFoot.scale.x=1.1
		parts.Tabby.scale=Vector3.ONE*1.041
	else:
		roll(.0,marked)
		fish(.0)
	tick(g,.001)

func leave():
	if root:
		root.hide()
		shape.set_deferred("disabled",true)

func roll(center,marked,focus=-1):
	parts.Chit.position=Vector3(center,HIGH,SLIP)
	trace.visible=marked>=0
	if marked>=0:trace.position.x=PADS[marked]
	for i in 3:
		autographs[i].modulate=Color("963c27") if focus==i else Color("373933")
		autographs[i].font_size=88 if focus==i else 80

func fish(nudge):
	parts.LittleFish.position=Vector3(FISH_X-.031*nudge,.006+.011*nudge,.281-.032*nudge)
	parts.LittleFish.rotation.y=-.68+.44*nudge

func where(g,p):
	# Ray through the top surface, independent of window size and pitch.
	var plane=Plane(Vector3.UP,SCHOOL.y+HIGH+.001)
	var q=plane.intersects_ray(g.eye.project_ray_origin(p),g.eye.project_ray_normal(p))
	return Vector3(9.,9.,9.) if q==null else root.to_local(q)

func wake():
	listen=.98

func tick(g,dt):
	if not root or not root.visible:return
	clock+=dt
	var inside=root.to_local(g.eye.global_position)
	var near=clampf((3.7-inside.length())*.48,.0,1.)
	glance=lerpf(glance,clampf(atan2(inside.x,maxf(.2,inside.z)),-.844,.844)*near,1.-exp(-4.3*dt))
	tempo=sin(clock*2.91)
	listen=maxf(.0,listen-dt*1.9)
	parts.Loaf.scale.y=1.+.015*tempo
	parts.BrushEnd.rotation.y=.143*sin(clock*4.4)+.298*listen
	parts.BrushEnd.rotation.z=-.193-.146*cos(clock*2.2)
	parts.LeftEar.rotation.z=.07*sin(clock*1.76)+.493*listen
	parts.RightEar.rotation.z=-.113*sin(clock*2.5)+.362*exp(-11.*fposmod(clock,4.56))-.23*listen
	var face=parts.Tabby
	var up=-near*.213+.044*tempo
	var look=glance+.17*cos(clock*.97)*(1.-near)
	face.rotation.y=lerpf(look,point,rest)
	face.rotation.x=lerpf(up,.118+.144*swat,rest)-listen*.149
	face.rotation.z=.073*sin(clock*1.67)+.135*listen
	face.position.y=.218+.0025*tempo-.011*rest+.013*listen
	var blink=1.-smoothstep(.0,.149,absf(fposmod(clock,3.49)-1.58))
	wink=move_toward(wink,maxf(blink,.43 if adult and near<.41 else .0),dt*13.)
	for j in ["LeftLid","RightLid"]:parts[j].scale.y=maxf(.08,1.-.969*wink)
	parts.Catch.scale.z=1.+swat*.614
	parts.Catch.rotation.x=-.236*jump+.001
	parts.Catch.position.y=.091+.011*jump+.004*swat
