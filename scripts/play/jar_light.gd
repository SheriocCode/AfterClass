extends RefCounted
# Tipped glass makes an expanding ring. Passing a ring over the pencil
# drawing and stopping on it are separate gestures. Nothing is timed out.
const AT=[Vector2(-1.093,.52),Vector2(-.416,-.379),Vector2(.953,.319)]
const ART=["YardShirt","BedBus","BlueWhale"]
const TAG=["yard","bus","whale"]
const NAME=["晾衣绳","末班车","那条鲸"]
const HINT=["你家的衣裳，怎么越晾越湿。","司机同志，捎我一段儿。","谁见过这么大的鱼？"]
const SLIDE=[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_A,KEY_D,KEY_W,KEY_S]
var plane
var shader
var traces=[]
var energy=[]
var bowl=Vector2.ZERO
var cursor=Vector2.ZERO
var speed=Vector2.ZERO
var focus=Vector2.ZERO
var at=Vector2.ZERO
var front=4.
var mask=0
var clock=.0
var source
var on=false
var keys={}
var select=-1
var now=-1
var caught=-1
var caption=""
var time=.0
var last=[]
var current=[]
var hand=false
var again=false

static func valid(r):
	for id in ["jar_mask","jar_told"]:
		if not r.get(id,0) is int:return false
	if r.has("jar_downstairs") and not r.jar_downstairs is bool:return false
	var nib=r.get("jar_mask",0)
	if nib<0 or nib>7 or (r.get("jar_told",0) & nib)!=r.get("jar_told",0):return false
	if r.has("jar_seen") and (r.jar_seen not in TAG or not (nib & (1<<TAG.find(r.jar_seen)))):return false
	var p=r.get("jar_aim",Vector2.ZERO)
	if not p is Vector2 or not p.is_finite() or absf(p.x)>1.52 or absf(p.y)>1.13:return false
	return true

func install(g,d):
	var w=g.room
	plane=MeshInstance3D.new()
	plane.mesh=QuadMesh.new()
	plane.mesh.size=Vector2(4.691,6.51)
	d.root.add_child(plane)
	plane.position=Vector3(.0,3.246,.0)
	plane.rotation.x=PI*.5
	plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shader=ShaderMaterial.new()
	shader.shader=preload("res://shaders/wavering.gdshader")
	plane.material_override=shader
	plane.hide()
	for id in ART:
		var obj=d.nodes[id]
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		obj.material_override=StandardMaterial3D.new()
		obj.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		obj.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
		obj.hide()
		traces.append(obj)
	var glass=StandardMaterial3D.new()
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color("aabcd764")
	glass.roughness=.721
	glass.metallic_specular=.14
	d.nodes.FruitGlass.material_override=glass
	d.nodes.FruitGlass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	d.nodes.BottleWater.material_override=glass.duplicate()
	d.nodes.BottleWater.material_override.albedo_color=Color("618a99a5")
	w.ink("黄  桃",-.082,.079,.037,.019,"8d482c",-1.053,.0,d.nodes.FruitLabel).font=g.ui.press.hand
	source=w.lamp(-.14,2.814,.21,.0,"f7daa2",1.931,d.root)
	source.light_specular=.0
	source.hide()

func set_jar(g):
	var r=g.read
	var d=g.dorm
	d.nodes.FruitLabel.visible=r.has("peach_jar")
	d.nodes.TinLid.visible=d.nodes.FruitLabel.visible
	d.nodes.BottleWater.visible=r.has("jar_mask")
	for j in 3:
		traces[j].visible=false

func say(line,span=2.9):
	caption=line
	time=span

func begin(g):
	var d=g.dorm
	var r=g.read
	last=[g.player.transform,g.eye.transform,g.eye.fov,g.ui.dot]
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	g.ui.date_time=.0
	g.ui.hint_time=.0
	current=[]
	for item in [d.cold,d.projector,d.doorway]:current.append(item.light_energy)
	d.cold.light_energy=.174
	d.projector.light_energy=.083
	d.doorway.light_energy=.176
	d.nodes.BottleWater.show()
	on=true
	again=r.has("jar_seen")
	clock=.0
	time=.0
	hand=false
	speed=Vector2.ZERO
	bowl=Vector2.ZERO
	at=Vector2.ZERO
	front=4.3
	select=-1
	caught=-1
	now=-1
	mask=r.get("jar_mask",0)
	cursor=r.get("jar_aim",Vector2(-.113,.044))
	focus=cursor
	energy=[.0,.0,.0]
	plane.show()
	source.show()
	# Look up between the beds. Ceiling +z is up on the screen.
	var eye=d.HERE+Vector3(-.093,1.241,.04)
	var fov=rad_to_deg(2.*atan(maxf(.631,.933/maxf(.73,g.ui.size.aspect()))))
	g.hold_view(eye-Vector3.UP*1.58,eye+Vector3(.0,1.998,-.004),fov)
	g.snd.fx("tick",-18.,.776)
	say("田昊    你往边儿上照。我有一块擦不掉了。")
	if again:say("王杰    我摁着开关。你来晃。")
	for trace in traces:trace.show()
	step(g,.0)

func cancel_press():
	keys.clear()
	hand=false

func wash(g):
	at=focus
	front=.0
	bowl+=Vector2(.092,-.107)
	g.snd.fx("splash" if g.snd.bank.has("splash") else "slide",-21.,.872+randf_range(-.035,.09))
	if now<0:say("王杰    刚才照出来一截儿白的。",1.511)
	else:time=.0

func coast(g):
	var picked=-1
	for k in range(1,4):
		var i=posmod(select+k,3)
		if mask==7 or not (mask & (1<<i)):
			picked=i
			break
	select=maxi(0,picked)
	cursor=AT[select]
	hand=true
	say("田昊    停这儿，我晃一下。",2.3)
	g.snd.fx("tin",-24.,1.119)

func input(g,e,k,click):
	if e is InputEventKey and e.keycode in SLIDE:
		if not e.pressed:keys.erase(e.keycode)
		elif not e.echo:
			keys[e.keycode]=true
			hand=false
		return
	if k==KEY_X:
		done(g,-1)
	elif k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
		if now>=0 and (mask & (1<<now)):done(g,now)
		elif caught>=0 and (mask & (1<<caught)):done(g,caught)
		else:say("田昊    光停稳了，晃一下瓶子。",2.439)
	elif k==KEY_SPACE or click:
		hand=false
		wash(g)
	elif k==KEY_F:coast(g)
	elif k==KEY_TAB:
		select=posmod(select+(-1 if e.shift_pressed else 1),3)
		cursor=AT[select]
		hand=false
	elif e is InputEventMouseMotion:
		cursor+=Vector2(e.relative.x,-e.relative.y)*.00276
		hand=false

func step(g,dt):
	clock+=dt
	time=maxf(.0,time-dt)
	var arrow=Vector2(float(keys.has(KEY_D) or keys.has(KEY_RIGHT))-float(keys.has(KEY_A) or keys.has(KEY_LEFT)),float(keys.has(KEY_W) or keys.has(KEY_UP))-float(keys.has(KEY_S) or keys.has(KEY_DOWN)))
	cursor=(cursor+arrow.normalized()*dt*1.489).clamp(Vector2(-1.502,-1.077),Vector2(1.502,1.077))
	var diff=cursor-focus
	var step_size=minf(dt,.046)
	speed+=(52.6*diff-11.86*speed)*step_size
	focus+=speed*step_size
	bowl=bowl.lerp(speed*.146,1.-exp(-dt*5.41))
	front+=dt*1.094
	var center=focus+.056*Vector2(sin(clock*.991),sin(clock*1.327))+.096*bowl
	var nearest=.473
	now=-1
	if hand and diff.length()<=.03 and speed.length()<.296:
		hand=false
		wash(g)
	for j in 3:
		var distance=center.distance_to(AT[j])
		if distance<nearest:
			nearest=distance
			now=j
		var ripple=at.distance_to(AT[j])
		var lit_now=front<.781 and absf(ripple-front)<.244 and distance<.52
		if lit_now:
			caught=j
			if (mask & (1<<j))==0:
				mask|=(1<<j)
				say("王杰    "+HINT[j],3.086)
				g.snd.fx("note",-23.,.859+j*.088)
		var target=(1.-smoothstep(.284,.801,distance))*.347
		if (mask & (1<<j))!=0:target=.449+target
		if lit_now:target=1.
		energy[j]=lerpf(energy[j],target,1.-exp(-dt*8.335))
		var dark=Color("394356")
		var paper=[Color("f1daa5"),Color("e5c59e"),Color("bcdbdb")][j]
		traces[j].material_override.albedo_color=dark.lerp(paper,energy[j]).lerp(Color("2d3c46"),.811*(1.-smoothstep(.11,.456,distance)))
		traces[j].visible=energy[j]>.016
	if now>=0 and (mask & (1<<now))!=0:caught=now
	source.position=Vector3(center.x,2.781,center.y)
	source.light_energy=.091
	shader.set_shader_parameter("focus",center)
	shader.set_shader_parameter("tapped",at)
	shader.set_shader_parameter("front",minf(front,5.))
	shader.set_shader_parameter("pulse",1.-smoothstep(.421,1.541,front))
	shader.set_shader_parameter("drift",bowl)
	shader.set_shader_parameter("clock",clock)
	shader.set_shader_parameter("dimmer",1. if g.ui.dim_flash else .0)
	shader.set_shader_parameter("strength",.876*smoothstep(.0,.393,clock))

func done(g,pick):
	if not on:return
	on=false
	var r=g.read
	var d=g.dorm
	r["jar_mask"]=mask
	r["jar_aim"]=cursor
	if pick>=0:
		r["jar_seen"]=TAG[pick]
		g.timeline=g.story["jar_"+TAG[pick]].duplicate()
		if r.get("jar_told",0) & (1<<pick):g.timeline=g.timeline.slice(-2)
		elif mask==7:g.timeline.append("田昊|你往中间儿照。三样都有了。鲸晾在绳上，车从肚子底下过。")
		r["jar_told"]=r.get("jar_told",0) | (1<<pick)
	else:g.timeline=["田昊|给你搁牙缸旁边了。手电筒里头的电池不用抠。"]
	g.snd.fx("tick",-17.,.859)
	plane.hide()
	source.hide()
	for obj in traces:obj.hide()
	var lamps=[d.cold,d.projector,d.doorway]
	for i in 3:lamps[i].light_energy=current[i]
	g.player.transform=last[0]
	g.eye.transform=last[1]
	g.eye.fov=last[2]
	g.ui.dot=last[3]
	last.clear()
	g.focusing=false
	g.ui.game=null
	set_jar(g)
	g.advance()

func draw(u):
	var w=u.size.x
	var h=u.size.y
	var s=minf(w/1280.,h/720.)
	var ink=Color("c2d6d0")
	var bright=Color("ebe0bc")
	var hand_font=u.press.hand
	var sub=25 if u.large else 21
	var n=28 if u.large else 24
	var tip="把光往水印上挪一挪。"
	if now>=0:tip="田昊    对对，就停这儿。晃一下！"
	if caught>=0:tip="停在"+NAME[caught]+"上，还是再照照？"
	if time>.0:tip=caption
	if now>=0 and (mask & (1<<now))!=0:tip=caption if time>.0 else "水面上    ·    "+NAME[now]
	u.draw_texture_rect(u.grad,Rect2(.0,h-161.*s,w,162.*s),false,Color(1.,1.,1.,.767))
	u.press.print_ink(u,tip,Vector2(.5*w,h-83.*s),n,bright,hand_font,1,3,w*.817)
	var keys="鼠标或方向键  移光      空格  晃一晃       F   搭把手"
	if caught>=0:keys="Tab   换一处      空格   晃水       E   留下"+NAME[caught]
	u.press.print_ink(u,keys,Vector2(.5*w,h-34.*s),sub,ink,hand_font,1,3,w*.799)
	u.press.print_ink(u,"X   先放下",Vector2(w-38.*s,h-34.*s),sub,ink,hand_font,2,2,w*.165)
