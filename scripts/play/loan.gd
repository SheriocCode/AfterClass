extends RefCounted
# The loaned object is a few quiet minutes. The form is a texture on the actual
# ledger. The seal, its shadow and its ink all use the same world position.
const ORIGIN=Vector3(-10.842,.8657,-6.752)
const REST=Vector3(-10.495,.83,-6.54)
const PERSON=["李 佳","王 杰","田 昊"]
const WHAT=["靠窗那张桌","半张水泥台","值班室分机"]
const NOTE=["十二点四十，记得叫我。","一下课就去，书包替你放。","要是我爸打来，帮我接着。"]
const INK=Color("132240")
const RED=Color("b33f30")
var surface
var page
var seal
var ink
var rolled=false
var pressed=false
var held=false
var lowering=-1.
var pos=0
var old=0
var goal=REST
var target=Vector3.ZERO
var manuscript

func build(g):
	seal=g.west.nodes.LoanSeal
	ink=g.ui.press
	if DisplayServer.get_name()=="headless":return
	surface=SubViewport.new()
	surface.size=Vector2i(1098,894)
	surface.disable_3d=true
	surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.west.root.add_child(surface)
	page=Control.new()
	page.size=surface.size
	page.draw.connect(stationery)
	surface.add_child(page)
	manuscript=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(.364,.296)
	manuscript.mesh=quad
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=surface.get_texture()
	mat.albedo_color=Color("d7be9b")
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	manuscript.material_override=mat
	manuscript.rotation.x=-PI*.5
	manuscript.position=ORIGIN
	manuscript.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.west.root.add_child(manuscript)
	request_page()

func stationery():
	var u=page
	ink.box(u,Vector2.ZERO,Vector2(1098,894),Color("dcc89b"))
	ink.rule(u,Vector2(67,0),Vector2(67,894),Color("bc644c"),1.8)
	for i in range(7):
		u.draw_circle(Vector2(27,76+i*126),12.,Color("926448"))
		u.draw_circle(Vector2(26,77+i*126),9.,Color("4e3624"))
	ink.print_ink(u,"县第一中学     课间借阅簿",Vector2(102,103),59,INK,ink.header)
	ink.print_ink(u,"西楼   101",Vector2(1025,103),41,INK,ink.hand,2)
	ink.rule(u,Vector2(102,133),Vector2(1040,133),INK,4.5)
	for j in 3:
		var x=[205,508,862][j]
		ink.print_ink(u,["借用人","借出物品","归还日期"][j],Vector2(x,202),41,INK,ink.narrow,1)
		ink.rule(u,Vector2([87,321,693][j],164),Vector2([87,321,693][j],693),INK,2.)
		var y=309+j*151
		ink.print_ink(u,PERSON[j],Vector2(199,y+15),51,INK,ink.hand,1)
		ink.print_ink(u,WHAT[j],Vector2(508,y+16),51,INK,ink.hand,1)
		if pos==j:
			ink.rule(u,Vector2(354,y+36),Vector2(665,y+28),RED,3.5)
			ink.rule(u,Vector2(612,y+30),Vector2(671,y+32),RED,1.8)
		if old==j+1:
			u.draw_set_transform(Vector2(867,y),-.059)
			for r in [43,37]:ink.box(u,Vector2(-132-r*.44,-r),Vector2(264+r*.88,r*2),RED,3.7 if r==43 else 1.6)
			ink.print_ink(u,"借  十  分  钟",Vector2(0,18),43,RED,ink.header,1)
			u.draw_set_transform(Vector2.ZERO)
	for j in range(4):
		ink.rule(u,Vector2(85,237+j*152),Vector2(1046,237+j*152),INK,2.6)
	ink.rule(u,Vector2(1044,164),Vector2(1044,693),INK,2.)
	ink.print_ink(u,NOTE[pos],Vector2(115,798),47,INK,ink.hand)
	ink.print_ink(u,"三 班",Vector2(1007,852),39,RED,ink.hand,2)

func request_page():
	if not page:return
	page.queue_redraw()
	surface.render_target_update_mode=SubViewport.UPDATE_ONCE

func begin(g):
	held=false
	lowering=-1.
	pressed=false
	rolled=false
	old=clampi(int(g.read.get("west_card",0)),0,3)
	pos=maxi(0,old-1)
	if not seal:build(g)
	request_page()
	g.hold_view(g.west.CENTER+Vector3(-10.758,-.105,-6.532),g.west.CENTER+ORIGIN+Vector3(.087,0,.026),42.7)
	seal.position=REST
	goal=REST
	g.snd.fx("paper",-13,1.16)

func end(_g):
	seal.position=REST
	seal.rotation=Vector3.ZERO
	pos=maxi(0,old-1)
	request_page()

func local_to_sheet(g,screen):
	var origin=g.eye.project_ray_origin(screen)-g.west.CENTER
	var dir=g.eye.project_ray_normal(screen)
	if dir.y>-.03:return Vector2(-1,-1)
	var point=origin+dir*((ORIGIN.y-origin.y)/dir.y)-ORIGIN
	return Vector2(point.x/.364+.5,point.z/.296+.5)

func cancel_press():
	held=false
	if lowering<0.:goal=REST

func row(g,screen):
	var point=local_to_sheet(g,screen)
	if point.x<-.03 or point.x>1.035:return -1
	var n=int(floor((point.y*894-237.)/152.))
	return n if n>=0 and n<3 else -1

func move(g,i):
	if i==pos:return
	pos=posmod(i,3)
	g.snd.fx("pencil",-21,.881)
	request_page()

func stamp():
	goal=ORIGIN+Vector3(.1056,.0,(-138.+pos*151.)/894.*.296)
	lowering=0.
	held=false
	rolled=false
	pressed=false

func input(g,ev,key,click):
	if lowering>=0.:return
	if key>=KEY_1 and key<=KEY_3:move(g,key-KEY_1)
	if key in [KEY_UP,KEY_LEFT,KEY_W,KEY_A]:move(g,pos-1)
	if key in [KEY_DOWN,KEY_RIGHT,KEY_S,KEY_D]:move(g,pos+1)
	if key in [KEY_E,KEY_ENTER,KEY_SPACE]:
		stamp()
		return
	if ev is InputEventMouse:
		var pick=row(g,ev.position)
		if pick>=0:move(g,pick)
		if click:
			if pick>=0:stamp()
			else:held=true
		if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT and not ev.pressed and held:
			held=false
			if pick>=0:stamp()
			else:goal=REST
		if held:
			var p=local_to_sheet(g,ev.position)
			goal=ORIGIN+Vector3(clampf((p.x-.5)*.364,-.19,.27),.075,clampf((p.y-.5)*.296,-.16,.171))

func step(g,dt):
	if lowering>=0.:
		lowering+=dt
		var slide=smoothstep(0.,.217,lowering)
		if not rolled:
			rolled=true
			target=seal.position
		seal.position=target.lerp(goal,slide)
		seal.position.y+=.099*sin(slide*PI)+.059*smoothstep(.297,.412,lowering)
		seal.rotation.z=.22*sin(PI*slide)
		seal.rotation.y=.059
		if lowering>=.215 and not pressed:
			pressed=true
			g.snd.fx("knock",-9,1.313)
			old=pos+1
			g.read.west_card=old
			request_page()
			g.west.paint(g)
		if lowering>.37:seal.position=seal.position.lerp(REST,smoothstep(.37,.725,lowering))
		if lowering>.868:
			var lines=[
				["李佳|到点敲两下。千万别把书抽走，我会磕着。","远然|这个我会。","李佳|你俩值日的时候，隔两层都听得见。"],
				["王杰|人家一借借一张，你怎么借一半？","远然|你不是说找不着人打吗？","王杰|……哦。那半张给你。"],
				["田昊|要是他说太晚了，你就说刚下课。","远然|行。","田昊|前两次是你爸接的。门卫那屋的灯，他给我修好了。"]]
			g.west.book.complete(g,lines[pos])
	else:
		seal.position=seal.position.lerp(goal,1.-exp(-dt*29.))
		seal.rotation.z=.092 if held else 0.

func draw(u):
	var d=u.press
	var p=Vector2(u.size.x*.5,u.size.y-94)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y-224,u.size.x,225),false)
	d.print_ink(u,"借给"+PERSON[pos].replace(" ","")+"十分钟" if pressed else "把十分钟借给谁？",p,31,d.CHALK,d.hand,1,1)
	d.print_ink(u,"点纸面或拖印章     ↑ ↓  选一行     E  落章     C  放回",p+Vector2(0,53),23,d.CHALK,d.hand,1)
