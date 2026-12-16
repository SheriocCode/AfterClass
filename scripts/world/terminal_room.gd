extends RefCounted
# Metres, with the matching origin in tools/blender/terminal_room.py.
const Glass=preload("res://scripts/ui/keyboard_lane.gd")
const ScreenShader=preload("res://shaders/terminal.gdshader")
const HERE=Vector3(3000.,0.,0.)
const LINE=[-2.57,-.74,1.09,2.92]
const SPOT=Vector3(2.278,0.,1.09)
const GLASS=Vector3(0.,1.151,.137)
const MASTER=Vector3(-.34,.129,-4.716)
const DECK=Vector3(.443,1.022,-4.426)
const FRONT=Vector3(.116,.0,4.726)
const BACK=Vector3(-1.725,1.782,5.001)
const DISK=Vector3(.97,.878,-4.309)
const STEPS=Vector3(2.278,0.,2.236)
const EYES=Vector3(.152,.0,-3.632)
var node
var parts={}
var fans=[]
var picture
var channels=[]
var partner
var projector
var visitors=[]
var lamp
var halo
var light
var amber
var card
var sun
var shadow=.0
var hour=.0
var power=0.
var form=false

func ink(g,words,p,h,c,angle=.0,tilt=.0,hand=true):
	var v=g.room.ink(words,p.x,p.y,p.z,h,c,angle,tilt,node)
	if hand:v.font=g.ui.press.hand
	return v

func channel(g,kind,live):
	var v=SubViewport.new()
	v.size=Glass.PIXELS
	v.disable_3d=true
	v.transparent_bg=false
	v.render_target_update_mode=SubViewport.UPDATE_ALWAYS if live else SubViewport.UPDATE_ONCE
	v.handle_input_locally=true
	v.gui_disable_input=true
	v.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	node.add_child(v)
	var raster=Glass.new()
	raster.ink=g.ui.font
	v.add_child(raster)
	raster.reset(kind)
	if live:picture=raster
	channels.append(v)

func glass(at,serial):
	var panel=MeshInstance3D.new()
	node.add_child(panel)
	panel.position=at+GLASS
	panel.mesh=QuadMesh.new()
	panel.mesh.size=Vector2(.348,.259)
	panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m=ShaderMaterial.new()
	m.shader=ScreenShader
	panel.material_override=m
	m.set_shader_parameter("phosphor",channels[0].get_texture())
	m.set_shader_parameter("rim",.78)
	if serial==17:
		partner=panel
		m.set_shader_parameter("phosphor",channels[2].get_texture())
	elif serial==0:projector=panel
	else:
		visitors.append(m)
		m.set_shader_parameter("tone",[Color("ebe2d1"),Color("bbd9d3"),Color("d5e3ae")][serial%3])
		m.set_shader_parameter("light",.69 if serial%4 else .21)
	return panel

func copy_of(part,at,angle=.0):
	var m=MeshInstance3D.new()
	m.mesh=part.mesh
	m.material_override=part.material_override
	node.add_child(m)
	m.position=at
	m.rotation.y=angle
	return m

func fence(w,x,z,width,depth):
	w.solid(HERE.x+x,.637,z,width,1.286,depth)

func build(g):
	if node:return
	var w=g.room
	node=w.load_set("TerminalRoom07")
	g.add_child(node)
	node.position=HERE
	node.process_mode=Node.PROCESS_MODE_PAUSABLE
	for m in node.find_children("*","MeshInstance3D",true,false):parts[String(m.name)]=m
	w.solid(HERE.x,-.076,0.,10.15,.157,11.526)
	for s in [-1.,1.]:
		fence(w,5.*s,.0,.251,11.57)
		fence(w,.0,5.635*s,10.08,.248)
		fence(w,s*2.583,5.296,2.729,.503)
	fence(w,4.702,0.,.616,1.65)
	fence(w,.0,-4.667,3.876,.999)
	channel(g,"idle",false)
	channel(g,"form",false)
	channel(g,"cover",true)
	for n in ["Bench","Carrel","LabStool","Paddles"]:parts[n].hide()
	for r in 4:
		for half in 2:
			var center=Vector3(2.278*(2*half-1),.0,LINE[r])
			copy_of(parts.Bench,center)
			fence(w,center.x,center.z+.067,3.8,1.081)
			for j in 3:
				var at=center+Vector3(1.267*(j-1),0.,0.)
				var i=6*r+3*half+j+1
				var choice=i==17
				if choice:
					parts.PartnerGlass.position=at
					parts.PartnerKeys.position=at
				else:copy_of(parts.Carrel,at)
				glass(at,i)
				var label=ink(g,"%02d"%i,at+Vector3(.139,1.311,.116),.024,"73372a",.0,.0,false)
				label.rotation.z=.026 if choice else -.028
				ink(g,"第 %02d 号"%i,at+Vector3(-.396,.754,.383),.021,"603f39",-.053,-PI*.5)
				for k in [-1.,1.]:
					var tweak=.0 if choice else .015*((i*13)%6)
					copy_of(parts.LabStool,at+Vector3(.242*k,.0,.654+tweak),tweak*k*1.47)
	for k in [-1.,1.]:fans.append(copy_of(parts.Paddles,Vector3(1.645*k,3.148,.311),k*1.387))
	copy_of(parts.PartnerGlass,MASTER)
	copy_of(parts.PartnerKeys,MASTER)
	glass(MASTER,0)
	parts.HalfMoon.position=Vector3(4.178,2.477,-5.581)
	parts.Floppy.position=DISK
	parts.Floppy.rotation.y=.122
	ink(g,"回家",DISK+Vector3(.001,.007,.017),.014,"574635",.122,-PI*.5)
	ink(g,"从小练好基本功    长大建设现代化",Vector3(0,3.213,-5.47),.237,"d1ba8b",0.,.0,false)
	ink(g,"十 月 三 十 日",Vector3(-2.187,2.393,-5.479),.135,"c7ceb1")
	ink(g,"星期一\n\n值日      王  杰",Vector3(-2.211,1.739,-5.479),.144,"d5d1a4")
	ink(g,"第 三 课       方 向 键",Vector3(-.124,2.414,-5.479),.195,"ddd7b3").rotation.z=.032
	ink(g,"两 人 一 台",Vector3(-.216,1.89,-5.479),.22,"deb683").rotation.z=-.029
	ink(g,"一人操作    一人记录    十分钟交换",Vector3(.055,1.466,-5.479),.134,"cacbae")
	ink(g,"演  示",Vector3(2.167,2.379,-5.48),.193,"cacdb0")
	card=ink(g,"17  号",Vector3(2.156,1.91,-5.48),.283,"d39e73")
	card.rotation.z=.08
	ink(g,"○",Vector3(2.148,1.91,-5.47),.716,"deb88c").rotation.z=.031
	ink(g,"上 机 登 记",Vector3(-1.38,.983,-4.555),.042,"6c483e",.074,-PI*.5)
	ink(g,"演  示     监  看",Vector3(.555,1.025,-4.498),.024,"d6cbb2",.0,-PI*.5)
	ink(g,"提  示     进 入 机 房 请 穿 鞋 套",Vector3(.0,2.777,5.444),.204,"ccb98d",PI)
	ink(g,"上机守则",Vector3(4.837,2.557,.055),.129,"65352c",-PI*.5)
	for z in [-4.312,4.386]:ink(g,"微 机 室",Vector3(4.871,2.772,z),.143,"542d25",-PI*.5)
	ink(g,"远    然",Vector3(1.47,1.157,5.222),.048,"d7c6a6",PI,-.92)
	sun=w.sun.duplicate()
	node.add_child(sun)
	sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.light_color=Color("ffd498")
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=13.
	sun.shadow_normal_bias=.209
	sun.shadow_bias=.041
	sun.look_at(sun.global_position+Vector3(.921,-.362,-.537),Vector3.UP)
	lamp=w.lamp(1.729,2.396,1.696,.48,"ffe4b7",3.483,node)
	light=w.lamp(-.76,2.7,-3.881,.546,"e1f8ee",4.971,node)
	halo=w.lamp(2.275,1.184,1.561,.241,"c2ffdd",1.198,node)
	amber=w.lamp(-.6,1.883,3.859,.318,"ffd39b",4.63,node)
	for s in [-1.,1.]:
		for z in [-2.029,.0,2.123]:w.lamp(2.962*s,1.518,z,.128,"bddec9",2.339,node)

func enter(g,alarm):
	build(g)
	node.show()
	channels[2].render_target_update_mode=SubViewport.UPDATE_ALWAYS
	channels[0].render_target_update_mode=SubViewport.UPDATE_ONCE
	channels[1].render_target_update_mode=SubViewport.UPDATE_ONCE
	picture.reset("cover")
	picture.compose(0,picture.Way.start(0),picture.Way.start(0),0)
	var env=g.room.env
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.lens.set_shader_parameter("cold",.0)
	g.room.enamel.set_shader_parameter("breeze",.256)
	env.fog_sun_scatter=.048
	env.fog_density=.013
	hour=.0
	power=.0
	switch(g,"form" if alarm else "idle")
	power=shadow
	tick(g,.0)

func switch(g,kind):
	form=kind=="form"
	shadow=1. if form else .0
	card.text="一处" if form else "17  号"
	var feed=1 if form else (0 if kind in ["private","idle"] else 2)
	for i in visitors.size():
		var m=visitors[i]
		m.set_shader_parameter("phosphor",channels[feed].get_texture())
		m.set_shader_parameter("light",.978 if form else (.69 if i%4 else .21))
	projector.material_override.set_shader_parameter("phosphor",channels[feed].get_texture())
	if kind in ["private","windows","pair"]:picture.reset(kind)
	if kind=="private":
		picture.reset("demo")
		projector.material_override.set_shader_parameter("phosphor",channels[2].get_texture())
	g.ui.lens.set_shader_parameter("cold",.374 if form else .0)

func tick(g,dt):
	hour+=dt
	for n in 2:fans[n].rotate_y(dt*(.641+n*.114)*(1.-power))
	picture.beat(dt)
	power=lerpf(power,shadow,1.-exp(-dt*4.2))
	var env=g.room.env
	env.ambient_light_energy=lerpf(.396,.163,power)
	env.ambient_light_color=Color("becdc0").lerp(Color("7894ad"),power)
	env.fog_light_color=Color("afbea8").lerp(Color("374a57"),power)
	env.background_color=Color("f1d9b0").lerp(Color("50687d"),power)
	sun.light_energy=lerpf(1.19,.067,power)
	lamp.light_energy=lerpf(.624,.102,power)
	light.light_energy=lerpf(.637,.218,power)
	amber.light_energy=lerpf(.265,.031,power)
	halo.light_energy=.261+sin(hour*1.164)*.023

func leave(g):
	if node:
		node.hide()
		channels[2].render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.room.env.fog_sun_scatter=.085
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.ui.lens.set_shader_parameter("cold",.0)
	g.room.show()
