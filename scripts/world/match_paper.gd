extends RefCounted
const Leaf=preload("res://scripts/ui/fish_leaf.gd")
const SPAN=Vector2(.566,.357)
const FRAME=Vector3(.072,1.839,4.582)
const FACE=FRAME+Vector3.FORWARD*.0005
const EYE=Vector3(.072,.259,3.62)
var before=[]
var size=Vector2.ZERO
var root
var pen=[]
var view
var page
var down=-1

func aim(g):
	var extent=g.eye.get_viewport().get_visible_rect().size
	if size==extent:return
	size=extent
	var height=maxf(SPAN.y/.714,SPAN.x/(.925*extent.aspect()))
	var aim_at=FRAME-Vector3.UP*(.078*height)
	var fov=rad_to_deg(2.*atan(height*.5/EYE.distance_to(aim_at-Vector3.UP*1.58)))
	g.hold_view(EYE,aim_at,fov)

func start(g):
	before=[g.player.transform,g.eye.transform,g.eye.fov]
	size=Vector2.ZERO
	root=g.room.load_set("DeskPens07")
	g.room.add_child(root)
	root.position=FRAME
	root.rotation.y=PI
	pen=[root.find_child("BlueInk",true,false),root.find_child("RedInk",true,false)]
	for p in pen:
		p.hide()
		p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	down=-1
	aim(g)
	view=SubViewport.new()
	view.size=Vector2i(Leaf.SIZE)
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(view)
	page=Leaf.new()
	page.pen=g.ui.pen
	page.serif=g.room.serif
	view.add_child(page)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=view.get_texture()
	mat.albedo_color=Color("efe8dc")
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	var mesh=QuadMesh.new()
	mesh.size=SPAN
	mesh.material=mat
	var face=MeshInstance3D.new()
	face.mesh=mesh
	face.position.z=.0005
	face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(face)

func refresh(match_state):
	page.evaluate(match_state)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func point(g,p):
	aim(g)
	var q=Plane(Vector3.BACK,FACE.z).intersects_ray(g.eye.project_ray_origin(p),g.eye.project_ray_normal(p))
	if q==null:return Vector2(-100,-100)
	return (Vector2(FRAME.x-q.x,FRAME.y-q.y)/SPAN+Vector2(.5,.5))*Leaf.SIZE

func image(g,p):
	aim(g)
	var q=(p/Leaf.SIZE-Vector2(.5,.5))*SPAN
	return g.eye.unproject_position(FACE+Vector3(-q.x,-q.y,0))

func drive(desk):
	var who=desk.rules.turn if desk.writing>=0 else -1
	if who!=down:
		if down>=0:pen[down].hide()
		down=who
		if who>=0:
			var dir=Vector3(.71,-.53,.54) if not who else Vector3(-.82,.31,.53)
			pen[who].basis=Basis(Quaternion(Vector3.BACK,dir.normalized()))
			pen[who].show()
	if who>=0:
		var ends=desk.rules.dots(desk.writing)
		var q=Leaf.pt(ends[0]).lerp(Leaf.pt(ends[1]),desk.fraction)
		q=(q/Leaf.SIZE-Vector2(.5,.5))*SPAN
		pen[who].position=Vector3(q.x,-q.y,.00068)

func stop(g):
	g.player.transform=before[0]
	g.eye.transform=before[1]
	g.eye.fov=before[2]
	root.free()
	root=null
	view=null
	page=null
	pen=[]
