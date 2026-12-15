extends RefCounted
# Tabletop rendered on demand. It uses the same stepped focus and colour
# shoulder as the school scene; the translucent edges let the room through.
const FRAME=Rect2(-1192,-655,1410,1280)
const LABELS=["课 间 记 事","赵 小 满","家 里","校 内 广 播"]
var view
var hubs=[]
var rolls=[]
var pencil
var words
var side
var here
var lens
var mask=[]
var buttons=[]
var reel_pos=0.
var winding=0.
var signature=[]

func make(g):
	if view or DisplayServer.get_name()=="headless":return
	view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(1034,938)
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	view.msaa_3d=Viewport.MSAA_2X
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	g.ui.add_child(view)
	var model=g.room.load_set("Oxide06")
	view.add_child(model)
	var shell=g.room.pivot(Vector3.ZERO,model)
	shell.rotation.y=.209
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/oxide.gdshader")
	mat.set_shader_parameter("grain_map",g.room.grain_map)
	for part in model.find_children("*","MeshInstance3D",true,false):
		part.material_override=mat
		if part.name not in ["DoubleDesk","PaperSleeve","ExtraSlip"]:part.reparent(shell,false)
	for n in 2:
		hubs.append(shell.find_child("Hub"+str(n),true,false))
		rolls.append(shell.find_child("Wrap"+str(n),true,false))
	pencil=shell.find_child("HalfPencil",true,false)
	words=g.room.ink("课 间 记 事",-.009,.01134,-.0218,.00647,"213d4f",-.048,-PI*.5,shell)
	words.font=g.ui.press.hand
	side=g.room.ink("A",-.036,.01135,-.0222,.00692,"7e322e",.043,-PI*.5,shell)
	here=g.room.ink("英语听力",.0257,.011226,-.02096,.00376,"645348",-.017,-PI*.5,shell)
	here.font=g.ui.press.narrow
	var name=g.room.ink("周  远",-.058,.0061,-.051,.00666,"1e3642",-.147,-PI*.5,model)
	name.font=g.ui.press.hand
	name.shaded=false
	words.shaded=false
	side.shaded=false
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.light_color=Color("ffe5bc")
	light.light_energy=1.56
	light.shadow_enabled=true
	light.shadow_bias=.041
	light.shadow_normal_bias=.173
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance=.972
	light.shadow_blur=3.
	light.look_at(Vector3(.659,-.71,-.303),Vector3.UP)
	var cam=Camera3D.new()
	cam.current=true
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.near=.023
	cam.far=1.23
	cam.size=.325
	cam.position=Vector3(.023,.331,.266)
	view.add_child(cam)
	cam.look_at(Vector3(.0,.007,.002))
	for x in [-.0212,.0,.0212]:
		var p=cam.unproject_position(shell.to_global(Vector3(x,.011,.0)))
		buttons.append(FRAME.position+p*FRAME.size/Vector2(view.size))
	lens=ShaderMaterial.new()
	lens.shader=preload("res://shaders/lens.gdshader")
	lens.set_shader_parameter("scan_height",577.)
	var veil=ColorRect.new()
	veil.material=lens
	veil.size=Vector2(view.size)
	view.add_child(veil)
	# A small mesh handles the crossfade. The model is never copied into
	# a static sprite and there's no texture readback in the input loop.
	for j in 12:
		for i in 13:
			var vertices=PackedVector2Array()
			var uv=PackedVector2Array()
			var shades=PackedColorArray()
			for o in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var at=(Vector2(i,j)+o)/Vector2(13.,12.)
				var p=FRAME.position+at*FRAME.size
				uv.append(at)
				vertices.append(p)
				var distance=(p-FRAME.get_center())/Vector2(565.,551.)
				var w=1.-smoothstep(.341,1.,distance.length())
				w*=1.-smoothstep(-392.,-61.,p.x)
				shades.append(Color(1.,1.,1.,w))
			if shades[0].a+shades[1].a+shades[2].a+shades[3].a>.0:mask.append([vertices,shades,uv])

func update_face(u,band):
	if not view:return
	var value=[u.film,u.lens.get_shader_parameter("cold"),band]
	if value==signature:return
	signature=value
	words.text=LABELS[band]
	side.text=["A","B","C","D"][band]
	lens.set_shader_parameter("memory",.65 if u.film else 0.)
	lens.set_shader_parameter("cold",value[1])
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func move_to(ratio,turn):
	if not view:return
	reel_pos=clampf(ratio,.0,1.)
	winding+=turn
	for j in 2:
		var amount=1.-reel_pos if j==0 else reel_pos
		var r=sqrt(.348+.647*amount)
		rolls[j].scale=Vector3(r,1.,r)
		hubs[j].rotation.y=winding/r
	pencil.rotation.y=hubs[1].rotation.y
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func draw(u):
	if not view:return
	var tex=view.get_texture()
	for quad in mask:u.draw_polygon(quad[0],quad[1],quad[2],tex)
