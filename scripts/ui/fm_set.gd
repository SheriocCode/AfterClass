extends RefCounted
# An orthographic, separately lit model at the same scale as the physical
# dial controls. Only retune its viewport when a moving part changes.
const SCALE=.00025
const FRAME=Rect2(-467.,-688.,930.,972.)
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
	view.transparent_bg=true
	view.size=Vector2i(FRAME.size)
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
	light.light_color=Color("ebe2d3")
	light.light_energy=1.476
	light.shadow_enabled=true
	light.shadow_bias=.038
	light.shadow_normal_bias=.368
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance=1.18
	light.shadow_blur=2.4
	view.add_child(light)
	light.look_at(Vector3(.63,-.723,-.87),Vector3.UP)

func start(g,tuner):
	assemble(g)
	click=1. if tuner.background else 0.
	if view:
		last=[]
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

func draw(u):
	if view:u.draw_texture_rect(view.get_texture(),FRAME,false)
