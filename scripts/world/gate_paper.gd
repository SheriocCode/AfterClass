extends Node3D
# Both pieces of writing live on the notice fixed to the east gate.
# Keep the camera free. A player looking at the school still hears the bell.
const SIZE=Vector2i(1396,1014)
const INK=Color("463e35")
const FAINT=Color("786f5e")
const RED=Color("964638")
const EMPTY=16
var names=[]
var before=[]
var seconds=.0
var reduced=false
var layer

func install(g,ranked,tags):
	before=tags
	reduced=g.ui.dim_flash or not g.bob
	# On the actual third row the seat by the window belongs to the player.
	# The name beside it is the only one with three characters.
	names=Array(ranked)
	for key in ["远然","陈小满"]:names.erase(key)
	names.insert(EMPTY,"")
	names.insert(EMPTY+1,"陈小满")
	assert(names.size()==g.room.SEATS.size()*g.room.PLAN.size())
	process_mode=Node.PROCESS_MODE_PAUSABLE
	if DisplayServer.get_name()=="headless":return
	var view=SubViewport.new()
	view.size=SIZE
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	var canvas=Control.new()
	canvas.size=Vector2(SIZE)
	view.add_child(canvas)
	canvas.draw.connect(write.bind(canvas,g.ui.press,g.room.SEATS,g.room.PLAN.size()))
	var mesh=MeshInstance3D.new()
	add_child(mesh)
	mesh.mesh=QuadMesh.new()
	mesh.mesh.size=Vector2(SIZE)*.001
	mesh.position=Vector3(4.2,1.49,-4.555)
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layer=ShaderMaterial.new()
	layer.shader=preload("res://shaders/gate_paper.gdshader")
	layer.set_shader_parameter("roll",view.get_texture())
	layer.set_shader_parameter("quiet",reduced)
	mesh.material_override=layer

func write(c,d,places,rows):
	c.draw_rect(Rect2(Vector2.ZERO,Vector2(SIZE)),Color("d8c9a9"))
	var title=Rect2(37,29,1322,137)
	c.draw_rect(title,RED)
	d.print_ink(c,"高二（三）班    座 次 表",Vector2(692,128),82,Color("f0e7d2"),d.hand,1)
	d.print_ink(c,"九月一日",Vector2(1302,249),38,FAINT,d.hand,2)
	var chalk=Rect2(566,204,238,74)
	c.draw_rect(chalk,FAINT,false,3.)
	d.print_ink(c,"讲    台",Vector2(684,258),47,INK,d.narrow,1)
	var paper=Color("b5987e")
	for y in [387,606,807]:
		c.draw_line(Vector2(43,y-90),Vector2(44,y+78),FAINT,5.)
		c.draw_line(Vector2(53,y-84),Vector2(53,y+73),FAINT,2.)
	d.print_ink(c,"窗",Vector2(52,505),37,INK,d.hand,1)
	for j in rows:
		for i in places.size():
			var serial=j*places.size()+i
			var at=Vector2(149.+(places[i]-places[0])*174.,348.+j*108.)
			# Preserve both real aisles in the room on the other side of the cut.
			var area=Rect2(at-Vector2(60,43),Vector2(120,86))
			c.draw_rect(area,Color("79604b"),false,3.)
			if serial!=EMPTY:
				var ink=INK if serial==EMPTY+1 else Color("585348")
				d.print_ink(c,names[serial],at+Vector2(1,16),46,ink,d.hand,1,0,113)
				continue
			preload("res://scripts/world/pen_marks.gd").circle(c,at,RED)
			c.draw_line(at+Vector2(-32,22),at+Vector2(35,21),paper,3.)
	c.draw_line(Vector2(26,572),Vector2(1370,558),Color("77543118"),8.)
	c.draw_line(Vector2(24,576),Vector2(1368,562),Color("fff8e935"),3.)
	c.draw_line(Vector2(581,116),Vector2(578,988),Color("74533d14"),4.)

func _process(dt):
	seconds=minf(1.1,seconds+dt)
	var alpha=smoothstep(.055,1.06 if reduced else .83,seconds)
	if layer:layer.set_shader_parameter("coming",alpha)
	for tag in before:tag.modulate.a=1.-smoothstep(.08,.87,alpha)
	if alpha>=1.:set_process(false)

func remove():
	set_process(false)
	for tag in before:tag.modulate.a=1.
	hide()
	queue_free()
