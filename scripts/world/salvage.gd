extends RefCounted
# Static solids live alongside the June photo bleachers. A new book is
# printed only when the stall first comes into view, never per frame.
const HOME=Vector3(99.526,0,-1.066)
const TURN=.133
const WHEEL=Vector3(-.315,1.009,.211)
const RIM=Vector3(-.315,1.245,0.)
const SPINE=[.039,.031,.024]
const REAMS=[625,500,375]
const PAPER=preload("res://scripts/play/bookleaf.gd")
const MAT=preload("res://shaders/ledger.gdshader")
var root
var mesh={}
var shapes=[]
var jackets=[]
var pages=[]
var strip
var volumes=[]
var imprint=[]
var digits=[]
var dark=false
var pose=[0.,0.,0.]
var deflection=0.
var speed=0.
var gauge=0.
var normal_speed=0.

func label(g,str0,x,y,z,ht,hue,font=null,parent=null):
	var w=g.room
	var n=w.ink(str0,x,y,z,ht,hue,0,0,root if not parent else parent)
	n.shaded=false
	n.font=font if font else g.ui.press.hand
	return n

func signs(g):
	var w=g.room
	var p=w.pivot(Vector3(.319,.563,.48),root)
	p.rotation=Vector3(.057,.013,-.041)
	label(g,"废 书     ·     试 卷",0,.071,.014,.077,"512f21",g.ui.press.sign,p)
	label(g,"八   毛   钱    一   斤",-.018,-.071,.014,.059,"623019",null,p)
	p=w.pivot(Vector3(-.751,1.43,.182),root)
	p.rotation=Vector3(-.166,-.036,.049)
	label(g,"收   书",-.019,.062,.013,.109,"563127",g.ui.press.sign,p)
	label(g,"自己先翻翻",0,-.073,.013,.061,"493021",null,p)
	label(g,"别夹了东西",.012,-.143,.013,.056,"543122",null,p)
	label(g,"下届自取",.85,.15,.605,.056,"412e22").rotation.y=.227
	var center=WHEEL+Vector3(0,0,.0027)
	for i in range(2):
		var anchor=w.pivot(center,root)
		digits.append(anchor)
		var splits=8 if not i else 12
		for j in splits:
			var angle=j*TAU/splits
			var s=str(j*4) if i else ["0","250","500","750","1 kg","1250","1500","1750"][j]
			label(g,s,.131*sin(angle),.131*cos(angle),0.,.0195 if not i else .0229,"272b25" if not i else "8d1f15",g.ui.press.mono,anchor)
		label(g,"双  燕" if not i else "共    48    名",0,-.064,0.,.021 if not i else .018,"a62f23",g.ui.press.sign,anchor)
		label(g,"2 kg  ×  25 g" if not i else "高二 • 三班",0,-.089,0.,.0127,"4c463a",g.ui.press.mono if not i else null,anchor)
	digits[1].hide()
	mesh.Seats.position.z=0.
	mesh.Seats.hide()

func make_print(g,i):
	if DisplayServer.get_name()=="headless":return null
	var page=PAPER.new()
	page.put(g,i)
	var v=SubViewport.new()
	v.size=Vector2i(page.size)
	v.render_target_update_mode=SubViewport.UPDATE_ONCE
	v.gui_disable_input=true
	v.transparent_bg=false
	v.disable_3d=true
	g.add_child(v)
	v.add_child(page)
	imprint.append(v)
	return v.get_texture()

func ink_mesh(parent,texture,side,is_ledger,at):
	if not texture:return null
	var leaf=MeshInstance3D.new()
	var q=QuadMesh.new()
	q.size=Vector2(.211,.300)
	leaf.mesh=q
	leaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=MAT
	mat.set_shader_parameter("printed",texture)
	mat.set_shader_parameter("sheet",float(side))
	mat.set_shader_parameter("ledger",is_ledger)
	leaf.material_override=mat
	parent.add_child(leaf)
	leaf.position=at
	if side==1:leaf.rotation.y=PI
	return mat

func build(g):
	var w=g.room
	root=w.load_set("ByWeight")
	g.term.street.add_child(root)
	root.transform=Transform3D(Basis(Vector3.UP,TURN),HOME-g.term.street.position)
	for part in root.find_children("*","MeshInstance3D",true,false):
		mesh[part.name]=part
	for b in [[0.,.53,-.077,2.146,1.062,1.134],[-1.216,.443,-.131,.37,.908,1.028],[1.17,.446,-.193,.43,.912,.87],[.377,.352,-.907,.551,.76,.565]]:
		var p=root.to_global(Vector3(b[0],b[1],b[2]))
		var hit=w.solid(p.x,p.y,p.z,b[3],b[4],b[5])
		hit.rotation.y=TURN
		shapes.append(hit)
	signs(g)
	for i in 3:
		var stock=make_print(g,i)
		var book=mesh["Volume"+str(i)]
		var cover=mesh["Cover"+str(i)]
		cover.reparent(book,false)
		cover.position=Vector3(-.11,0.,SPINE[i]*.5+.002)
		cover.rotation=Vector3.ZERO
		volumes.append(book)
		jackets.append(cover)
		ink_mesh(cover,stock,0,false,Vector3(.113,0,.0018))
		ink_mesh(cover,stock,1,false,Vector3(.111,0,-.00192))
		pages.append(ink_mesh(book,stock,2,i==1,Vector3(.002,0,SPINE[i]*.5+.00097)))
		if i==1 and stock:
			var mat=ink_mesh(book,stock,2,false,Vector3(-.0097,-.0091,SPINE[i]*.5+.00136))
			strip=book.get_child(-1)
			strip.mesh.subdivide_depth=79
			strip.mesh.size=Vector2(.08446,.2001)
			mat.set_shader_parameter("tab",true)
			strip.hide()
	print("BOOKSTALL_OK ",mesh.size())

func show_at(g,on):
	if on and not root:build(g)
	if not root:return
	root.visible=on
	for hit in shapes:hit.set_deferred("disabled",not on)
	if on:rest(g.read)

func shade(horror):
	if dark==horror:return
	dark=horror
	digits[0].visible=not dark
	digits[1].visible=dark
	mesh.Seats.visible=dark
	mesh.GramMarks.visible=not dark

func fall(pos,index,on):
	var a=PI*.5
	var b=[-.105,.133,-.023][index]+(.083 if on else -.109)
	return Transform3D(Basis(Vector3.UP,b)*Basis(Vector3.RIGHT,-a)*Basis(Vector3.BACK,PI*.5),pos)

func position_of(i,on_scale):
	var h=SPINE[i]*.5+.006
	var on=i in on_scale
	for j in i:
		if (j in on_scale)==on:h+=SPINE[j]+.004
	if on:return fall(RIM+Vector3(.017*sin(i*5.),h-deflection,.015*cos(i)),i,true)
	return fall(Vector3(.174+.014*i,.774+h,.091-.009*i),i,false)

func rest(r):
	shade(false)
	var passed=r.get("paper_bill",false)
	var weights=r.get("paper_sold",[])
	var torn=r.get("paper_torn",false)
	tear(1. if torn else 0.)
	for i in 3:
		volumes[i].visible=not passed or i in weights
		volumes[i].transform=position_of(i,weights)
		jackets[i].rotation.y=0.
		pose[i]=0.
	gauge=total(weighed(weights,torn))
	normal_speed=0.
	deflection=.017*gauge
	speed=0.
	tick(gauge,false,.016)

func tear(r,edge=0.):
	if strip:
		strip.visible=edge>.195 and edge<1.514
		if strip.visible:strip.material_override.set_shader_parameter("pulled",edge)
	if pages[1]:
		pages[1].set_shader_parameter("pulled",r)

static func total(grams):
	return float(grams)*.0005

static func weighed(on_scale,torn):
	var grams=0
	for i in on_scale:grams+=REAMS[i]
	return grams-(5 if torn and 1 in on_scale else 0)

func tick(f,ghost,dt):
	# Separate spring and indicator so the pan moves before the needle.
	var a=f*.017
	speed+=((a-deflection)*347.-speed*17.7)*dt
	deflection=clampf(deflection+speed*dt,-.005,.025)
	var target=37./48. if ghost else deflection/.017
	normal_speed+=((target-gauge)*(173. if ghost else 132.)-normal_speed*11.89)*dt
	gauge+=normal_speed*dt
	var noise=sin(Time.get_ticks_msec()*.064)*.013 if ghost else 0.
	mesh.Needle.rotation.z=-gauge*TAU+noise
	mesh.Tray.position.y=RIM.y-deflection

func hand(g,i,flip,age):
	var a=.114 if i==2 else -.03
	var hover=.0017*sin(2.3*age) if g.bob else 0.
	var angle=Vector3(.02,-.098+flip*.077,.014+a*.316-.067*flip+hover)
	var face=Basis.from_euler(angle)
	var target=Vector3(.142+.13*flip,.038+hover,-.658-.059*flip)
	return root.global_transform.affine_inverse()*g.eye.global_transform*Transform3D(face,target)

func move(g,selected,on,open,age,dt):
	for i in 3:
		var active=i==selected and (not i in on or open)
		var book=volumes[i]
		var wanted=active and open
		pose[i]=move_toward(pose[i],1. if wanted else 0.,dt*3.14)
		var t=smoothstep(0.,1.,pose[i])
		jackets[i].rotation.y=-t*2.971
		var dest=hand(g,i,t,age) if active else position_of(i,on)
		book.transform=book.transform.interpolate_with(dest,1.-exp(-dt*(22. if active else 15.)))
