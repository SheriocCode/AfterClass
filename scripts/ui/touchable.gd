extends RefCounted
# Objects in this set are re-centred in the palm. The player's drag changes
# their basis in three dimensions, including the writing on either side.
const FRAME=Rect2(-294,-740,1264,1264)
var view
var shirt
var lens
var table
var pivot
var items={}
var cache=[]
var name=""
var verso=false
var asked=0.
var pitch=.0
var slide=0.
var roll=.0
var yaw=.0
var start
var old
var drag=false
var shifted=false
var letters={}
var quote=""

func label(g,id,text,x,y,z,px,color,back=false,turn=.0,face=null):
	var a=g.room.ink(text,x*.001,y*.001,z*.001,px*.001,color,turn,PI*.5 if back else -PI*.5,items[id])
	if not face:face=g.ui.press.hand
	a.font=face
	a.shaded=false
	return a

func ink(g):
	var p=g.ui.press
	label(g,"Ride","县 城 公 交     学 生 票",-6.44,.526,-10.271,5.39,"934138",false,.0,p.header)
	label(g,"Ride","七 路",-27.,.659,2.,5.479,"823432")
	label(g,"Ride","老书店　至　县中",4.337,.627,2.771,4.662,"9b3d36")
	label(g,"Ride","伍\n角",32.47,.618,-1.,8.76,"94352e",false,0.,p.body)
	label(g,"Ride","０ ０ ３ ０ ３ ７",.0,.588,13.579,3.056,"242a2b")
	letters.ride=label(g,"Ride","",0,-.499,.0,5.8,"1b3444",true,-.037)
	label(g,"Daily","县第一中学　通校证",0,.74,-18.01,6.981,"233f39",false,0.,p.header)
	label(g,"Daily","高 二 （三）班　　　  037",.0,.811,-5.53,5.643,"30463d")
	label(g,"Daily","周   远",-.811,.819,6.,8.819,"1b3842",false,-.077)
	label(g,"Daily","东 门",19.,.94,12.994,5.964,"944739")
	label(g,"Daily","放学以后，请从东门出校",.0,-.688,.0,6.571,"324a46",true)
	label(g,"Meal","县  中   膳 食 卡　　　　学生",0,.881,-18.5,5.94,"d1ccaa")
	label(g,"Meal","高二三班　　　　　周远",.0,.914,-.147,6.817,"223e39")
	label(g,"Meal","拾到请交一号窗口",.0,.901,14.4,4.1,"233c37")
	label(g,"Meal","周三　鸡腿",2.,-1.1,4.874,7.62,"2a4161",true,.05)
	label(g,"Rubber","美 术",2.45,5.934,-.021,5.23,"314c5a")
	label(g,"Rubber","借",5.1,-6.047,.164,9.91,"dec6ab",true,-.038,p.header)
	label(g,"Sugar","高 粱 饴",0,7.497,-.125,4.695,"8a3427",false,-.069,p.header)
	label(g,"Change","伍",0.,.922,-.75,9.215,"524d3f",false,0.,p.header)
	label(g,"Change","1999",0.,.99,5.369,2.61,"584d3d",false,0.,p.narrow)
	label(g,"Change","平\n安",0.,-.99,.29,5.361,"544738",true)
	label(g,"Cap","３",.1,.463,.115,8.481,"524330",true,.343)
	label(g,"Stub","二 岭　 ＨＢ",-10.91,4.52,.0,2.04,"d1af6b")
	label(g,"Film","24",-6.,12.244,-.36,6.696,"412321",false,.0,p.body)
	label(g,"Plane","二　志　愿",19.,.72,11.25,4.9,"353f54",false,.01)
	letters.note=label(g,"Note","",-1.,.598,-.4,6.857,"243e57",false,.011)
	letters.crease=label(g,"Note","",.0,-.498,.17,6.982,"3d5068",true,-.064)
	# Same loose cassette as the tape on the school desk. No extra recorder.
	label(g,"Tape","英语听力",25.7,6.476,-20.96,3.86,"645348",false,-.017,p.narrow)
	label(g,"Tape","家 长 会",-9.,6.60,-21.8,6.536,"213d4f",false,-.048)
	label(g,"Tape","B",-36,6.632,-22.2,6.92,"7e322e",false,.043)
	label(g,"Tape","A",36,-6.632,-22.2,6.92,"7e322e",true,-.041)
	label(g,"Tape","第七课　听两遍",9.,-6.60,-21.8,5.74,"243547",true,.012)

func prepare(g):
	if view or DisplayServer.get_name()=="headless":return
	view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(882,882)
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	view.msaa_3d=Viewport.MSAA_2X
	view.process_mode=Node.PROCESS_MODE_ALWAYS
	g.ui.add_child(view)
	table=Node3D.new()
	view.add_child(table)
	pivot=g.room.pivot(Vector3.ZERO,table)
	var base=g.room.load_set("Pocket06")
	var cassette=g.room.load_set("Oxide06")
	table.add_child(base)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/oxide.gdshader")
	mat.set_shader_parameter("grain_map",g.room.grain_map)
	mat.set_shader_parameter("cloth",true)
	for n in base.find_children("*","MeshInstance3D",true,false):
		n.material_override=mat
		if n.name=="Jacket":
			shirt=n
			shirt.position.y=-.026
			continue
		n.reparent(pivot,false)
		n.position=Vector3.ZERO
		items[n.name]=n
	items.Tape=g.room.pivot(Vector3.ZERO,pivot)
	table.add_child(cassette)
	for n in cassette.find_children("*","MeshInstance3D",true,false):
		if n.name in ["TapedOver","Wrap0","Wrap1","Hub0","Hub1"]:
			n.material_override=mat
			n.reparent(items.Tape,false)
			if n.name=="Wrap0":n.scale=Vector3(.766,1.,.766)
			n.position.y-=.00474
			var reverse=MeshInstance3D.new()
			reverse.mesh=n.mesh
			reverse.material_override=mat
			reverse.transform=n.transform.rotated(Vector3.BACK,PI)
			items.Tape.add_child(reverse)
	cassette.free()
	for n in items.values():n.hide()
	ink(g)
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.light_color=Color("fbe1bb")
	light.light_energy=1.247
	light.shadow_enabled=true
	light.shadow_bias=.031
	light.shadow_normal_bias=.216
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance=.934
	light.shadow_blur=3.7
	light.look_at(Vector3(.331,-.989,.329),Vector3.UP)
	var cam=Camera3D.new()
	cam.near=.037
	cam.far=1.2
	cam.current=true
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=.267
	cam.position=Vector3(.0,.436,.063)
	view.add_child(cam)
	cam.look_at(Vector3(.0,.01,.0))
	lens=ShaderMaterial.new()
	lens.shader=preload("res://shaders/lens.gdshader")
	lens.set_shader_parameter("scan_height",657.)
	var veil=ColorRect.new()
	veil.material=lens
	veil.size=Vector2(view.size)
	view.add_child(veil)
	# Vertex fade at the seams of the uniform. No rectangles or flat UI chrome.
	for i in 15:
		for j in 15:
			var verts=PackedVector2Array()
			var shades=PackedColorArray()
			var tex=PackedVector2Array()
			var maximum=.0
			for q in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var uv=(Vector2(i,j)+q)/15.
				verts.append(FRAME.position+uv*FRAME.size)
				tex.append(uv)
				var local=(uv-Vector2(.5,.5))*Vector2(2.17,2.24)
				var a=1.-smoothstep(.442,1.03,local.length())
				maximum=maxf(maximum,a)
				shades.append(Color(1.,1.,1.,a))
			if maximum>0.:cache.append([verts,shades,tex])

func select(g,id,from_right):
	prepare(g)
	verso=false
	slide=1.
	roll=.17*signf(from_right)
	asked=0.
	pitch=.0
	yaw=.0
	drag=false
	shifted=false
	if view:
		if name!="":items[name].hide()
		items[id].show()
		var length=items[id].mesh.get_aabb().size if id!="Tape" else Vector3(.101,.011,.064)
		var d=maxf(length.x,length.z)
		pivot.scale=Vector3.ONE*clampf(.104/d,.85,3.921)
		var p=g.ui.press
		var txt="周远　　高二（三）班"
		quote=g.read.underline[1] if g.ui.replay.safe_quote(g.read.get("underline")) else ""
		if quote!="":txt=quote
		var lines=p.wrap_line(txt,p.hand,27,718.)
		letters.ride.text="\n".join(lines)
		letters.ride.pixel_size=minf(.000072,.069/(maxi(lines[0].length(),lines.back().length())*80.))
		letters.note.text="机修二班\n问问吃饭没。"
		letters.crease.text="我就打一分钟。"
		if g.phase in ["bags","swipe","walkout"]:
			letters.note.text="我先下楼，灯给你留着。"
			letters.crease.text="谁是最后一个？"
		elif g.phase in ["dub","dub_gate"]:
			letters.note.text="弹到这里，换左手。"
			letters.crease.text="米袋子上的琴\n星期六"
		lens.set_shader_parameter("memory",.691 if g.ui.film else 0.)
		lens.set_shader_parameter("cold",.233)
	name=id
	step(.0)

func flip():
	verso=not verso
	asked=PI if verso else 0.
	yaw=.0
	drag=false

func handle(point):
	start=point
	old=point
	drag=true
	shifted=false

func spin(point):
	if not drag:return
	if not shifted and start.distance_to(point)<3.:return
	shifted=true
	var step_by=point-old
	old=point
	yaw=clampf(yaw+step_by.x*.009,-1.46,1.46)
	asked+=step_by.y*.013
	verso=cos(asked)<.0

func step(dt):
	if not view:return
	if dt and not drag and absf(asked-pitch)<.0001 and slide<=0.:return
	slide=maxf(0.,slide-dt*3.98)
	pitch=lerpf(pitch,asked,1.-exp(-dt*(28. if drag else 13.1)))
	var a=slide*slide
	pivot.position=Vector3(.014*a,.027+.02*absf(sin(pitch)),.029*a)
	pivot.rotation=Vector3(pitch-.128,.132+.23*roll-.217*a,-yaw+.04+a*roll)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE

func paint(u):
	if not view:return
	for q in cache:u.draw_polygon(q[0],q[1],q[2],view.get_texture())
