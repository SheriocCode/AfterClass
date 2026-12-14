extends RefCounted
# Pencil coordinates live on the actual easel. Save just ink on transparent paper.
const WIDTH=768
const HEIGHT=542
const SIZE=Vector2(.621,.437)
var pane:MeshInstance3D
var pixels:=Image.create(WIDTH,HEIGHT,false,Image.FORMAT_RGBA8)
var tex:ImageTexture
var history=[]
var drawing=false
var active=false
var old=Vector2.ZERO
var dirty=false
var distance=0.
var pencil
var settled=false

func build(root):
	pane=MeshInstance3D.new()
	pane.name="Charcoal"
	pane.mesh=QuadMesh.new()
	pane.mesh.size=SIZE
	pane.position=Vector3(0,1.371,-32.465)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pane)
	tex=ImageTexture.create_from_image(pixels)
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=tex
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness=1.
	pane.material_override=mat
	pencil=Node3D.new()
	root.add_child(pencil)
	pencil.hide()

func begin(g):
	drawing=true
	active=false
	# Leave the model visible on the left while bringing the paper closer.
	g.hold_view(Vector3(219.677,0,-31.513),Vector3(219.698,1.346,-32.472),44.)
	g.ui.sketching=true
	g.ui.dot=false
	g.snd.fx("paper",-14)
	if pencil.get_child_count()==0:
		g.room.tube(Vector3.ZERO,Vector3(.012,-.014,.014),.005,"292a2b",pencil)
		g.room.tube(Vector3(.009,-.011,.01),Vector3(.022,-.026,.026),.009,"cda474",pencil)
		g.room.tube(Vector3(.021,-.025,.025),Vector3(.126,-.152,.144),.012,"7c3024",pencil)
		g.room.tube(Vector3(.12,-.145,.137),Vector3(.128,-.154,.147),.013,"948665",pencil)
		g.room.tube(Vector3(.128,-.154,.147),Vector3(.134,-.161,.153),.013,"d3997a",pencil)
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func to_paper(camera,mouse):
	var ray=camera.project_ray_normal(mouse)
	var pos=camera.project_ray_origin(mouse)
	if absf(ray.z)<.001: return Vector2(-1,-1)
	var p=pane.to_local(pos+ray*((pane.global_position.z-pos.z)/ray.z))
	var uv=Vector2(.5+p.x/SIZE.x,.5-p.y/SIZE.y)
	return uv*Vector2(WIDTH,HEIGHT)

func dab(pos,strength=.91,r=2):
	var x=roundi(pos.x)
	var y=roundi(pos.y)
	if x<r or y<r or x>=WIDTH-r or y>=HEIGHT-r: return
	for dy in range(-r,r+1):
		for dx in range(-r,r+1):
			var d=dx*dx+dy*dy
			if d>r*r: continue
			var a=strength*(1.-.63*float(d)/(r*r))
			var prev=pixels.get_pixel(x+dx,y+dy).a
			pixels.set_pixel(x+dx,y+dy,Color(.176,.185,.191,maxf(a,prev)))
	dirty=true

func drag(a,b,opacity=.86,radius=2):
	var gap=a.distance_to(b)
	var n=int(gap/1.45)+1
	for i in n+1: dab(a.lerp(b,float(i)/n),opacity,radius)

func line(seq,opacity=.81,width=2):
	var p=Vector2(seq[0],seq[1])
	for j in range(2,seq.size(),2):
		var q=Vector2(seq[j],seq[j+1])
		drag(p,q,opacity,width)
		p=q

func ellipse(center,radii,offset=0.,opacity=.65):
	var prev=Vector2.ZERO
	for k in range(57):
		var a=k*TAU/56
		var next=center+Vector2.from_angle(a)*radii*(1.+.014*cos(a*5.+offset))
		if k: drag(prev,next,opacity,2)
		prev=next

func suggest(portrait):
	if portrait:
		# Xiao Man's asymmetrical bob and the old folder. Spare schoolbook lines.
		line([206,409,223,333,275,298,308,285,316,254,299,233,279,176,295,136,321,119,350,130,374,149,397,161,420,155,440,164,453,192,441,225,422,244,403,260,382,269,358,268,335,256])
		line([294,295,241,289,248,253,243,215,247,160,261,113,299,76,344,58,402,63,453,87,487,137,494,211,517,256,500,248,506,275,455,289,422,286,408,268])
		line([294,109,317,128,330,162,321,138,349,162,340,127,384,160,378,130,393,151,414,161,417,137],.64)
		line([416,115,446,92,450,96,420,120,416,115],.93)
		line([310,178,321,185,339,185,347,182],.94,3)
		line([395,182,405,186,421,183,427,178],.94,3)
		line([367,196,364,210,373,211,375,209],.64)
		line([354,229,367,232,380,232,389,228],.75)
		line([303,284,282,324,323,302,350,345,319,363,280,329,253,355,224,402,219,421,257,461,319,480])
		line([420,272,434,304,502,329,532,371,549,422,525,452,465,470])
		line([296,348,448,315,482,464,337,499,296,348],.93,3)
		line([326,340,324,327,331,318,379,307,387,310,392,325])
		line([243,398,278,410,310,434,342,433,363,448,333,448,352,462,324,458,309,469,276,457])
		line([522,397,494,401,465,411,442,403,416,412,424,425,446,432,470,427,496,439])
		for i in 17:
			var x=249.+i*2.7
			line([x,142.+sin(i)*17,x-5,213,x+9,267.+sin(x)*12],.32,2)
			line([x+190.,115.+sin(i)*12,x+191.,169,x+215.,246+sin(i)*19],.44,2)
		for i in 15: line([352+i*5,412,382+i*5,383],.24,1)
	else:
		# The same rear rack and spring seen on the street and traced in the classroom.
		for x in [201,561]:
			ellipse(Vector2(x,337),Vector2(111,112))
			ellipse(Vector2(x-1,337),Vector2(104,106),.7,.41)
			for i in 13:
				var a=TAU*i/13
				line([x,337,x+105*cos(a),337+104*sin(a)],.35,1)
		line([199,334,327,195,367,342,201,337,329,195,478,206,365,340],.89,3)
		line([561,339,481,206,469,148,523,128,540,133],.91,3)
		line([281,175,351,173,365,178,343,185,291,187,281,175])
		line([102,192,275,193,213,213,87,207,102,192,201,339,228,198],.88,3)
		line([97,187,156,183,221,183,232,194,244,193,211,206,205,193])
		line([492,148,611,142,627,216,516,221,492,148])
		for i in 8: line([505+14*i,151,522+14*i,214],.37,1)
		ellipse(Vector2(368,341),Vector2(36,37),.2,.74)
		line([353,305,378,377,417,378],.88,3)
		for i in 32: line([114+13*i,451,148+13*i,447-6*sin(i*.16)],.26,1)
	# Teacher's two construction marks, left visibly unfinished.
	line([66,71,72,58,112,58],.27)
	line([678,463,706,463,708,440],.28)

func snapshot():
	history.append(pixels.duplicate())
	if history.size()>8: history.pop_front()

func input(g,ev,key):
	if key in [KEY_E,KEY_ENTER]:
		submit(g)
		return
	if key==KEY_SPACE:
		snapshot()
		suggest(g.read.has("drawing_pose"))
		tex.update(pixels)
		g.snd.fx("pencil",-15)
		return
	if not (ev is InputEventMouseButton or ev is InputEventMouseMotion): return
	var point=to_paper(g.eye,ev.position)
	var inside=Rect2(2,2,WIDTH-4,HEIGHT-4).has_point(point)
	pencil.visible=inside
	if inside:
		pencil.position=pane.position+Vector3((point.x/WIDTH-.5)*SIZE.x,(.5-point.y/HEIGHT)*SIZE.y,.002)
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:
			if not history.is_empty():
				pixels=history.pop_back()
				tex.update(pixels)
			active=false
			return
		if ev.button_index!=MOUSE_BUTTON_LEFT: return
		active=ev.pressed and inside
		if active:
			snapshot()
			old=point
			g.snd.fx("pencil",-18,randf_range(.88,1.15))
	elif not (ev.button_mask & MOUSE_BUTTON_MASK_LEFT): active=false
	if not inside: active=false
	if active:
		distance+=point.distance_to(old)
		drag(old,point)
		if distance>211:
			distance=0.
			g.snd.fx("pencil",-18,randf_range(.85,1.11))
		old=point
		tex.update(pixels)

func submit(g):
	if not dirty or pixels.is_invisible(): suggest(g.read.has("drawing_pose"))
	# Two strokes corner signature is added only once the page is handed over.
	g.read["charcoal"]=pixels.save_png_to_buffer()
	tex.update(pixels)
	history.clear()
	pencil.hide()
	active=false
	drawing=false
	g.ui.sketching=false
	g.ui.dot=true
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func sign_page(g):
	line([679,464,683,492],.95,3)
	line([695,453,697,492],.88,3)
	g.read["charcoal"]=pixels.save_png_to_buffer()
	tex.update(pixels)
