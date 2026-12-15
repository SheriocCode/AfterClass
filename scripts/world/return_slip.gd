extends Node3D

# The reverse is written by a particular family. The names and the handwriting
# texture are drawn once at print size, then viewed on a pair of flexible leaves.
const FORM=preload("res://shaders/carbon.gdshader")
const Names=["田  昊","李  佳","王  杰"]
const INK=Color("34536e")
const PRINT=Color("38403c")
const BORDER=Color("784835")
const RED=Color("ab412c")
const W=1152
const H=336
var hinge
var sheets=[]
var seat=0
var press
var clock=0.
var lift=0.
var sheet_view

func make(g):
	if DisplayServer.get_name()=="headless":return
	press=g.ui.press
	sheet_view=SubViewport.new()
	sheet_view.size=Vector2i(W,H*3)
	sheet_view.disable_3d=true
	sheet_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(sheet_view)
	var typeset=Control.new()
	typeset.size=Vector2(W,H*3)
	sheet_view.add_child(typeset)
	typeset.draw.connect(write.bind(typeset))
	hinge=Node3D.new()
	add_child(hinge)
	for n in 2:
		var leaf=MeshInstance3D.new()
		if n==0:add_child(leaf)
		else:hinge.add_child(leaf)
		var quad=QuadMesh.new()
		quad.size=Vector2(.704,.205)
		quad.subdivide_width=24
		quad.subdivide_depth=12
		leaf.mesh=quad
		leaf.position.y=.1025*(-1 if n==0 else 1)
		leaf.extra_cull_margin=.58
		leaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mat=ShaderMaterial.new()
		mat.shader=FORM
		mat.set_shader_parameter("original",sheet_view.get_texture())
		mat.set_shader_parameter("fibre",g.ui.grain)
		mat.set_shader_parameter("part",float(n))
		mat.render_priority=93+n
		leaf.material_override=mat
		sheets.append(mat)

func lift_sheet(g,id):
	seat=id
	clock=0.
	lift=0.
	if not sheet_view:make(g)
	if sheet_view:
		sheet_view.get_child(0).queue_redraw()
		sheet_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	animate(0.,0.,0.)
	show()

func animate(dt,turn,arrive):
	lift=move_toward(lift,turn,dt*1.96)
	clock+=dt
	var f=smoothstep(0.,1.,lift)
	var in_hand=smoothstep(0.,1.,arrive)
	if hinge:
		hinge.rotation.x=(1.-f)*3.073+.044
		for mat in sheets:mat.set_shader_parameter("lifted",f)
	position=Vector3(.009*sin(clock*1.72+seat)-.081*(1.-in_hand),.124-.077*f-.66*(1.-in_hand)+.0024*sin(clock*1.913),-.588-.19*(1.-in_hand))
	rotation=Vector3(-.154+.106*f,-.053-.036*sin(clock*1.541),.033+.011*sin(clock*2.11)-.21*(1.-in_hand))

func line(leaf,x,y,dx,dy,tone=BORDER,stroke=2.):
	leaf.draw_line(Vector2(x,y),Vector2(x+dx,y+dy),tone,stroke,true)
func write(leaf):
	var d=press
	var mark=Color("b18961")
	for i in 3:
		leaf.draw_set_transform(Vector2(0,i*H))
		leaf.draw_rect(Rect2(0,0,W,H),Color("decba8" if i<2 else "ddcfad"))
		for x in [35,1117]:
			d.dashed(leaf,Vector2(x,0),Vector2(x,H),Color("b49e7b"),2.6,5.)
		for x in [58,1094]:line(leaf,x,0,0,H,mark,1.8)
		if i==0:
			d.print_ink(leaf,"县 第 一 中 学      ·     高 二 年 级",Vector2(580,79),52,PRINT,d.header,1)
			d.print_ink(leaf,"十月",Vector2(83,68),41,BORDER,d.sign)
			d.print_ink(leaf,"家 校 联 系 单",Vector2(576,144),49,BORDER,d.sign,1)
			d.print_ink(leaf,Names[seat],Vector2(955,143),46,INK,d.hand,1)
			line(leaf,58,169,1036,0)
			line(leaf,58,178,1036,0,BORDER,4.)
			d.print_ink(leaf,"班主任",Vector2(160,258),42,PRINT,d.sign,1)
			line(leaf,257,178,0,158)
			d.print_ink(leaf,["请家里人写全名。谢谢。","请说说孩子在家的表现。","上次的作文，拿回去给家长读一读。"][seat],Vector2(291,268),53,INK,d.hand,0,0,780)
		elif i==1:
			d.print_ink(leaf,"家长意见",Vector2(161,99),42,PRINT,d.sign,1)
			line(leaf,257,0,0,242)
			line(leaf,58,242,1036,0)
			line(leaf,278,122,795,0,mark,1.7)
			line(leaf,278,213,795,0,mark,1.7)
			if seat==0:
				d.print_ink(leaf,"奶  奶",Vector2(380,100),55,INK,d.hand,1)
				line(leaf,291,86,193,-22,INK,3.2)
				line(leaf,294,55,184,37,INK,3.8)
				d.print_ink(leaf,"田 桂 香",Vector2(601,109),65,INK,d.hand,1)
				for j in 3:
					d.print_ink(leaf,["田","田 桂","田 桂 香"][j],Vector2(312+j*198,192+9*j),43,Color("786855"),d.hand)
			elif seat==1:
				d.print_ink(leaf,"挺好。",Vector2(293,103),62,INK,d.hand)
				d.print_ink(leaf,"面和得比我软。",Vector2(409,197),68,INK,d.hand)
			else:
				d.print_ink(leaf,"读了。",Vector2(293,103),57,INK,d.hand)
				d.print_ink(leaf,"我开的是照相馆。",Vector2(370,201),67,INK,d.hand)
				leaf.draw_arc(Vector2(669,175),39.,-.17,6.48,36,RED,3.3,true)
			d.print_ink(leaf,"学生本人交回      地点     高二年级组",Vector2(93,298),37,PRINT,d.sign)
			d.print_ink(leaf,"10    /    19",Vector2(1055,303),37,INK,d.hand,2)
		else:
			d.print_ink(leaf,"三 班",Vector2(109,91),47,BORDER,d.sign)
			line(leaf,82,115,961,0,mark)
			d.print_ink(leaf,"上 月 回 执",Vector2(1034,87),43,BORDER,d.sign,2)
			d.print_ink(leaf,Names[seat],Vector2(563,236),104,INK,d.hand,1)
			line(leaf,288,252,552,-3,INK,2.4)
			d.print_ink(leaf,["靠窗","中间","门口"][seat],Vector2(897,256),47,RED,d.hand)
			leaf.draw_arc(Vector2(957,235),71.,-.39,6.598,50,Color(RED,.82),3.4,true)
	leaf.draw_set_transform(Vector2.ZERO)
