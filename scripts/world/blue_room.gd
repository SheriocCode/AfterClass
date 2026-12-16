extends RefCounted
# This room shares the old courtyard, sun, eyes and tape. Everything
# here is measured from the top step, looking into the house.
const DOOR=Vector3(-8.765,.235,-9.83)
const ORIGIN=Vector3(1710.,0.,0.)+DOOR
const POT=Vector3(4.492,.941,-1.018)
const PAN=Vector3(-4.228,.009,-1.711)
const CAGE=Vector3(-.353,1.151,-4.425)
const BLOCKS=[
	# Face and hinge returns at the portrait of Huanghuang.
	[-2.949,-.203,4.561,1.045],[3.458,-.196,5.531,1.038],
	[.528,-4.778,11.294,.184],[-4.963,-2.441,.189,4.762],[6.076,-2.455,.198,4.747],
	[-1.079,-3.832,.202,1.921],[-1.079,-.702,.202,1.466],
	[2.616,-2.461,1.647,.982],[4.492,-1.018,1.357,1.226],
	[4.391,-3.557,1.781,2.38],[1.963,-4.387,2.024,.694],
	[5.657,-1.012,.562,1.412],[-.35,-4.319,.727,.542],
	[-3.067,-4.296,3.517,.938],[-4.228,-1.711,.987,.976],
	[-4.362,-2.911,.769,.769],[-2.677,-.651,1.986,.785]]
var root
var parts={}
var threads=[]
var cooker
var froth
var water
var noise
var tube
var light
var fan=.0
var knots=.0
var silk=.0
var wind=.0
var previous_knock=.0

static func inside(world):
	var p=world-ORIGIN
	return p.x> -5.19 and p.x<6.38 and p.z<-.193 and p.z> -4.872

static func rise(x,z):
	if x< -13.861 or x> -2.949 or z< -14.792:return .0
	return .235*smoothstep(8.521,9.604,-z)

static func through(g,id):
	var p=g.player.position-ORIGIN
	if not id.begins_with("tile_") and id not in ["shade_tile","shade_grain"]:return not inside(g.player.position) or id=="screen_door"
	if not inside(g.player.position):return false
	var to=g.spots[id][0]-ORIGIN
	# The side room only looks through the one cut in the partition.
	if (p.x+1.079)*(to.x+1.079)<.0:
		var z=lerpf(p.z,to.z,(-1.079-p.x)/(to.x-p.x))
		if z> -1.436 or z< -2.794:return false
	return true

func build(g,v):
	if root:return
	var w=g.room
	root=w.load_set("BlueRoom08")
	v.root.add_child(root)
	root.position=DOOR
	for a in BLOCKS:v.wall(w,DOOR.x+a[0],DOOR.z+a[1],a[2],a[3])
	for p in root.find_children("*","MeshInstance3D",true,false):
		parts[p.name]=p
		p.visibility_range_end=21.7
		if p.name.begins_with("String"):threads.append(p)
	parts.SwingCage.position=CAGE
	parts.ThreeBlades.reparent(parts.SwingCage,false)
	parts.ThreeBlades.position=Vector3(0.,0.,.106)
	w.ink("二 〇 〇 一",.749,2.046,-4.544,.083,"eed69e",.0,.0,root)
	w.ink("七月",.749,1.866,-4.548,.122,"613522",.0,.0,root)
	for k in 31:
		var col="8f4029" if k%7 in [6,0] else "413834"
		w.ink(str(k+1),.526+(k%7)*.0735,1.657-floori(k/7.)*.084,-4.543,.053,col,.0,.0,root)
	var stamp=w.ink("○",.526+.0735*2,1.657-2.*.084,-4.536,.077,"ad3a2f",.0,.0,root)
	stamp.rotation.z=.11
	for i in 3:
		w.ink(["爷爷","二姑","拿走"][i],-2.765+.304*i,1.811,-4.357,.031,"5b4033",.0,.0,root).font=g.ui.press.hand
	w.ink("平",-4.747,1.711,-1.922,.043,"36261a",PI*.5,.0,root).font=g.ui.press.hand
	w.ink("黄   黄",-.696,.457,.346,.048,"322618",.0,.0,root).font=g.ui.press.hand
	var back=w.lamp(2.116,2.082,-.396,1.013,"ffe7c7",4.833,root)
	back.shadow_enabled=true
	back.shadow_bias=.028
	back.shadow_normal_bias=.45
	w.lamp(-3.1,1.91,-.381,.87,"ffe3b1",4.782,root)
	w.lamp(4.55,1.55,-.822,.48,"ffd09a",2.812,root)
	w.lamp(4.35,.544,-1.846,.117,"ff8f46",1.428,root)
	w.lamp(.067,1.768,-1.137,.287,"ffdcac",3.034,root)
	light=w.lamp(1.808,2.27,-2.411,.691,"fff4d4",5.668,root)
	froth=disc(POT+Vector3.UP*.061,.124,preload("res://shaders/steam_egg.gdshader"))
	cooker=froth.material_override
	water=disc(PAN+Vector3.UP*.613,.387,preload("res://shaders/rain_barrel.gdshader"))
	tube=water.material_override
	noise=AudioStreamPlayer3D.new()
	root.add_child(noise)
	noise.position=CAGE
	noise.unit_size=2.12
	noise.max_distance=9.116
	noise.bus=g.snd.air.bus
	preload("res://scripts/audio/stove_sounds.gd").make(g.snd)
	noise.stream=g.snd.bank.whir
	noise.volume_db=-25.

func disc(here,r,shader):
	var plane=PlaneMesh.new()
	plane.size=Vector2.ONE*2.*r
	var mat=ShaderMaterial.new()
	mat.shader=shader
	var node=MeshInstance3D.new()
	node.mesh=plane
	node.position=here
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	return node

func set_food(baked):
	cooker.set_shader_parameter("mixed",.0 if not baked else 1.)
	cooker.set_shader_parameter("cooked",.0 if not baked else 1.)
	cooker.set_shader_parameter("foam",.48)
	cooker.set_shader_parameter("scooped",.0)
	cooker.set_shader_parameter("stir",.0)
	froth.position=POT+Vector3.UP*(.102 if baked else .061)
	froth.scale=Vector3.ONE*(1.05 if baked else 1.)

func reset(g):
	set_food(g.read.has("tile_first"))
	if g.read.has("tile_first"):
		cooker.set_shader_parameter("foam",.85 if g.read.get("tile_foam",false) else .21)
		cooker.set_shader_parameter("spoon_xy",{"rim":Vector2(-.611,.124),"sister":Vector2(.58,-.056),"middle":Vector2.ZERO}[g.read.tile_first])
		cooker.set_shader_parameter("scooped",1.)
	tube.set_shader_parameter("centre",Vector2(.0,-.24))
	tube.set_shader_parameter("blow",.0)
	parts.WhiskPair.hide()
	parts.GrannySpoon.hide()
	parts.Spoonful.hide()
	parts.Steamer.visible=not g.read.has("tile_first")
	parts.Steamer.position=POT+Vector3.UP*.051
	parts.Steamer.rotation=Vector3.ZERO

func enter(g,v):
	build(g,v)
	reset(g)
	fan=.823 if g.read.get("tile_speed",0)>0 else .0
	silk=.0
	knots=.0
	previous_knock=.0
	if fan>.0 and not g.snd.silent and AudioServer.get_driver_name()!="Dummy":noise.play()

func leave():
	if noise:noise.stop()

func music(g):
	var speed=g.read.get("tile_speed",0)
	if speed and not g.snd.silent and not noise.playing and AudioServer.get_driver_name()!="Dummy":noise.play()
	if not speed and fan<=.006 and noise.playing:noise.stop()
	noise.volume_db=lerpf(-46.,-18.6,fan)
	noise.pitch_scale=.61+fan*.512

func move(g,time,dt,dusk):
	var step=g.player.position-ORIGIN
	var near=step.length_squared()<29.*29.
	root.visible=near
	if not near:
		if noise.playing:noise.stop()
		return
	var speed=g.read.get("tile_speed",0)
	fan=move_toward(fan,[.0,.547,.949][speed],dt*.658)
	music(g)
	wind+=dt*fan
	light.light_energy=.34+.564*dusk
	parts.SwingCage.rotation.y=-.124+.789*sin(wind*1.924)
	parts.ThreeBlades.rotation.z=wind*17.873
	var walker=g.girl.position-ORIGIN
	var touching=maxf(1.-smoothstep(.217,1.273,Vector2(step.x,step.z).length()),1.-smoothstep(.157,.82,Vector2(walker.x,walker.z).length()))
	previous_knock=maxf(.0,previous_knock-dt)
	if touching>.83 and previous_knock==.0:
		g.snd.fx("beadline",-21.,.973,ORIGIN+Vector3.UP*1.236)
		previous_knock=1.381
	silk=move_toward(silk,touching,(4.833 if touching>silk else 1.217)*dt)
	knots=move_toward(knots,1. if touching>.647 else .0,dt*1.81)
	for j in threads.size():
		var strand=threads[j]
		var delta=strand.position.x
		strand.rotation.z=signf(delta)*(.072+.61*silk)*(.796-absf(delta))+.054*sin(3.41*time+8.6*delta)*(.59+knots+.49*fan)
		strand.rotation.x=.012+.101*knots*sin(6.3*time+delta*.89)
	if not g.ui.game:
		tube.set_shader_parameter("travel",time)
		cooker.set_shader_parameter("travel",time)
