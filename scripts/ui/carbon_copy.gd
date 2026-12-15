extends RefCounted
# A contact print in model space. The two ink layers are drawn by CanvasItem
# into transparent targets. Both inks follow their own sheet through the curl.
const Way=preload("res://scripts/play/waybill.gd")
const Map=preload("res://scripts/ui/county.gd")
const FRAME=Rect2(-184,-66,1368,900)
const SCALE=.0003
const BLUE=Color("12366a")
const TEAL=Color("274f55")
const ROSE=Color("972d22")
const LIGHT=Color("c8d1d0")
const WHEAT=Color("ffdb9e")
const HAND=Color("f6efd9")
var mask=[]
var sheets={}
var paints={}
var materials=[]
var view
var turn=.0
var pull=.0
var redraw=true

func center(u):
	return Transform2D(-.021,u.size*.5+Vector2(-697,-374))

func ink_layer(g,w,copy):
	var layer=SubViewport.new()
	layer.disable_3d=true
	layer.size=Vector2i(1500,1152)
	layer.transparent_bg=true
	layer.gui_disable_input=true
	layer.render_target_update_mode=SubViewport.UPDATE_ONCE
	g.add_child(layer)
	var canvas=Control.new()
	canvas.size=Vector2(layer.size)
	layer.add_child(canvas)
	canvas.draw.connect(print_form.bind(canvas,g.ui.press,w,copy))
	# The GLB node order changes between exports. Index by the physical side.
	sheets[copy]=layer
	paints[copy]=canvas
	return layer.get_texture()

func assemble(g,w):
	if view or DisplayServer.get_name()=="headless":return
	var paper=g.room.load_set("WalkForm06")
	for model in paper.find_children("*","MeshInstance3D",true,false):
		var id={"OwnCopy":1,"OfficeCopy":2,"Transfer":3}.get(model.name,0)
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://shaders/walk_form.gdshader")
		mat.set_shader_parameter("grain",g.room.grain_map)
		mat.set_shader_parameter("sheet",id)
		model.material_override=mat
		if id in [1,2]:mat.set_shader_parameter("impression",ink_layer(g,w,id==2))
		if id==1 or id==3:
			model.extra_cull_margin=.38
			materials.append(mat)
	view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(FRAME.size)
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	view.msaa_3d=Viewport.MSAA_2X
	g.add_child(view)
	view.add_child(paper)
	var cam=Camera3D.new()
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.position=Vector3(0,.642,0)
	cam.size=FRAME.size.y*SCALE
	cam.near=.018
	cam.far=1.5
	cam.current=true
	view.add_child(cam)
	cam.look_at(Vector3.ZERO,Vector3.FORWARD)
	var light=DirectionalLight3D.new()
	light.light_energy=1.024
	light.light_color=Color("ffe6bf")
	light.shadow_enabled=true
	light.shadow_bias=.044
	light.shadow_normal_bias=.32
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.directional_shadow_max_distance=1.02
	light.shadow_blur=2.7
	view.add_child(light)
	light.look_at(Vector3(.63,-.91,-.35),Vector3.UP)
	var x=[-184.,-102.,-31.,947.,1018.,1078.,1184.]
	var y=[-66.,-11.,62.,707.,787.,834.]
	for i in range(1,x.size()):
		for j in range(1,y.size()):
			var pts=PackedVector2Array()
			var uv=PackedVector2Array()
			var tint=PackedColorArray()
			for dir in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
				var p=Vector2(x[i-1+dir.x],y[j-1+dir.y])
				pts.append(p)
				uv.append((p-FRAME.position)/FRAME.size)
				var opacity=(1.-smoothstep(956.,1184.,p.x))*smoothstep(-184.,-23.,p.x)
				opacity*=(1.-smoothstep(735.,834.,p.y))*smoothstep(-66.,11.,p.y)
				tint.append(Color(1.,1.,1.,opacity))
			mask.append([pts,tint,uv])

func prepare(g,w):
	assemble(g,w)
	turn=.0
	pull=.0
	change()
	sync(w,.0)

func change(own_only=false):
	for j in sheets:
		if own_only and j:continue
		paints[j].queue_redraw()
		sheets[j].render_target_update_mode=SubViewport.UPDATE_ONCE
	redraw=true

func sync(w,dt):
	var previous=Vector2(turn,pull)
	turn=move_toward(turn,1. if w.lifted else 0.,dt*2.54)
	pull=move_toward(pull,0. if w.under else 1.,dt*3.05)
	if not view or not redraw and Vector2(turn,pull)==previous:return
	for mat in materials:
		mat.set_shader_parameter("turn",smoothstep(.0,1.,turn))
		mat.set_shader_parameter("pull",smoothstep(.0,1.,pull))
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	redraw=false

# Her red line lags behind the last stroke, then turns back to the gate.
func trace(p,path,amount,weight):
	if amount<=0.:return
	var limit=clampf(amount,.0,1.)*(path.size()-1)
	var n=floori(limit)
	var mark=path.slice(0,n+1)
	if n+1<path.size():mark.append(path[n].lerp(path[n+1],limit-n))
	p.draw_polyline(mark,ROSE,weight,true)
	if amount<1.:p.draw_circle(mark[-1],2.83,ROSE,true,-1,true)

func print_form(p,d,w,copy):
	p.draw_set_transform(Vector2.ZERO,.0,Vector2.ONE*1.5)
	var pigment=Color("34336a") if copy else BLUE
	var caption="存  查" if copy else "自  留"
	d.print_ink(p,"县中   /   高二年级",Vector2(43,77),22,TEAL,d.hand)
	d.print_ink(p,"通校生放学路线登记表",Vector2(499,81),36,TEAL,d.header,1)
	d.print_ink(p,"第 二 联     "+caption if copy else "第 一 联     "+caption,Vector2(952,76),24,ROSE,d.hand,2)
	p.draw_rect(Rect2(37,105,925,577),TEAL,false,2.3,true)
	d.rule(p,Vector2(37,99),Vector2(962,99),Color(TEAL,.75),.87)
	for i in 10:
		var y=158.+54*i
		d.dashed(p,Vector2(38,y),Vector2(960,y),Color(TEAL,.13),1.,8.)
	for run in [Map.WALL,Map.SIDE,Map.STREET,Map.RIVER]:
		p.draw_polyline(run,Color(TEAL,.34),4.3 if run==Map.RIVER else 2.06,true)
		p.draw_polyline(Transform2D(.0,Vector2(5,4))*PackedVector2Array(run),Color(TEAL,.28),1.,true)
	for j in Map.PLACES.size():
		if j in [2,9]:continue
		var line=[Map.PLACES[j][2]]+Map.PLACES[j][5].lane+[Map.PLACES[2][2]]
		p.draw_polyline(line,Color(TEAL,.19),1.62,true)
	d.print_ink(p,"三班",Vector2(57,725),26,TEAL,d.header)
	d.print_ink(p,"姓名",Vector2(172,725),23,TEAL,d.header)
	d.print_ink(p,"周  远",Vector2(260,728),34,pigment,d.hand)
	d.rule(p,Vector2(236,733),Vector2(393,733),TEAL,1.36)
	d.print_ink(p,"二〇〇〇 年  十 月  十三 日",Vector2(937,725),23,TEAL,d.hand,2)
	var points=Way.sheet([w.dots,w.copied],copy)
	if not w.at_stop:points.pop_back()
	if points.size()>=2:
		var line=Way.path(points)
		p.draw_polyline(line,Color(pigment,.85),3.71,true)
		if w.at_stop and not copy:
			trace(p,Way.path(points,Vector2(3.,7.4)),w.her/.62,2.76)
			if w.her>.62:d.print_ink(p,"我也去。".left(ceili((w.her-.62)*33.)),Vector2(812,503),30,ROSE,d.hand)
			var scrawl=Way.path([0,2],Vector2(7.,-6.))
			trace(p,scrawl,(w.her-.75)/.232,2.4)
			if w.her>=.98:p.draw_polyline([scrawl[-1]+Vector2(-3,18),scrawl[-1],scrawl[-1]+Vector2(15,6)],ROSE,2.7,true)
	for j in Map.PLACES.size():
		var loc=Map.PLACES[j]
		var at=loc[2]
		var ring=j in points
		var primary=j in Way.CHOICES or j==3
		var color=pigment if ring else (TEAL if primary else Color(TEAL,.471))
		p.draw_circle(at,7.15 if primary else 4.,color,ring,-1. if ring else 2.,true)
		if ring:
			p.draw_arc(at,13.5,-.4,5.7,43,pigment,2.3,true)
		elif not copy and not w.at_stop and Way.CHOICES[w.focus]==j:
			p.draw_arc(at,18.5,-.75,5.37,47,ROSE,3.43,true)
			p.draw_arc(at+Vector2(2,1),19.3,3.42,6.24,21,ROSE,1.02,true)
			color=ROSE
		d.print_ink(p,loc[0],at+loc[3],28 if primary else 21,color,d.hand if primary else d.body,1)
	if copy:
		d.print_ink(p,"同 行 人",Vector2(79,528),25,TEAL,d.body)
		for j in 3:
			var y=522.+46*j
			d.rule(p,Vector2(195,y),Vector2(338,y),TEAL,1.45)
			if j<w.pressed:
				p.draw_set_transform(Vector2(229+4*j,y-3)*1.5,-.026*j,Vector2(1.5+.034*j,1.5))
				d.print_ink(p,"周  远",Vector2.ZERO,31,ROSE,d.hand)
				if j==2:p.draw_polyline([Vector2(69,-6),Vector2(77,-5),Vector2(89,-3),Vector2(103,-5)],BLUE,1.96,true)
				p.draw_set_transform(Vector2.ZERO,.0,Vector2.ONE*1.5)
	else:
		d.print_ink(p,"有事绕道的，",Vector2(72,522),24,ROSE,d.hand)
		d.print_ink(p,"也得注明。",Vector2(89,563),24,ROSE,d.hand)
		if not w.at_stop:d.print_ink(p,"到这里等车",Vector2(853,646),22,ROSE,d.hand,1)

func listed(w,j):
	if j==1:return not w.lifted and not w.at_stop
	if j==2:return w.lifted==w.at_stop
	if j==3:return w.at_stop or not w.dots.is_empty()
	return true

func draw(u,w):
	var d=u.press
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("0f1b20db"))
	u.draw_set_transform_matrix(center(u))
	if view:
		var tex=view.get_texture()
		for q in mask:u.draw_polygon(q[0],q[1],q[2],tex)
	var place=Way.PLACES[Way.CHOICES[w.focus]][0]
	var lines=["可绕两处，也能直接到站。","不想印的，落笔前抽纸。"]
	if w.lifted:
		lines=["蓝字会交到年级组。","再翻回来，接着画。"]
		if w.at_stop:
			lines=["小满把笔从我手里抽走。","纸上的字还在往下写。"] if w.pressed>=2 else ["我把两只手搁在桌沿。",""]
	elif w.at_stop:lines=["她的红笔在我旁边走。","到站了，又往回折。" if w.her>.84 else ""]
	elif w.dots.size()>=2:lines=["再绕就该赶不上车了。","下一站，县中站。"]
	elif not w.under:lines=["复写纸抽出来了。","这一处只写给咱俩看。"]
	elif not w.dots.is_empty():lines=["刚才那一笔印下去了。" if w.copied else "刚才那一笔没印上。","还想往哪儿绕？"]
	if w.timeout>0.:lines=[w.notice,""]
	var head="底联" if w.lifted else ("她的红笔" if w.at_stop else "去"+place)
	d.print_ink(u,"十 月 十 三    /    值 日 生",Vector2(1076,93),23,LIGHT,d.hand,0,1)
	d.print_ink(u,head,Vector2(1073,169),55,HAND,d.hand,0,2)
	for j in 2:
		d.print_ink(u,lines[j],Vector2(1076,232.+41*j),27 if u.large else 25,HAND,d.hand,0,2,311)
	var confirm="落笔"
	if w.at_stop:confirm=("把底联交上去" if w.sealed else "听……") if w.lifted else "翻开看底联"
	elif w.lifted:confirm="回去接着画"
	var uses=[confirm,"抽开复写纸" if w.under else "垫回复写纸","翻到正面" if w.lifted else "看看底联","退一笔","暂时搁下"]
	var keys=["E","空格","F","Z","X"]
	var rows=[w.HAND,w.SLIP,w.FLIP,w.UNDO,w.OUT]
	for j in rows.size():
		if not listed(w,j):continue
		var at=rows[j].position+Vector2(45,40)
		var color=WHEAT if j==w.pointing or j==0 else HAND
		if j==w.pointing:d.corner(u,at-Vector2(27,10),WHEAT)
		d.print_ink(u,keys[j],at+Vector2(20,0),22,color,d.hand if j==1 else d.mono,1,1)
		d.print_ink(u,uses[j],at+Vector2(78,0),30 if j==0 or j==w.pointing else 27,color,d.hand,0,1)
	if not w.lifted and not w.at_stop:
		d.print_ink(u,"← →  选地方，或点地图",Vector2(1069,720),24,LIGHT,d.hand,0,1)
	else:
		var points=Way.sheet([w.dots,w.copied],w.lifted)
		if not w.at_stop:points.pop_back()
		d.print_ink(u,Way.sentence(points,"  ·  "),Vector2(1069,720),24,LIGHT,d.hand,0,1,323)
	u.draw_set_transform(Vector2.ZERO)
