extends RefCounted
# Eve06 and the new porch share a threshold. The same pieces stay in sight
# from the kang when the family goes indoors.
const P=Vector3(2300.,.0,.0)
const GATE=Vector3(-4.125,1.489,-8.757)
const CUP=Vector3(5.921,.925,-7.539)
const BANK=Vector3(5.976,.724,-7.99)
const MAN=Vector3(-1.06,0.,-7.656)
const OVEN=Vector3(1.136,.0,-5.269)
const PAN=Vector3(-4.924,.955,-3.472)
const BRUSH=Vector3(-6.055,.897,-8.513)
const COALS=["CoalBase","CoalBelly","CoalCrown"]
const LAYERS=["StewRoots","StewCurds","StewGreens","StewSlices"]
const BOWLS=[Vector3(-5.597,.854,-3.655),Vector3(-6.013,.854,-3.648),Vector3(-5.835,.854,-3.281)]
const FOLD=["门迎春夏秋冬福","户纳东西南北财"]
const WORDS=["出入平安","阖家欢乐"]
var root
var parts={}
var initial={}
var horizontal
var hearth
var soft
var tilt=.0
var ride=false
var ladle
var dish=[]
var shadows=[]
var outdoors=false
var meal=false
var time=.0
var brush
var ember
var heat
var hat
var scatter=[]
var small_lamps=[]

func build(g):
	if root:return
	var w=g.room
	hearth=g.eve
	root=w.load_set("SnowCourt08")
	hearth.root.add_child(root)
	for node in root.find_children("*","MeshInstance3D",true,false):parts[node.name]=node
	for id in COALS:
		parts[id]=hearth.pieces[id]
		parts[id].material_override=hearth.bank_fire
	for id in parts:initial[id]=parts[id].transform
	var hand=g.ui.press.hand
	w.ink("北巷", -2.626,1.425,-9.246,.065,"dcd4ba",0,0,root).font=hand
	w.ink("12", -2.626,1.348,-9.246,.081,"e0d8bd",0,0,root).font=g.ui.press.narrow
	for i in 2:
		for j in 7:
			var offset=Vector3(.005*sin(j*3.1+i),.732-j*.243,.009)
			w.ink(FOLD[i][j],offset.x,offset.y,offset.z,.161,"2f211d",0,0,parts["Verse"+str(i)]).font=hand
			if j<5:w.ink(["岁岁平安日","年年如意春"][i][j],2.232+(2*i-1)*.844,2.212-j*.416,-2.642,.142,"312520",PI,0,root).font=hand
	horizontal=w.ink("出 入 平 安",.0,.0,.01,.159,"291e1b",0,0,parts.Verse2)
	horizontal.font=hand
	w.ink("吉   祥   如   意",2.235,2.694,-2.642,.145,"311f1c",PI,0,root).font=hand
	w.ink("福",.343,1.796,-.164,.295,"281f1b",PI,0,hearth.pieces.EveWest).font=hand
	var square=MeshInstance3D.new()
	square.mesh=QuadMesh.new()
	square.mesh.size=Vector2(.376,.376)
	square.material_override=StandardMaterial3D.new()
	square.material_override.albedo_color=Color("9c3425")
	square.material_override.roughness=1.
	hearth.pieces.EveWest.add_child(square)
	square.position=Vector3(.343,1.799,-.157)
	square.rotation=Vector3(.0,PI,PI*.25)
	ember=w.lamp(CUP.x,CUP.y,CUP.z,.0,"ffd594",1.026,root)
	brush=parts.PasteBamboo
	hat=parts.Decoy
	ladle=parts.EveLadle
	heat=w.lamp(-5.092,1.923,-3.492,.218,"ffbd72",3.526,root)
	soft=w.lamp(-4.221,2.364,-7.114,.0,"ffb276",4.726,root)
	small_lamps.append(w.lamp(6.211,1.725,-4.113,.211,"d8dedc",5.843,root))
	small_lamps.append(w.lamp(-.839,2.26,-6.435,.071,"eadcbf",3.943,root))
	w.solid(P.x,-.118,-6.041,16.521,.236,7.603)
	for q in [[-7.734,-6.06,.317,7.932],[7.734,-6.06,.317,7.932],[.0,-9.453,16.37,.369],[.0,-2.546,16.821,.286],
		[2.231,-2.672,1.842,.378],[-2.139,-4.53,.447,.448],[4.398,-7.866,.492,.461],[-5.038,-6.18,.421,.409],
		[-4.125,-9.016,2.36,.568],[-6.16,-8.501,1.371,.709],[-5.221,-3.472,2.369,.924],
		[-7.022,-5.794,.566,1.483],[-1.06,-7.656,.815,.762],[1.136,-5.269,1.044,1.034],[.694,-6.411,.507,.523],
		[5.994,-7.637,3.048,1.029]]:
		w.solid(P.x+q[0],1.324,q[1],q[2],2.837,q[3])
	for i in 3:
		var tip=parts.StewRoots.duplicate()
		root.add_child(tip)
		tip.scale=Vector3(.481,.56,.481)
		tip.position=BOWLS[i]
		dish.append(tip)
	for i in 23:
		var dot=parts.Thaw.duplicate()
		dot.scale=Vector3.ONE*.213
		root.add_child(dot)
		scatter.append(dot)
	soften()
	hearth.motes(Vector3(-4.924,.998,-3.473),0,36,Vector2(.126,.252))

func soften():
	for v in [[MAN,.682,.518],[OVEN,.828,.815],[Vector3(.692,.0,-6.417),.313,.319],[Vector3(5.986,.0,-7.432),1.586,.69]]:
		var n=MeshInstance3D.new()
		n.mesh=SphereMesh.new()
		n.mesh.radial_segments=22
		n.mesh.rings=5
		n.scale=Vector3(v[1]*2.,.004,v[2]*2.)
		n.material_override=StandardMaterial3D.new()
		n.material_override.albedo_color=Color("49374136")
		n.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		n.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.position=v[0]+Vector3.UP*.004
		root.add_child(n)
		shadows.append(n)

func snow_height(k):
	# k is the cumulative distance rolled in two batches, measured in armfuls.
	var foot=clampf(k/6.,.136,1.)
	var head=clampf((k-6.)/4.,.0,1.)
	parts.SnowBody.scale=Vector3.ONE*foot
	parts.SnowBody.position.y=foot*.374-.016
	parts.SnowHead.visible=head>.0
	parts.SnowHead.scale=Vector3.ONE*maxf(.05,head)
	parts.SnowHead.position=MAN+Vector3(.0,.752+.261*head,.0)
	shadows[0].visible=k>=1.
	shadows[0].scale=Vector3(1.364*foot,.004,1.036*foot)
	parts.TwigArms.visible=k>=10.

func cap(style):
	parts.PailHat.visible=style=="pail"
	parts.SistersCap.visible=style=="knit"
	parts.PailHat.rotation.z=-.088
	parts.SistersCap.rotation.z=.062

func verses(steps,word):
	for i in 3:
		parts["Rice"+str(i)].hide()
		parts["Verse"+str(i)].visible=i<steps
	horizontal.text=" ".join(WORDS[int(word=="family")].split())

func coals(steps):
	for j in 3:
		var part=parts[COALS[j]]
		part.position=Vector3.ZERO
		part.visible=j<steps

func reset(r):
	for id in parts:parts[id].transform=initial[id]
	for item in scatter:item.hide()
	tilt=.0
	ride=false
	parts.KnittedPalm.hide()
	parts.GrandpasBack.hide()
	parts.EmberBlue.hide()
	parts.EmberRed.hide()
	parts.SnowCup.visible=meal
	ember.light_energy=.0
	brush.show()
	parts.Thaw.hide()
	parts.CoalBlock.hide()
	hat.position=Vector3(6.025,.698,-7.814)
	hat.visible=not meal
	for s in LAYERS:parts[s].show()
	var bowls=r.get("yard_bowls",[])
	for i in 3:
		dish[i].visible=i<bowls.size()
		if dish[i].visible:dish[i].mesh=parts[LAYERS[bowls[i]]].mesh
	snow_height(r.get("yard_roll",0))
	cap(r.get("yard_hat",""))
	verses(r.get("yard_pastes",0),r.get("yard_word","peace"))
	coals(3 if meal else r.get("yard_rows",0))
	brush.rotation=Vector3(.496,.04,-.258)
	ladle.rotation.y=2.438

func dress(g,id):
	build(g)
	outdoors=id in ["northyard","yardmeal"]
	meal=id in ["firelight","yardmeal","midnight"]
	hearth.sun.directional_shadow_max_distance=17.439 if outdoors else 8.689
	hearth.pose.clear()
	time=.0
	reset(g.read)
	if not outdoors:return
	g.snd.air.volume_db=-24. if not meal else -27.
	if meal:
		g.place(P+Vector3(2.226,.0,-3.62),P+Vector3(-1.24,1.052,-6.894))
		hearth.opening=true
		hearth.opened=1.
		g.ui.date_card="北巷    ·    奶奶喊了第二遍"
	else:
		g.place(P+Vector3(-3.326,.0,-7.781),P+Vector3(.908,1.379,-3.414))
		g.ui.date_card="北巷    ·    除夕下午      雪刚小了点儿"
	g.ui.date_time=3.44

func tick(g,dt):
	time+=dt
	if hearth.lit and not meal:
		meal=true
		coals(3)
		hat.hide()
		parts.SnowCup.show()
	var dusk=hearth.dusk
	if outdoors:
		hearth.sun.light_energy=.966-.787*dusk
		g.room.env.ambient_light_energy=.553-.228*dusk
		g.room.env.fog_density=.029+.011*dusk
		g.ui.lens.set_shader_parameter("cold",.121+dusk*.065)
		g.room.env.background_color=Color("c3c6c7").lerp(Color("35496a"),dusk)
		g.room.env.fog_light_color=Color("b9b7ad").lerp(Color("4b5062"),dusk)
	soft.light_energy=.424+.544*dusk
	heat.light_energy=.253+1.28*dusk
	small_lamps[0].light_energy=.184+.397*dusk
	small_lamps[1].light_energy=.166+.179*dusk
	if parts.GrandpasBack.visible:
		tilt=move_toward(tilt,1. if ride else .0,dt*1.44 if g.bob else 1.)
		var over=Vector3(-.096*tilt,.0,.0)
		var transform=g.eye.global_transform
		parts.GrandpasBack.global_transform=transform*Transform3D(Basis(Vector3.FORWARD,.093+.206*tilt),Vector3(.021,-.109,-.385)+over)
	if not meal and not g.ui.game:
		hat.position.y=.682+.133*maxf(.0,sin(time*2.727))
		hat.rotation.z=sin(time*2.)*.127
