extends RefCounted
# The light lives inside the room. The camera may be resized during a
# turn. Picks intersect the same plane used to draw the moving acetate.
const Ink=preload("res://scripts/ui/acetate.gd")
const Rule=Ink.Rule
const BODY=Vector3(.608,.796,-2.653)
const FRAME=Vector3(-.187,1.882,-4.594)
const SPAN=Vector2(2.656,1.494)
const EYE=Vector3(-.216,.161,-.481)
var node
var bulb
var note
var roll
var cloth
var glass
var lens
var light
var lit
var view
var film
var before=[]
var old_power=[]
var size=Vector2.ZERO
var lamp_on=false

func table(g):
	var ready=g.phase in ["podium","door"]
	if ready and not node:
		var room=g.room
		node=room.load_set("SlideLamp07")
		room.add_child(node)
		var body=node.find_child("Epidiascope",true,false)
		body.position=BODY
		body.rotation.y=.321
		roll=node.find_child("RollBlind",true,false)
		cloth=node.find_child("CanvasEdge",true,false)
		roll.position=FRAME+Vector3.UP*.8
		cloth.position=FRAME
		cloth.hide()
		room.ink("电 教 室",-.174,.18,.073,.0117,"254658",0,-PI/2,body)
		bulb=room.oval(.156,.086,.188,.012,.012,.006,"ea9135",body)
		bulb.material_override=room.light_mat
		note=room.pivot(Vector3(.011,.191,.04),body)
		note.rotation.y=.083
		room.box(0,0,0,.213,.003,.189,"ead9b2",note)
		room.ink("谁 来 接",.0,.0031,.008,.039,"364d48",0,-PI/2,note).font=g.ui.pen
		room.ink("陈 小 满",.051,.0032,.064,.0172,"934735",0,-PI/2,note)
		room.box(-.046,.002,-.076,.117,.002,.026,"b89b68",note,Vector3(0,.136,0))
		glass=room.box(.016,.187,.0,.281,.003,.284,"dfd5b6",body)
		glass.material_override=room.light_mat
		lens=room.oval(.016,.47,.0,.075,.013,.075,"fcdf9e",body)
		lens.material_override=room.light_mat
		light=room.lamp(.017,.289,.0,.077,"ffd286",.62,body)
		lit=room.lamp(-.064,1.912,-4.208,.0,"ffc584",1.89,node)
		glass.hide()
		lens.hide()
	if node:
		node.visible=ready
		if ready:
			bulb.visible=g.phase=="podium" and Rule.picked(g.read)<0
			light.light_energy=.105 if bulb.visible else .0
			note.visible=bulb.visible

func aim(g):
	var extent=g.eye.get_viewport().get_visible_rect().size
	if size==extent:return
	size=extent
	var height=maxf(SPAN.y/.714,SPAN.x/(.94*extent.aspect()))
	var aim_at=FRAME-Vector3.UP*(.106*height)
	var fov=rad_to_deg(2.*atan(height*.5/EYE.distance_to(aim_at-Vector3.UP*1.58)))
	g.hold_view(EYE,aim_at,fov)

func start(g):
	before=[g.player.transform,g.eye.transform,g.eye.fov]
	old_power=[g.room.sun.light_energy,g.room.env.ambient_light_energy]
	for light_tube in g.room.tubes:old_power.append(light_tube.light_energy)
	g.room.sun.light_energy*=.154
	g.room.env.ambient_light_energy*=.58
	for light_tube in g.room.tubes:light_tube.light_energy*=.141
	for text in g.room.chalk_greeting:text.hide()
	cloth.show()
	bulb.show()
	glass.show()
	lens.show()
	note.hide()
	lit.light_energy=.36
	light.light_energy=.578
	size=Vector2.ZERO
	aim(g)
	view=SubViewport.new()
	view.size=Vector2i(Rule.SIDE)
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	node.add_child(view)
	film=Ink.new()
	film.pen=g.ui.pen
	film.serif=g.room.serif
	view.add_child(film)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/cloth.gdshader")
	mat.set_shader_parameter("lamp",view.get_texture())
	var mesh=QuadMesh.new()
	mesh.size=SPAN
	mesh.material=mat
	var face=MeshInstance3D.new()
	face.mesh=mesh
	face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	face.name="Project"
	cloth.add_child(face)
	lamp_on=true

func light_up(table):
	film.refresh(table)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func point(g,p):
	aim(g)
	var q=Plane(Vector3.BACK,FRAME.z).intersects_ray(g.eye.project_ray_origin(p),g.eye.project_ray_normal(p))
	if q==null:return Vector2(-100,-100)
	return (Vector2(q.x-FRAME.x,FRAME.y-q.y)/SPAN+Vector2(.5,.5))*Rule.SIDE

func image(g,p):
	aim(g)
	var q=(p/Rule.SIDE-Vector2(.5,.5))*SPAN
	return g.eye.unproject_position(FRAME+Vector3(q.x,-q.y,0))

func stop(g):
	g.player.transform=before[0]
	g.eye.transform=before[1]
	g.eye.fov=before[2]
	g.room.sun.light_energy=old_power[0]
	g.room.env.ambient_light_energy=old_power[1]
	for i in g.room.tubes.size():g.room.tubes[i].light_energy=old_power[2+i]
	lit.light_energy=.0
	for text in g.room.chalk_greeting:text.show()
	cloth.hide()
	glass.hide()
	lens.hide()
	lamp_on=false
	cloth.get_node("Project").free()
	view.free()
	film=null
	view=null
	g.focusing=false
	table(g)
