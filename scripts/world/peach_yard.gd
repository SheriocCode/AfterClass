extends RefCounted
# The alley and the yard have a common threshold. Keep the rain in local
# coordinates so the puddles stay put as the camera turns.
const P=Vector3(7040.,0.,0.)
const ENTRY=Vector3(-.067,.0,6.864)
const PASS=Vector3(.0,1.239,4.629)
const FLY=Vector3(.124,1.357,-3.922)
const WINDOW=Vector3(-1.924,1.132,-3.758)
const MUG=Vector3(-3.449,.897,-4.034)
const TABLE=Vector3(1.674,.744,-.781)
const CASE=Vector3(-2.147,.315,2.951)
const BIKE=Vector3(-3.371,.894,2.544)
const SEAT=Vector3(2.946,.0,-1.929)
const REST=[ENTRY,Vector3(-.562,.0,1.784),Vector3(-1.892,.0,-2.462),Vector3(1.663,.0,.935)]
const LOOK=[Vector3(.147,1.433,-3.859),FLY,WINDOW,TABLE]
var running=false
var parts={}
var root
var keep=[]
var day=false
var age=.0
var amber=[]
var warm
var shelf
var sun
var ground=ShaderMaterial.new()
var print_on_page
var old_page
var date
var mug_water
var fruit=[]
var spoon_heads=[]
var fruit_start=[]
var spoon_start=[]
var bowl_mark
var main_light
var alone=false

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("PeachYard08")
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	g.add_child(root)
	root.position=P
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	w.solid(P.x,-.123,1.077,15.811,.235,13.61)
	for a in [[.0,7.539,15.358,.188],[.0,-4.006,10.04,.411],[-4.825,.012,.29,9.371],[4.846,.012,.28,9.344],
			[-4.278,4.662,6.307,.218],[4.278,4.662,6.307,.218],[1.223,4.227,.391,1.511],[-1.233,4.227,.395,1.511],
			[7.514,6.01,.318,3.488],[-7.514,6.01,.318,3.488],[-3.38,2.538,.683,1.766],[-2.143,2.954,.412,.356],
			[-3.726,-2.725,1.283,1.044],[-2.084,-3.73,1.792,.609],[.926,-3.645,.209,.219],[3.912,2.921,1.006,1.516],
			[.655,2.074,.122,.117],[.658,-3.03,.123,.127],[4.313,2.01,.131,.124],[4.238,-2.732,.313,.805],
			[1.677,-.781,1.759,1.143],[2.071,.378,1.138,.332],[1.212,-1.841,.653,.344],[.355,-.96,.403,.649],
			[-4.15,.133,.306,4.065],[4.147,-2.399,.382,.867],[2.724,4.123,1.379,.359],[-1.982,4.118,.946,.41]]:
		w.solid(P.x+a[0],1.4,a[1],a[2],2.899,a[3])
	ground.shader=preload("res://shaders/under_vines.gdshader")
	parts.YardSurface.material_override=ground
	for i in range(7):
		var part=parts["Fruit"+str(i)]
		fruit.append(part)
		fruit_start.append(part.transform)
	for part in [parts.SmallSpoon,parts.TeaSpoon]:
		spoon_heads.append(part)
		spoon_start.append(part.transform)
	inscribe(g,w)
	lighting(w)
	root.hide()

func inscribe(g,w):
	var pen=g.ui.press.hand
	for item in [[1.272,1.361,4.984,"喜  居  宝  地  千  年  旺"],[-1.272,1.361,4.984,"福  照  家  门  万  事  兴"],
			[.988,1.302,-4.133,"日  丽  风  和  春  浩  荡"],[-.74,1.302,-4.133,"花  香  鸟  语  景  怡  人"]]:
		w.ink(item[3].replace("  ","\n"),item[0],item[1],item[2],.127 if item[2]>.0 else .112,"442627",.0,.0,root).font=pen
	w.ink("出  入  平  安",.0,2.532,5.128,.128,"4f281f",.0,.0,root).font=pen
	w.ink("春  满  人  间",.124,2.69,-4.127,.118,"4e2921",.0,.0,root).font=pen
	w.ink("后 巷    6 号",2.236,1.52,4.792,.097,"dddbbd",.0,.0,root)
	w.ink("东  户",1.25,2.27,-4.126,.079,"ded9b8",.0,.0,root)
	w.ink("黄  桃",.0,.102,.089,.027,"9f3927",.0,.0,parts.Preserves).font=pen
	w.ink("糖水罐头",.0,.069,.089,.017,"46523c",.0,.0,parts.Preserves)
	w.ink("秋兰",.0,.049,.052,.021,"9c392b",.0,.0,parts.OldMug).font=pen
	w.ink("暑假作业",-2.483,1.207,-3.909,.024,"3c5046",.0,-PI*.5,root)
	# An envelope kept in the spine. The emulsion is supplied at runtime.
	w.box(WINDOW.x-.151,1.131,WINDOW.z,.187,.002,.238,"b5a380",root,Vector3(.0,.057,.0))
	w.box(WINDOW.x-.148,1.134,WINDOW.z,.186,.002,.231,"d6c7a4",root,Vector3(.0,.057,.0))
	w.ink("职工夜校",WINDOW.x-.151,1.137,WINDOW.z-.058,.028,"864638",.057,-PI*.5,root).font=pen
	w.ink("学员证",WINDOW.x-.151,1.138,WINDOW.z-.005,.019,"884838",.057,-PI*.5,root)
	w.ink("吴 秋 兰",WINDOW.x-.151,1.138,WINDOW.z+.061,.024,"39443e",.057,-PI*.5,root).font=pen
	old_page=w.ink("同   学",WINDOW.x-.159,1.139,WINDOW.z+.143,.022,"364e57",.057,-PI*.5,root)
	old_page.font=pen
	date=w.ink("二〇〇一年  七月",WINDOW.x+.152,1.137,WINDOW.z+.141,.02,"364853",-.034,-PI*.5,root)
	date.font=pen
	var paper=g.studio.land.print_plane(root,WINDOW+Vector3(.151,.004,-.023),Vector2(.192,.24),Vector3(-PI*.5,-.064,0))
	var mat=StandardMaterial3D.new()
	mat.roughness=.994
	mat.albedo_color=Color("ece9d6")
	paper.material_override=mat
	print_on_page=g.studio.land.print_plane(paper,Vector3(.0,.0,.002),Vector2(.178,.222),Vector3.ZERO)
	mat=mat.duplicate()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("b7b8af")
	print_on_page.material_override=mat
	mug_water=w.oval(.0,.077,.0,.09,.014,.091,"d6ab53",parts.OldMug)
	bowl_mark=w.ink("留  给  妈",1.684,.747,-.932,.021,"5e3e29",.011,-PI*.5,root)
	bowl_mark.font=pen

func lighting(w):
	sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.shadow_enabled=true
	sun.shadow_normal_bias=.322
	sun.shadow_bias=.051
	sun.directional_shadow_max_distance=23.
	for item in [[.119,2.343,-3.511,1.922,"ffcb8f",5.024],[-2.277,1.688,-3.687,.819,"ffda95",3.855],
			[2.407,1.718,-3.708,.558,"ffe4a5",2.788],[-.087,2.25,4.163,.558,"ffdfa5",3.294]]:
		var light=w.lamp(item[0],item[1],item[2],item[3],item[4],item[5],root)
		amber.append([light,item[3]])
	warm=w.lamp(1.443,2.146,-.621,.911,"ffdfa2",4.231,root)
	shelf=w.lamp(-2.054,1.737,-3.219,.447,"ffedc5",2.416,root)
	main_light=w.lamp(-1.626,3.801,.695,.717,"c8e3f2",7.067,root)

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
	g.girl.feeling=.48
	g.girl.following=true
	g.girl.position=P+SEAT
	g.girl.rotation.y=-.947
	g.girl.update_contact()
	g.focusing=false
	g.late=true
	running=true
	root.show()
	var e=g.room.env
	keep=[g.eye.far,e.fog_light_energy,e.fog_sun_scatter,e.fog_density,e.ambient_light_color,e.ambient_light_energy,e.background_color,e.fog_light_color]
	g.eye.far=86.
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.hint_time=.0
	g.snd.air.volume_db=-27.
	g.snd.hum.volume_db=-44.
	age=.0
	alone=false
	var at=g.read.get("peach_at",0)
	g.place(P+REST[at],P+LOOK[at])
	relight(g,g.read.get("photo_for")=="glass")
	display(g)
	tick(g,.0)

func relight(g,morning):
	day=morning
	var e=g.room.env
	e.background_color=Color("a7c0c1") if day else Color("97a0ac")
	e.fog_light_color=Color("c0ceca") if day else Color("a5a6b6")
	e.fog_light_energy=.618 if day else .456
	e.fog_sun_scatter=.075
	e.fog_density=.023 if day else .029
	e.ambient_light_color=Color("c2ccdb") if day else Color("96b0d2")
	e.ambient_light_energy=.541 if day else .497
	ground.set_shader_parameter("sun",1. if day else .0)
	g.ui.lens.set_shader_parameter("cold",.085 if day else .206)
	sun.rotation_degrees=Vector3(-38.,31.,.0) if day else Vector3(-18.,-39.,.0)
	sun.light_energy=1.034 if day else .472
	sun.light_color=Color("fff0bf") if day else Color("fec491")
	for item in amber:item[0].light_energy=item[1]*(.154 if day else 1.)
	main_light.light_energy=.842 if day else .542
	warm.light_energy=.716 if day else .997
	shelf.light_energy=.541 if day else .332
	g.ui.date_card="后巷    ·    2001 年 7 月 "+str((29 if g.read.has("north_shift") else 26)+int(day))+" 日    "+("早上" if day else "傍晚")
	g.ui.date_time=4.526

func display(g):
	var r=g.read
	var have=r.has("photo_given")
	print_on_page.get_parent().visible=have
	if have:print_on_page.material_override.albedo_texture=g.studio.picture(r.photo_roll[r.photo_given],true)
	date.text="二〇〇一年  七月" if have else "今年这一张呢"
	for i in range(7):fruit[i].transform=fruit_start[i]
	for i in range(2):spoon_heads[i].transform=spoon_start[i]
	var third=r.has("peach_mug")
	lights(g)
	parts.Preserves.visible=not r.has("peach_jar")
	parts.BottleCap.visible=not r.has("peach_jar")
	old_page.visible=r.has("peach_name")
	old_page.text="同   学" if r.get("peach_name")=="school" else "我   妈"
	parts.OldMug.position=TABLE+Vector3(.0,.0,-.306) if third else MUG
	bowl_mark.visible=third
	mug_water.visible=third
	if r.has("peach_portions"):g.peach.Bowls.plate(self,r.peach_portions)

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

func tick(g,dt):
	age+=dt
	ground.set_shader_parameter("age",age)
	var at=g.player.position-P
	var her=g.girl.position-P
	ground.set_shader_parameter("walker",Vector2(at.x,at.z))
	ground.set_shader_parameter("other",Vector2(her.x,her.z))
	g.girl.visible=not alone and at.distance_to(her)>.573
	parts.InTheBreeze.position.x=.026*sin(age*1.126)+.021*sin(age*1.937)
	parts.Canopy.position.x=.035*sin(age*.936)

func lights(g):
	var off=g.read.get("peach_dark",false)
	for item in amber:item[0].light_energy=item[1]*(.154 if day else 1.)*(.089 if off else 1.)

func visible(p,id):
	if id=="peach_notice":return p.z>4.748
	if id=="peachyard":return p.z<4.512
	if id=="peach_mug":return p.x> -3.225
	return p.z<4.737

func route(p,at):
	var here=at-P
	if (p.z>4.627)!=(here.z>4.627):
		return P+PASS+Vector3(.0,.0,-.869 if p.z>4.627 else .813)
	if here.z<-.127 and p.z>1.73 and p.x>.45:return P+Vector3(-.393,1.279,1.468)
	return at
