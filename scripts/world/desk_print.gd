extends RefCounted
# One mark on the varnish. The window seat has the same local coordinates
# in September and in June. The desks in the empty room sit 5 mm higher.
const INK="8c3527"
const WORN="7b4733"
const ANSWER="我这学期还不用。"
const MAY_READ=["monday","exhibit","stapler","bags","swipe","walkout","blackrag","raincheck"]
const HERE=Vector3(-.088,.79655,.089)
var lid=preload("res://scripts/world/pen_lid.gd").new()
var marks=[]
var answers=[]
var hand
var shade
var on_desk
var saved={}
var age=.0
var pressed=false
var showing=false

func install(g,ruins):
	var w=g.room
	for i in 2:
		var wood=w.seat_position(2,0)+HERE
		if i:wood+=Vector3(50,.005,0)
		lid.install(w,ruins if i else w,wood)
		var seal=w.pivot(wood,ruins if i else w)
		seal.rotation.y=.094
		var face=w.ink("借",0,.00032,0,.0142,WORN if i else INK,0,-PI/2,seal)
		face.font=g.ui.press.header
		var faint=w.ink("借",.00042,.00014,-.00053,.0142,"a26442",.072,-PI/2,seal)
		faint.font=face.font
		faint.modulate.a=.33 if i else .5
		# One edge of the cut stamp catches better than the others.
		for row in [-1,1]:
			w.box(.0067*row,.00019,.00022*row,.00048,.00013,.01132, WORN if i else INK,seal)
			w.box(.001*row,.00019,.0066*row,.01027,.00013,.00048, WORN if i else INK,seal)
		answers.append(reply(w,seal,i==1,g.ui.press.hand))
		marks.append(seal)
		seal.hide()

func reply(w,seal,old,pen):
	# She first wrote 我这学期不用. There is just enough bare wood above 不
	# to squeeze 还 into the sentence. Keep the insertion in both rooms.
	var note=w.pivot(Vector3.ZERO,seal)
	note.rotation.y=-.057
	var points=[[-32,20,.07],[-21.4,19.3,-.12],[-11.5,18.5,.035],[-2.3,19.4,.06],
		[14.8,6.4,.16],[12.2,18.4,-.126],[22.,19.6,-.084],[30.8,18.2,.08]]
	var ink="423025" if old else "304059"
	var blue="553726" if old else "43506b"
	for j in points.size():
		var at=points[j]
		var sz=[9.74,10.6,10.3,9.55,8.39,10.05,10.2,9.5][j]
		var letter=w.ink(ANSWER[j],at[0]*.001,.00031,at[1]*.001,sz*.001,
			blue if j==4 else ink,at[2],-PI*.5,note)
		letter.font=pen
		letter.modulate.a=.89 if old else .96
	var path=[Vector3(1.94,.36,22.65),Vector3(4.41,.36,18.4),Vector3(6.54,.36,22.13),
		Vector3(4.58,.36,18.46),Vector3(7.11,.36,12.63),Vector3(10.47,.36,9.33)]
	for j in range(1,path.size()):
		var d=path[j]-path[j-1]
		var point=(path[j]+path[j-1])*.0005
		w.box(point.x,point.y,point.z,d.length()*.001,.00011,.00055,blue,note,Vector3(0,-atan2(d.z,d.x),0))
	return note

func sync(g):
	if marks.is_empty():return
	var borrowed=g.read.has("pouch_borrow")
	var lent=g.read.has("pouch_lend")
	# The 2000 view through the camera cannot show a reply from December.
	var later=g.phase in MAY_READ
	marks[0].visible=borrowed or (lent and later)
	marks[1].visible=borrowed or lent
	answers[0].visible=borrowed and later
	answers[1].visible=borrowed

func begin(g,id):
	if id not in ["borrow","lend","desk"] or marks.is_empty():return false
	sync(g)
	var adult=id=="desk"
	var stamp=id=="borrow" or (id=="lend" and not g.read.has("pouch_borrow"))
	on_desk=marks[1 if adult else 0]
	var point=on_desk.global_position
	saved={"eye":g.eye.transform,"fov":g.eye.fov}
	if id=="borrow":
		saved.replies=0
		if g.sunny.running:
			# At eye exercises the low sun lands right on the ink.
			saved.sun=g.room.sun.light_energy
			g.room.sun.light_energy*=.52
	g.focusing=true
	g.eye.look_at_from_position(point+Vector3(-.025,.167,.12),point+Vector3(.001,0,.011),Vector3.UP)
	g.eye.fov=32. if stamp else 30.
	if adult:lid.begin(g,on_desk,g.read.has("pouch_borrow"))
	if not stamp:return false
	if not hand:
		hand=g.room.load_set("InkPress06")
		g.room.add_child(hand)
		var lamp=ShaderMaterial.new()
		lamp.shader=preload("res://shaders/handset.gdshader")
		lamp.set_shader_parameter("stamp",true)
		shade=MeshInstance3D.new()
		shade.mesh=PlaneMesh.new()
		shade.mesh.size=Vector2(.097,.061)
		shade.material_override=g.room.shadow_mat
		shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.room.add_child(shade)
		for part in hand.find_children("*","MeshInstance3D",true,false):
			part.material_override=lamp
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var band=g.room.ink("美 术",-.002,.0121,.0,.005,"314350",0,-PI*.5,hand)
		band.font=g.ui.press.hand
	shade.show()
	hand.show()
	on_desk.hide()
	pressed=false
	showing=true
	age=.227 if not g.bob else 0.
	tick(g,0.)
	return true

func tick(g,dt):
	if not showing:return
	age+=dt
	var away=smoothstep(.384,.883,age)
	var lift=1.-smoothstep(.0,.227,age)
	var offset=Vector3(.031*lift+.091*away,.022*lift+.047*away,.023*lift+.031*away)
	hand.global_position=on_desk.global_position+offset
	shade.global_position=on_desk.global_position+Vector3(.014+offset.x,.00072,.001+offset.z)
	shade.visible=away<.62 and lift<.76
	hand.rotation=Vector3(.18*lift-.25*away,.094+.231*away,-.13*lift+.25*away)
	if not pressed and age>=.227:
		g.snd.fx("tick",-12,.71,on_desk.global_position)
		pressed=true
		on_desk.show()
	if age>.944 or (not g.bob and age>=.38):
		hand.hide()
		shade.hide()
		showing=false

func listen(g):
	if lid.active:lid.line(g)
	if not saved.has("replies") or not g.girl.speaking:return
	# The question comes from just outside the frame. Look up for her answer.
	saved.replies+=1
	if saved.replies!=2 or not g.girl.is_visible_in_tree():return
	if saved.has("sun"):g.room.sun.light_energy=saved.sun
	var seat=g.girl.global_position
	g.eye.look_at_from_position(seat+Vector3(-.719,1.296,-.752),seat+Vector3(.113,1.041,-.025),Vector3.UP)
	g.eye.fov=44.

func finish(g):
	if saved.is_empty():return
	lid.finish(g)
	if hand:
		hand.hide()
		shade.hide()
	showing=false
	if saved.has("sun"):g.room.sun.light_energy=saved.sun
	g.eye.transform=saved.eye
	g.eye.fov=saved.fov
	g.focusing=false
	saved.clear()
	sync(g)
