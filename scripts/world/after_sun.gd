extends RefCounted
# The same courtyard, late on the day of the trip. The seed head is a
# low dome, with three kinds of hulls planted on a pair of visible spirals.
const CENTRE=Vector3(-3.335,.885,-7.412)
const BOWL=Vector3(-3.381,.831,-6.871)
const HEARTH=Vector3(-3.328,.868,-8.487)
const SHUTTER=Vector3(-2.644,.483,13.376)
const SILL=Vector3(-6.151,1.035,-9.431)
const AMOUNT=351
const RADIUS=.212
var root
var parts={}
var block=[]
var shells=[]
var bench=preload("res://scripts/play/pick_luggage.gd").new()
var raised=[]
var loose=[]
var coals
var paper
var rubbing_card
var caption
var traced=PackedByteArray()
var flyers={}
var hidden=PackedByteArray()
var bowl=0

static func pos(k):
	var f=(k+.5)/AMOUNT
	var a=k*2.399963
	var r=sqrt(f)*RADIUS
	return Vector3(sin(a)*r,.008-.019*f,cos(a)*r)

func build(g,v):
	if root:return
	var w=g.room
	root=w.load_set("Husk08")
	v.root.add_child(root)
	for obj in root.find_children("*","MeshInstance3D",true,false):parts[obj.name]=obj
	bench.load_bench(w,self,v)
	for name in ["HuskBrown0","HuskBrown1","HuskBrown2"]:
		var model=parts[name]
		model.hide()
		var item=MultiMeshInstance3D.new()
		var batch=MultiMesh.new()
		batch.transform_format=MultiMesh.TRANSFORM_3D
		batch.mesh=model.mesh
		batch.instance_count=ceili(AMOUNT/3.)
		item.multimesh=batch
		item.material_override=w.enamel
		root.add_child(item)
		shells.append(batch)
	for k in AMOUNT:
		var f=(k+.5)/AMOUNT
		var a=k*2.399963
		var offset=pos(k)
		raised.append(Transform3D(Basis.from_euler(Vector3(-.31-f*.061,a,.097*sin(k))),CENTRE+offset))
		var d=fmod(k*.02698,.998)
		var end=BOWL+Vector3(sin(a)*sqrt(d)*.118,.006-.015*d+f*.036,cos(a)*sqrt(d)*.118)
		loose.append(Transform3D(Basis.from_euler(Vector3(-.386+cos(k)*.464,a*3.087,.218*sin(k*4.))),end))
	for row in [[-3.244,-7.889,1.032,2.601],[-2.884,13.318,1.098,1.344]]:
		block.append(v.wall(w,row[0],row[1],row[2],row[3]))
	coals=w.lamp(-3.876,1.368,-7.676,.287,"ffac54",2.541,root)
	for z in [13.682,15.342]:w.lamp(-2.401,.781,z,.118,"ffe6b7",2.597,root)
	w.lamp(-7.474,1.973,-9.026,.358,"ffda91",3.131,root)
	var banner=w.ink("八 宝 粥",-3.451,.861,-8.338,.022,"ffe3aa",-PI*.5,.0,root)
	banner.rotation.y=-PI*.5
	paper=w.ink("小 满 收",-6.048,1.079,-9.442,.047,"362f22",.0,-PI*.5,root)
	paper.font=g.ui.press.hand
	rubbing_card=MeshInstance3D.new()
	rubbing_card.mesh=QuadMesh.new()
	rubbing_card.mesh.size=Vector2(.285,.285)
	rubbing_card.material_override=StandardMaterial3D.new()
	rubbing_card.material_override.roughness=1.
	rubbing_card.material_override.metallic_specular=.0
	rubbing_card.position=Vector3(-5.513,1.202,-9.482)
	root.add_child(rubbing_card)
	caption=w.ink("远然    小满",-5.497,1.028,-9.481,.028,"464237",0.,.0,root)
	caption.font=g.ui.press.hand


# A rubbing is reconstructed from the holes on the platter. No screenshot,
# camera data or external texture goes into the save.
static func rubbing(data):
	if data.size()!=AMOUNT:return null
	var ink=Image.create(384,384,false,Image.FORMAT_RGB8)
	var canvas=Color("e7d8b9")
	var lead=Color("332e2b")
	ink.fill(canvas)
	var rng=RandomNumberGenerator.new()
	rng.seed=148665
	for i in 237:
		var offset=rng.randf_range(-173.,173.)
		var w=sqrt(maxf(0.,177.*177.-offset*offset))
		var v=Vector2(w*.963,-w*.267)
		var c=Vector2(192,192)+Vector2(.267,.963)*offset
		var from=c-v+rng.randf_range(-7.,7.)*Vector2.RIGHT
		for j in int(w*2):
			var p=from+Vector2(.963,-.267)*j
			var x=roundi(p.x)
			var y=roundi(p.y)
			ink.set_pixel(x,y,ink.get_pixel(x,y).lerp(lead,rng.randf_range(.014,.136)))
	for k in AMOUNT:
		if data[k]:continue
		var seed=pos(k)
		var at=Vector2(192.,192.)+Vector2(seed.z,-seed.x)*781.
		var up=Vector2(seed.z,-seed.x).normalized()
		var right=Vector2(-up.y,up.x)
		var dark=rng.randf_range(.51,.904)
		for row in range(-10,11):
			var span=5.94*sqrt(maxf(.0,1.-.00998*row*row))*(1.+.022*row)
			for j in range(-int(span),int(span)+1):
				var point=at+up*row+right*j
				var x=roundi(point.x)
				var y=roundi(point.y)
				var a=dark*rng.randf_range(.571,1.)*(.626 if j==1 else 1.)
				ink.set_pixel(x,y,ink.get_pixel(x,y).lerp(lead,a))
	ink.generate_mipmaps()
	return ImageTexture.create_from_image(ink)

func impression(bits):
	if rubbing_card.material_override.albedo_texture==null or traced!=bits:
		traced=bits.duplicate()
		rubbing_card.material_override.albedo_texture=rubbing(bits)
	return rubbing_card.material_override.albedo_texture

func coach_visible(on):
	for key in ["LastRow","LuggageRack","WindowLatch","AtTheGate","GrandmaCuff"]:parts[key].visible=on

func enter(g,v):
	build(g,v)
	bench.reset()
	coach_visible(false)
	root.show()
	for obj in block:obj.set_deferred("disabled",false)
	restore(g.read)
	preload("res://scripts/audio/shells.gd").load_sounds(g.snd)

func leave():
	if not root:return
	root.hide()
	for obj in block:obj.set_deferred("disabled",true)
	flyers.clear()

func put(k,pose):
	shells[k%3].set_instance_transform(floori(k/3.),pose)

func reset(data):
	flyers.clear()
	hidden=data.duplicate()
	if hidden.is_empty():hidden.resize(AMOUNT)
	bowl=hidden.count(1)
	for k in AMOUNT:put(k,loose[k] if hidden[k] else raised[k])

func restore(r):
	reset(r.get("husk_trace",PackedByteArray()))
	paper.visible=r.get("husk_to","")=="her"
	parts.ParcelOnSill.visible=paper.visible
	parts.Pressboard.visible=paper.visible
	parts.OldPhoto.visible=r.get("husk_to","")=="home"
	rubbing_card.visible=parts.OldPhoto.visible or paper.visible
	caption.visible=rubbing_card.visible
	if rubbing_card.visible:impression(r.husk_trace)

func scoop(k):
	if hidden[k]:return
	hidden[k]=1
	bowl+=1
	flyers[k]=.0

func tick(dt,time):
	coals.light_energy=.299+.014*sin(time*5.123)+.023*sin(time*7.774)
	for k in flyers.keys():
		var f=minf(1.,flyers[k]+dt*(2.539+.438*cos(k)))
		if f>=1.:
			put(k,loose[k])
			flyers.erase(k)
			continue
		flyers[k]=f
		var place=raised[k].interpolate_with(loose[k],f)
		place.origin.y+=sin(f*PI)*(.118+.017*cos(k*.523))
		place.origin.x+=sin(f*PI)*.051*sin(k*.813)
		place.basis=place.basis.rotated(Vector3.RIGHT,TAU*f)
		put(k,place)
