extends RefCounted
# The old desk is two single school desks pushed together. The bowl, photo
# and original ticket all occupy the other side of the seam.
const Road=preload("res://scripts/play/rail_lines.gd")
const Drawing=preload("res://scripts/ui/rail_picture.gd")
const P=Vector3(148.041,.802,.121)
const SIZE=Vector2(.252,.144)
const TOP=.01731
const NIB=Vector3(.0266,.00446,.10852)
var root
var viewport
var picture
var pencil
var page
var corner
var flick
var board
var light

func sheet():
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count=40
	var tall=6
	for iz in tall+1:
		for ix in count+1:
			var uv=Vector2(float(ix)/count,float(iz)/tall)
			var d=(uv-Vector2(.5,.5))*SIZE
			builder.set_uv(uv)
			builder.set_normal(Vector3.UP)
			builder.add_vertex(Vector3(d.x,TOP,d.y))
	for row in tall:
		for i in count:
			for k in [0,1,count+1,count+1,1,count+2]:
				builder.add_index(row*(count+1)+i+k)
	return builder.commit()

func build(g):
	if root:return
	root=g.room.load_set("TicketBook07")
	g.add_child(root)
	root.position=P
	root.rotation.y=PI-.013
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	pencil=root.find_child("TwoB",true,false)
	viewport=Drawing.canvas(root,g.ui)
	picture=viewport.get_child(0)
	var paper=sheet()
	for i in 2:
		var m=MeshInstance3D.new()
		root.add_child(m)
		m.name="FlatPage" if i==0 else "TurningLeaf"
		m.mesh=paper
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/ticket_leaf.gdshader")
		mat.set_shader_parameter("ink",viewport.get_texture())
		mat.set_shader_parameter("moving",i==1)
		m.material_override=mat
		if i==0:
			page=m
			board=mat
		else:
			corner=m
			flick=mat
			corner.hide()
	light=g.room.lamp(-.17,.354,.134,.33,"ffdc98",.747,root)
	light.hide()

func show_leaf(g,r,kind,i):
	picture.set_names(r)
	picture.paint(kind,i,g.folio.game.rules)
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	board.set_shader_parameter("rest",kind=="still")
	light.visible=kind!="still"

func turn(k):
	corner.visible=k>.006
	if corner.visible:flick.set_shader_parameter("lift",k)
	board.set_shader_parameter("lift",k)

func reset():
	turn(.0)
	pencil.transform=Transform3D.IDENTITY
	light.hide()

func move_nib(uv):
	var point=(uv-Vector2(.5,.5))*SIZE
	var pivot=Vector3(point.x,TOP+.002,point.y)
	var basis=Basis(Vector3.UP,-2.469)*Basis(Vector3.FORWARD,.564)
	pencil.transform=Transform3D(basis,pivot-basis*NIB)
