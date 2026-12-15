extends RefCounted
# An orthographic, separately lit model at the same scale as the physical
# dial controls. Only retune its viewport when a moving part changes.
const SCALE=.00025
const FRAME=Rect2(-1037.,-481.,1710.,960.)
var mask=[]
var lens
var paper_light=[]
var view
var parts={}
var last=[]
var click=.0

func assemble(g):
	if view or DisplayServer.get_name()=="headless":return
	var radio=g.room.load_set("Receiver06")
	var material=ShaderMaterial.new()
	material.shader=preload("res://shaders/fm.gdshader")
	material.set_shader_parameter("grain_map",g.room.grain_map)
	for n in radio.find_children("*","MeshInstance3D",true,false):
		n.material_override=material
		parts[n.name]=n
	view=SubViewport.new()
	view.own_world_3d=true
	view.transparent_bg=false
	view.size=Vector2i(1425,800)
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	view.msaa_3d=Viewport.MSAA_2X
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	g.add_child(view)
	view.add_child(radio)
	var c=Camera3D.new()
	c.current=true
	c.projection=Camera3D.PROJECTION_ORTHOGONAL
	var o=FRAME.get_center()*SCALE
	var center=Vector3(o.x,-o.y,0)
	c.size=FRAME.size.y*SCALE
	c.near=.018
	c.far=1.4
	c.position=center+Vector3(-.062,.052,.693)
	view.add_child(c)
	c.look_at(center)
	var light=DirectionalLight3D.new()
	light.light_color=Color("ffe3bb")
	light.light_energy=1.511
	light.shadow_enabled=true
	light.shadow_bias=.038
	light.shadow_normal_bias=.368
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance=1.18
	light.shadow_blur=3.1
	view.add_child(light)
	light.look_at(Vector3(.521,-.692,-.97),Vector3.UP)
	lens=ShaderMaterial.new()
	lens.shader=preload("res://shaders/lens.gdshader")
	lens.set_shader_parameter("scan_height",681.)
	var veil=ColorRect.new()
	veil.material=lens
	veil.size=Vector2(view.size)
	view.add_child(veil)
	# Fade the working table into the same corner shade as the other menus.
	for j in 12:
		for i in 19:
			var pts=PackedVector2Array()
			var uv=PackedVector2Array()
			var tint=PackedColorArray()
			for d in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var at=(Vector2(i,j)+d)/Vector2(19.,12.)
				uv.append(at)
				var xy=FRAME.position+at*FRAME.size
				pts.append(xy)
				var w=1.-smoothstep(.327,.50,absf(at.x-.5))
				w*=1.-smoothstep(.263,.50,absf(at.y-.5))
				w*=1.-smoothstep(184.,403.,xy.y)
				tint.append(Color(1.,1.,1.,w))
			if tint[0].a+tint[1].a+tint[2].a+tint[3].a>0.:mask.append([pts,tint,uv])

func start(g,tuner):
	assemble(g)
	click=1. if tuner.background else 0.
	if view:
		last=[]
		refresh_lens(g.ui)
		sync(tuner,0.)

func sync(tuner,dt):
	if not view:return
	click=move_toward(click,1. if tuner.background else 0.,dt*11.)
	var state=[tuner.frequency,tuner.gain,tuner.quality>=.82,click]
	if state==last:return
	parts.Needle.position.x=((tuner.frequency-tuner.LOW)*2.-320.)*SCALE
	parts.Selector.rotation.z=-(tuner.frequency-tuner.LOW)*.055
	parts.Loudness.rotation.z=3.93-tuner.gain*.47124
	parts.SwitchTab.position.x=lerpf(27.,77.,click)*SCALE
	parts.EyeLight.visible=state[2]
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	last=state

func refresh_lens(u):
	var value=[u.film,u.lens.get_shader_parameter("cold")]
	if value==paper_light:return
	paper_light=value
	lens.set_shader_parameter("memory",.62 if u.film else 0.)
	lens.set_shader_parameter("cold",value[1])
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func draw(u):
	if not view:return
	refresh_lens(u)
	var tex=view.get_texture()
	for q in mask:u.draw_polygon(q[0],q[1],q[2],tex)
