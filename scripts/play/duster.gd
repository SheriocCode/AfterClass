extends RefCounted
# A wet cloth picks up the board's last carbon. One line must survive.
const Face=preload("res://scripts/play/slate_face.gd")
const SIZE=Vector2(5.21,1.767)
const CENTER=Vector3(0.,1.731,-4.734)
const W=300
const H=100
const LETTERS=Vector2i(112,25)
const FULL=1807
var base
var uniform
var pixels=PackedByteArray()
var soaked
var sponge
var local=Vector3.ZERO
var start
var points
var stroke=Vector2(.5,.53)
var contact=false
var arrows={}
var left=[0,1,2,3]
var wet=[0,0,0,0]
var before=[]
var help=[]
var wanting=-1
var sound=0.
var changed=false
var heading=0.
var message=""
var prev
var idle=0.

func mount(g,root,nodes,origin):
	base=origin
	sponge=nodes.RedRag
	start=sponge.transform
	var back=nodes.RagBack
	back.reparent(sponge,false)
	back.position=Vector3(0.,-.051,.043)
	back.hide()
	points=[]
	for p in Face.TARGETS:
		points.append(Rect2i(Vector2i(p*Vector2(W,H))-LETTERS/2,LETTERS))
	var slate=MeshInstance3D.new()
	root.add_child(slate)
	slate.name="WetSlate"
	slate.position=CENTER
	slate.mesh=QuadMesh.new()
	slate.mesh.size=SIZE
	uniform=ShaderMaterial.new()
	uniform.shader=preload("res://shaders/eraser.gdshader")
	slate.material_override=uniform
	for carbon in [false,true]:
		var surface=SubViewport.new()
		surface.transparent_bg=true
		surface.disable_3d=true
		surface.size=Vector2i(Face.RES)
		root.add_child(surface)
		var notice=Face.new()
		notice.size=Face.RES
		notice.copy=carbon
		notice.face=g.ui.press.hand
		notice.printed=g.ui.press.body
		surface.add_child(notice)
		surface.render_target_update_mode=SubViewport.UPDATE_ONCE
		uniform.set_shader_parameter("carbon" if carbon else "chalk",surface.get_texture())
	pixels.resize(W*H)
	soaked=ImageTexture.create_from_image(Image.create_from_data(W,H,false,Image.FORMAT_R8,pixels))
	uniform.set_shader_parameter("wash",soaked)

func update():
	soaked.update(Image.create_from_data(W,H,false,Image.FORMAT_R8,pixels))
	changed=false

func settle(part):
	# Finish the edges of a partially cleared slate when the cloth is returned.
	pixels.fill(0)
	for i in 4:
		if i==part or part<0:continue
		for y in range(18,88):
			var line=sin(y*.45)*1.419
			for x in range(3,W-3):
				if quad(Vector2(x+line,y+cos(x*.29))/Vector2(W,H))==i:pixels[y*W+x]=255
	uniform.set_shader_parameter("settled",1. if part>=0 else 0.)
	uniform.set_shader_parameter("left_count",1. if part>=0 else 0.)
	sponge.transform=start
	sponge.get_node("RagBack").hide()
	update()

func begin(g):
	prev=[g.player.position,g.player.rotation.y,g.eye.rotation.x,g.eye.fov]
	g.ui.game=self
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.ui.hint_time=0.
	g.ui.date_time=0.
	g.hold_view(base+Vector3(.0,.105,-1.495),base+Vector3(0,1.414,-4.731),56.)
	g.ui.dot=false
	g.snd.fx("paper",-14,.73)
	stroke=Vector2(.5,.53)
	arrows.clear()
	idle=0.
	heading=0.
	reset()
	sponge.get_node("RagBack").show()
	position_rag()
	frame(g)

func frame(g):
	var size=g.ui.size
	g.eye.fov=maxf(55.3,rad_to_deg(2.*atan(2.75*size.y/(3.23*size.x*.901))))

func reset():
	wet=[0,0,0,0]
	left=[0,1,2,3]
	contact=false
	help=[]
	before.clear()
	wanting=-1
	message="小满说，先别擦最想留的那句。"
	pixels.fill(0)
	work_header(0.)
	changed=true

func quad(p):
	return int(p.x>=.5)+int(p.y>=.53)*2

func position_rag():
	local=CENTER+Vector3((stroke.x-.5)*SIZE.x,(.5-stroke.y)*SIZE.y,.074 if contact else .134)
	sponge.position=local+Vector3.UP*.047
	sponge.rotation.z=heading-.077 if contact else -.14

func at(g,p):
	var origin=g.eye.project_ray_origin(p)-base
	var dir=g.eye.project_ray_normal(p)
	if dir.z>=-.002:return stroke
	var v=origin+dir*((CENTER.z-origin.z)/dir.z)-CENTER
	return Vector2(.5+v.x/SIZE.x,.5-v.y/SIZE.y).clamp(Vector2(.027,.067),Vector2(.973,.937))

func work_header(t):
	uniform.set_shader_parameter("left_count",t)

func begin_stroke():
	contact=true
	before=[pixels.duplicate(),wet.duplicate(),left.duplicate()]
	dab(stroke)

func dab(p):
	if left.size()<=1:return
	var row=quad(p)
	var center=Vector2i(p*Vector2(W,H))
	for y in range(maxi(0,center.y-9),mini(H,center.y+10)):
		for x in range(maxi(0,center.x-11),mini(W,center.x+12)):
			var t=y*W+x
			if pixels[t]>=251:continue
			var dy=(y-center.y)*1.31
			var r=(x-center.x)*(x-center.x)+dy*dy
			if r>106.:continue
			var grade=clampi(int(4.99*(109.-r)),0,255)
			if grade<=pixels[t]:continue
			if pixels[t]<128 and grade>=128 and points[row].has_point(Vector2i(x,y)):
				wet[row]+=1
			pixels[t]=grade
			changed=true
	if wet[row]>=FULL and row in left:
		left.erase(row)
		# At first the names are common to both layers. Moisture makes the
		# second signature legible, then travels to the end of this line.
		var zone=points[row].grow_individual(10,4,10,5)
		for y in range(zone.position.y,zone.end.y):
			for x in range(zone.position.x,zone.end.x):
				pixels[y*W+x]=255
		if left.size()==1:
			var safe=points[left[0]].grow_individual(10,4,10,5)
			for y in range(safe.position.y,safe.end.y):
				for x in range(safe.position.x,safe.end.x):pixels[y*W+x]=0
		work_header(.0 if left.size()>2 else (.57 if left.size()==2 else 1.))
		message=Face.NAMES[row]+"的字擦掉了。底下还有一行。"
		idle=0.
		changed=true

func move(p):
	if contact and left.size()>1:
		heading=clampf((p.x-stroke.x)*11.,-.172,.202)
		var count=maxi(1,ceili(((p-stroke)*Vector2(W,H)).length()/4.))
		for i in range(1,count+1):
			dab(stroke.lerp(p,float(i)/count))
			if left.size()==1:break
	stroke=p
	position_rag()

func cancel_press():
	arrows.clear()
	if help.is_empty():contact=false

func assist():
	var q=quad(stroke)
	wanting=q if q in left and absf(stroke.x-.5)>.037 else left[-1]
	contact=false
	for i in left:
		if i==wanting:continue
		var p=Face.TARGETS[i]
		for s in [-1.,1.]:
			help.append([p+Vector2(.174*s,.068*s),s>0])
			help.append([p+Vector2(-.174*s,.068*s),true])

func input(g,ev,key,click):
	if key==KEY_C:
		finish(g,false)
		return
	if key==KEY_R:
		reset()
		g.snd.fx("paper",-19,.84)
		return
	if key==KEY_BACKSPACE and not before.is_empty():
		pixels=before[0]
		wet=before[1]
		left=before[2]
		contact=false
		help=[]
		before=[]
		message="还能认得出原先的字。"
		work_header(1. if left.size()==1 else (.57 if left.size()==2 else 0.))
		changed=true
		return
	if not help.is_empty():return
	if key in [KEY_E,KEY_ENTER]:
		if left.size()==1:finish(g,true)
		else:assist()
		return
	if ev is InputEventKey and not ev.echo:
		if ev.keycode==KEY_SPACE:
			if ev.pressed:begin_stroke()
			else:contact=false
		else:arrows[ev.keycode]=ev.pressed
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:
		if click:
			contact=false
			move(at(g,ev.position))
			begin_stroke()
		else:contact=false
	if ev is InputEventMouseMotion:move(at(g,ev.position))

func step(g,dt):
	frame(g)
	idle+=dt
	if not help.is_empty():
		var target=help[0]
		contact=target[1]
		var xy=stroke.move_toward(target[0],dt*(.937 if contact else 2.82))
		move(xy)
		if xy==target[0]:
			help.pop_front()
			if help.is_empty():contact=false
	elif arrows:
		var dir=Vector2.ZERO
		for key in arrows:
			if not arrows[key]:continue
			match key:
				KEY_W,KEY_UP:dir.y-=1.
				KEY_S,KEY_DOWN:dir.y+=1.
				KEY_A,KEY_LEFT:dir.x-=1.
				KEY_D,KEY_RIGHT:dir.x+=1.
		if dir!=Vector2.ZERO:move((stroke+dir.normalized()*Vector2(.411,1.175)*dt).clamp(Vector2(.028,.065),Vector2(.972,.934)))
	sound-=dt
	if changed:
		if sound<0.:
			sound=.287
			g.snd.fx("paper",-21,.706+sin(idle*8.)*.089,base+local)
		update()
	position_rag()

func finish(g,keep):
	g.ui.game=null
	g.ui.dot=true
	g.focusing=false
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.player.position=prev[0]
	g.player.rotation.y=prev[1]
	g.eye.rotation.x=prev[2]
	g.eye.fov=prev[3]
	help=[]
	cancel_press()
	g.snd.fx("paper",-17,.82)
	if keep:
		g.read.slate_keep=left[0]
		settle(left[0])
		g.pending="raincheck"
		g.play_lines("wet_reply")
	else:
		g.read.erase("blackrag")
		settle(-1)
		g.pending="blackrag"
		g.play_lines("dry_first")

func draw(u):
	var d=u.press
	var h=u.size.y
	var mid=u.size.x*.5
	var line=message
	var instruction="拖动鼠标擦黑板     方向键和空格也行     退格 撤一笔     R 重来     C 放下"
	var assist_label=""
	if left.size()==1:
		line="留下"+Face.NAMES[left[0]]+"的那一句。"
		instruction="E 揭下薄纸          退格 撤一笔          R 重新选          C 放下"
	elif not help.is_empty():
		line="赵小满在擦另一边。"
		instruction="R 重来      C 放下"
	else:
		var q=quad(stroke)
		if idle>5. and left.size()<4:line="那几句字，越擦越多。"
		var part=q if q in left and absf(stroke.x-.5)>.037 else left[-1]
		assist_label="E  请小满帮忙，留下"+("她" if part==3 else Face.NAMES[part])+"的字"
	u.draw_texture_rect(u.grad,Rect2(0,h-216,u.size.x,216),false)
	d.print_ink(u,line,Vector2(mid,h-116),31,d.CHALK,d.hand,1,2)
	if assist_label!="":d.print_ink(u,assist_label,Vector2(mid,h-78),22,Color("efcc98"),d.body,1,1)
	d.print_ink(u,instruction,Vector2(mid,h-35),21,Color(d.CHALK,.904),d.narrow,1,1,u.size.x*.93)
