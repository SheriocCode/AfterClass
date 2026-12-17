extends RefCounted
# The two turns inside the doorway keep the wet and dry sides separate.
const P=Vector3(6790.,0.,0.)
const FIRST=Vector3(-1.087,.923,-2.854)
const TRAY=Vector3(4.068,.912,-3.94)
const RACK=Vector3(5.208,1.557,-2.445)
const LENS=Vector3(-1.048,1.129,-.604)
const BAG=Vector3(-3.234,1.194,2.963)
const ENTRY=Vector3(-.181,0.,3.382)
const LOUNGE=Vector3(2.435,.0,1.996)
const WET=Vector3(3.585,.0,-2.638)
const DRY=Vector3(-1.298,.0,.678)
const TURNS=[Vector3(4.428,1.21,1.786),Vector3(4.412,1.21,.291),Vector3(2.443,1.21,.297),Vector3(2.443,1.21,-1.438)]
const REST=[ENTRY,DRY,WET]
const LOOK=[Vector3(-1.211,1.362,-1.745),LENS,TRAY]
const HOT=["photo_tray","photo_strip","photo_head","photo_shelf","photo_clip","photo_drain","photo_clock"]
var running=false
var root
var parts={}
var keep=[]
var warm
var fill
var clock
var shade=ShaderMaterial.new()
var lamp
var bulb
var white
var outside=[]
var dark=[]
var time=.0
var hero=true
var shoulders=-1.
var tray_pose
var reflector
var sky
var date
var window_pic
var wet_pic
var liquid

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Xiangyang08")
	g.add_child(root)
	root.position=P
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	w.solid(P.x,-.111,.0,11.46,.217,10.08)
	for a in [[.069,4.637,11.,.152],[.073,-4.566,11.,.154],[-5.36,.0,.161,9.228],[5.511,.0,.174,9.228],
			[-4.882,2.129,.832,4.405],[-3.33,2.213,.941,3.883],[-4.026,3.892,1.152,1.033],[-3.997,.23,1.223,.386],
			[5.087,2.636,.849,1.583],[3.346,4.035,2.702,.736],
			[-1.044,-3.861,2.809,1.244],[-1.062,-2.849,1.427,.771],[-1.966,-2.41,.568,.589],
			[-2.525,-1.744,.76,.941],[-4.348,-3.159,1.101,.856],[-4.614,-1.198,.794,1.047],[.439,-2.009,.619,.583],[-1.049,-.664,.478,.742],
			[1.518,-1.774,.186,5.811],[2.717,1.051,2.548,.229],[5.321,1.08,.724,.218],[4.397,-.412,2.261,.19],
			[3.524,-4.068,3.96,1.323],[5.27,-2.116,.435,2.863]]:
		w.solid(P.x+a[0],1.553,a[1],a[2],3.147,a[3])
	shade.shader=preload("res://shaders/photo_table.gdshader")
	parts.SweptCloth.material_override=shade
	reflector=parts.EnamelBounce.transform
	tray_pose=parts.DevelopingTray.transform
	decorate(g,w)
	lighting(w)
	frames()
	on_reverse(g,w)
	root.hide()

func decorate(g,w):
	var pen=g.ui.press.hand
	w.ink("向  阳  照  相  馆",-2.888,2.983,4.51,.295,"6f3527",PI,0,root)
	w.ink("冲印    放大    婚庆录像",3.542,2.994,4.511,.178,"51402f",PI,0,root)
	w.ink("营 业 中",-.213,1.746,4.48,.119,"f0d8ad",PI,0,root).rotation.z=-.064
	w.ink("暗   房",2.745,2.378,1.121,.232,"522c20",.0,.0,root)
	w.ink("有人的时候先叫一声",2.773,2.063,1.122,.089,"743d2c",.0,.0,root).font=pen
	w.ink("县 中     校 庆",-3.317,1.723,4.494,.131,"f4c87a",PI,.0,root)
	w.ink("二 〇 〇 一",-3.331,1.516,4.49,.107,"e9c58c",PI,.0,root)
	w.ink("取 件 处",-2.842,.459,2.972,.144,"dfbc7d",PI*.5,.0,root)
	w.ink("向  阳     收 片 单",-3.269,.953,2.348,.027,"773728",-.116,-PI*.5,root)
	w.ink("二 寸  六 张",3.232,.954,-3.914,.036,"5a3726",.17,-PI*.5,root)
	for i in range(5):
		var mark=w.ink("高二   "+["一","二","三","四","五"][i]+" 班",-4.461,.664,3.733-.796*i,.035,"4d3a27",PI*.5,.0,root)
		mark.font=pen
	var sign=w.ink("梳 子 用 完 请 放 回 原 处",5.246,1.292,2.917,.026,"643127",-PI*.5,.0,root)
	sign.font=pen
	date=w.ink("",2.426,1.449,1.191,.182,"443632",.0,.0,root)
	w.box(2.438,1.531,1.148,.979,.758,.03,"ceb88d",root)
	w.ink("二〇〇一年    七月",2.432,1.741,1.187,.091,"7d291f",.0,.0,root)
	w.ink("片    号",3.951,1.257,-4.43,.077,"c1b595",.0,.0,root)
	w.ink("熄 灯 后 再 掀 帘",3.391,1.233,-.547,.073,"ecbfa6",PI,.0,root)
	w.ink("底 片 勿 折",-.502,1.239,-4.47,.12,"6c3c27",.0,.0,root)
	w.ink("请把底片交给本人",-.821,2.588,-4.467,.147,"745440",.0,.0,root)
	# The small sheet over the light table is visible long before anyone sits down.
	w.box(.934,1.667,-4.458,.653,1.042,.028,"dfd4ab",root)
	for i in range(3):
		w.ink(["一寸两元","不许替同学","领相片"][i],.937,1.953-.255*i,-4.423,.096,"733e37",.0,.0,root).font=pen
	w.ink("冷   饮",.0,2.755,14.372,.32,"f3ce98",PI,.0,root)
	w.ink("河 湾 合 作 商 店",-5.231,2.742,14.38,.262,"efdb9d",PI,.0,root)
	w.ink("面 食 馆",5.218,2.742,14.38,.293,"ffe0af",PI,.0,root)
	for item in [[3.549,3.872],[-3.095,4.352],[.385,2.354]]:
		var pane=MeshInstance3D.new()
		root.add_child(pane)
		pane.mesh=QuadMesh.new()
		pane.mesh.size=Vector2(item[1],1.935)
		pane.position=Vector3(item[0],1.76,4.671)
		pane.rotation.y=PI
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pane.material_override=ShaderMaterial.new()
		pane.material_override.shader=preload("res://shaders/porter_glass.gdshader")

func lighting(w):
	sky=DirectionalLight3D.new()
	root.add_child(sky)
	sky.rotation_degrees=Vector3(-18.,-24.,.0)
	sky.shadow_enabled=true
	sky.shadow_normal_bias=.285
	sky.shadow_bias=.055
	sky.directional_shadow_max_distance=32.
	sky.light_energy=.948
	sky.light_color=Color("ffda9f")
	for x in [-3.312,2.859]:
		outside.append(w.lamp(x,2.628,2.995,1.39,"fff0be",5.926,root))
		outside.append(w.lamp(x,1.847,4.063,.827,"d5e6d9",3.621,root))
	warm=w.lamp(-2.234,1.844,-1.563,1.213,"ffdfb2",3.278,root)
	fill=w.lamp(.108,1.474,-1.976,.472,"cae0eb",2.704,root)
	lamp=w.lamp(-1.408,2.571,.103,.683,"ffebc8",4.185,root)
	white=w.lamp(3.974,2.364,-2.768,.0,"f3e9c9",3.801,root)
	bulb=w.lamp(4.808,1.919,-3.337,2.785,"e3492a",3.497,root)
	for a in [[2.488,1.47,-3.472,.844,"eb6936",1.929],[2.354,2.313,-.138,.793,"f17448",2.153],[4.841,1.877,-1.969,.613,"ff5739",2.681]]:
		dark.append(w.lamp(a[0],a[1],a[2],a[3],a[4],a[5],root))
	clock=parts.ProofTimer

func enter(g):
	build(g)
	g.last_bus.off()
	g.term.street.hide()
	g.room.hide()
	g.mist.hide()
	g.dad.hide()
	g.dad.following=false
	g.girl.show()
	g.girl.stand(true)
	g.girl.carry(false)
	g.girl.hold_item=""
	g.girl.feeling=.426
	g.girl.following=true
	g.girl.position=P+LOUNGE
	g.girl.rotation.y=-.928
	g.girl.update_contact()
	g.focusing=false
	g.late=true
	running=true
	root.show()
	var e=g.room.env
	keep=[g.eye.far,e.fog_light_energy,e.fog_sun_scatter,e.fog_density,e.ambient_light_color,e.ambient_light_energy,e.background_color,e.fog_light_color]
	e.background_color=Color("cab794")
	e.fog_light_color=Color("c5aa84")
	e.fog_light_energy=.594
	e.fog_sun_scatter=.031
	g.eye.far=79.
	g.ui.lens.set_shader_parameter("cold",.096)
	g.ui.lens.set_shader_parameter("fright",.0)
	date.text="廿九　 日" if g.read.has("north_shift") else "廿六　 四"
	g.ui.date_card="向阳照相馆    ·    2001 年 7 月 "+("29" if g.read.has("north_shift") else "26")+" 日"
	g.ui.date_time=4.31
	g.ui.hint_time=.0
	g.snd.air.volume_db=-32.
	g.snd.hum.volume_db=-43.
	# The strip is in its sleeve now. A visitor comes through the front door.
	var at=0 if g.read.has("photo_given") else g.read.get("photo_at",0)
	g.place(P+REST[at],P+LOOK[at])
	time=.0
	shoulders=-1.
	position_sitters(.0,.0,.389,true,true,.0)
	tick(g,.0)

func leave(g):
	if not running:return
	running=false
	g.girl.following=false
	g.girl.hide()
	root.hide()
	g.eye.far=keep[0]
	var e=g.room.env
	e.fog_light_energy=keep[1]
	e.fog_sun_scatter=keep[2]
	e.fog_density=keep[3]
	e.ambient_light_color=keep[4]
	e.ambient_light_energy=keep[5]
	e.background_color=keep[6]
	e.fog_light_color=keep[7]
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.focusing=false

func position_sitters(x,turn,separation,dressed,flower,reflect):
	var first=Vector3(FIRST.x+.039+x,FIRST.y,FIRST.z)
	var second=first+Vector3(separation,.0,-.023)
	shade.set_shader_parameter("first",Vector2(first.x+1.048,first.z+3.714))
	shade.set_shader_parameter("second",Vector2(second.x+1.048,second.z+3.714))
	shade.set_shader_parameter("glint",reflect)
	parts.FirstSitter.position=first
	parts.FirstSitter.rotation.y=turn
	parts.PaperCollar.position=first
	parts.PaperCollar.visible=dressed
	parts.SecondSitter.position=second
	parts.SunflowerStem.position=second
	parts.SunflowerStem.visible=flower
	parts.EnamelBounce.transform=reflector
	parts.EnamelBounce.rotation.y+=reflect*1.32
	fill.light_energy=lerpf(.092,1.192,(reflect+1.)*.5)

# The two sitters stand in for the classmates when Wang Jie has no film.
func pair():
	var lean=smoothstep(.0,.65,shoulders)
	var separation=lerpf(.291,.158,lean)
	position_sitters(-.079-(separation-.158)*.79,lean*.28,separation,true,true,.21)

func tick(g,dt):
	time+=dt
	if shoulders>.0 and shoulders<.65:
		shoulders=minf(.65,shoulders+dt)
		pair()
	var at=g.eye.global_position-P
	var inside=(1.-smoothstep(-.31,1.02,at.z))*smoothstep(1.58,2.214,at.x)
	var e=g.room.env
	e.ambient_light_color=Color("c9cdd7").lerp(Color("8f483c"),inside)
	e.ambient_light_energy=lerpf(.453,.172,inside)
	e.fog_density=lerpf(.014,.026,inside)
	for light in outside:light.visible=inside<.92
	sky.visible=inside<.96
	warm.visible=inside<.92
	fill.visible=inside<.92
	lamp.visible=inside<.92
	clock.rotation.z=-time*.1047
	parts.FanCage.rotation.y=PI*.5+.56*sin(time*.592)
	parts.FanWheel.rotation=Vector3(.0,parts.FanCage.rotation.y,time*13.59)
	g.girl.visible=hero and inside<.9 and not g.focusing

func approached(p,id):
	if id in HOT:return p.x>1.699 and p.z< -.438
	if id=="photo_date":return p.x>1.035 and p.z>1.13
	if id=="photo_mirror":return p.x>3.099 and p.z>1.32
	if p.x>1.501 and p.z<1.094:return false
	return p.z>.007 if id in ["studio","photo_negative","photo_film"] else true

func route(p,dest):
	var goal=dest-P
	var to_lab=goal.z<-.662 and goal.x>1.646
	var to_shop=not to_lab
	if p.x<=1.532 and p.z<1.581 and to_lab:
		return P+Vector3(.36,1.241,2.203)
	if p.z>1.071 and to_lab:
		if absf(p.x-4.407)>.366:return P+TURNS[0]
		return P+TURNS[1]
	if p.z< -.435 and p.x>1.586 and to_shop:
		if p.x>2.981:return P+TURNS[3]
		return P+TURNS[2]
	if p.x>1.532 and p.z>-.44 and p.z<1.08:
		if to_lab:return P+(TURNS[2] if p.x>2.878 else TURNS[3])
		else:return P+(TURNS[1] if p.x<4.11 else TURNS[0])
	return dest

# Only the textures made from the player's roll are attached to the set.
func print_plane(parent,at,sz,rot):
	var photo=MeshInstance3D.new()
	photo.mesh=QuadMesh.new()
	photo.mesh.size=sz
	parent.add_child(photo)
	photo.position=at
	photo.rotation=rot
	photo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return photo

func mounted(at,sz):
	var paper=print_plane(root,at,sz,Vector3(.0,-PI*.5,.0))
	var mat=StandardMaterial3D.new()
	mat.roughness=.993
	mat.albedo_color=Color("efebd1")
	paper.material_override=mat
	var photo=print_plane(paper,Vector3(.0,.0,.002),sz*.925,Vector3.ZERO)
	mat=mat.duplicate()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("d5d8cc")
	photo.material_override=mat
	paper.hide()
	return photo

func frames():
	window_pic=mounted(Vector3(1.378,1.779,-.554),Vector2(.579,.724))
	wet_pic=mounted(RACK,Vector2(.26,.325))
	liquid=print_plane(parts.DevelopingTray,Vector3(.0,.041,.0),Vector2(.682,.498),Vector3(-PI*.5,.0,.0))
	liquid.material_override=ShaderMaterial.new()
	liquid.material_override.shader=preload("res://shaders/silver.gdshader")
	liquid.hide()

const Paste=preload("res://scripts/play/sample_wall.gd")
var tabs=[]
var backlines=[]
var signoff
func on_reverse(g,w):
	var card=parts.SampleVerso
	var pen=g.ui.press.hand
	w.ink("留",-.009,.229,-.164,.037,"f2dab1",-PI*.5,.0,card).font=pen
	w.ink("我哥长大了想干啥",-.01,.231,.032,.042,"553a28",-PI*.5,.0,card).font=pen
	for j in 4:
		var label=w.ink(Paste.NOTES[j],-.01,.133-.094*j,.0,.032,"644234" if j<3 else "84452c",-PI*.5,.0,card)
		label.font=pen
		backlines.append(label)
		tabs.append(parts["Gummed"+str(j)].transform)
	w.ink("答完再翻",-.009,-.254,.113,.028,"83553e",-PI*.5,.0,card).font=pen
	signoff=w.ink("我 下 班",1.363,1.403,-.433,.022,"572e24",-PI*.5,.0,root)
	signoff.font=pen

func panel(g,mask,slant,put,last=-1,elapsed=1.):
	var back=parts.SampleVerso
	var next=window_pic.get_parent()
	parts.StepStool.visible=g.ui.game==g.studio.paste and g.focusing
	back.visible=put<.494
	back.position=Vector3(1.379-put*.116,1.779-put*.473,-.554-put*.459)
	back.rotation.x=.113*put
	signoff.visible=g.read.has("photo_pasted") and put>.999
	next.visible=put>.494
	next.position=Vector3(1.378-(1.-put)*.183,1.779-(1.-put)*.213,-.554+(1.-put)*.758)
	next.rotation=Vector3(.0,-PI*.5,-slant*.0136)
	for j in 4:
		var strip=parts["Gummed"+str(j)]
		var free=(mask & (1<<j))!=0
		backlines[j].visible=free
		strip.transform=tabs[j]
		var peel=smoothstep(.0,.422,elapsed) if free and j==last else 1.
		strip.visible=not free or peel<.999 or put>.972
		if free and peel<.999:
			strip.rotation.z=.74*peel
			strip.position.x-=.073*peel
			strip.position.y+=.107*peel
		elif put>.972 and slant!=0:
			strip.position+=Vector3(.0,slant*.0014*Paste.POS[j].x,slant*.0013*Paste.POS[j].y)

func hang(g):
	var r=g.read
	for target in [window_pic,wet_pic]:
		var counter=target==window_pic
		var key="photo_given" if counter else "photo_keep"
		target.get_parent().visible=r.has(key)
		if not r.has(key):continue
		target.material_override.albedo_texture=g.studio.picture(r.photo_roll[r[key]],not counter)
		if not counter:target.material_override.albedo_color=Color("db9074")
	var hung=r.has("photo_given") and (r.get("photo_for")!="glass" or r.has("photo_pasted"))
	panel(g,r.get("photo_tabs",0),r.get("photo_turn",0) if hung else 0,1. if hung else .0)

func soak(tex):
	liquid.material_override.set_shader_parameter("exposed",tex)
	liquid.show()

func rock(amount,how,when):
	parts.DevelopingTray.rotation.z=-how*.063
	parts.DevelopingTray.position.y=tray_pose.origin.y+absf(how)*.019
	liquid.material_override.set_shader_parameter("bath",amount)
	liquid.material_override.set_shader_parameter("tilt",how)
	liquid.material_override.set_shader_parameter("tide",when)

func drain():
	parts.DevelopingTray.transform=tray_pose
	liquid.hide()
	liquid.material_override.set_shader_parameter("exposed",null)
