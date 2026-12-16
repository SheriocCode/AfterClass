extends RefCounted
# A second gate leads between the sunflowers to the strip beside the river.
# Only the chosen specimen moves. Reloading places it directly in the basket.
const P=Vector3(1710.,.0,.0)
const ROOTS=["Curl","LoveApple","Wrapped"]
const KEYS=["patch_curl","patch_red","patch_leaf"]
const BASKET=Vector3(-8.681,.348,1.266)
const BOX=Vector3(-3.348,.215,-2.192)
const RAIL=Vector3(1.756,.997,4.331)
const TINS=Vector3(-11.466,.687,.237)
const BELL=Vector3(-7.414,1.236,-.907)
const BEDS=[Vector3(-10.021,1.034,1.141),Vector3(-7.331,.644,1.03),Vector3(-4.629,.315,1.386)]
const HEADS=[Vector3(-10.011,1.086,-.064),Vector3(-7.341,.997,-.061),Vector3(-4.605,1.237,.247)]
const OFF=[Vector3(.0,-.167,.0),Vector3(.0,-.082,.0),Vector3(.0,.13,.0)]
var root
var parts={}
var original={}
var fruit=[]
var shade=[]
var knot

func build(g,v):
	if root:return
	var w=g.room
	root=w.load_set("Garden08")
	v.root.add_child(root)
	for obj in root.find_children("*","MeshInstance3D",true,false):
		parts[obj.name]=obj
		original[obj.name]=obj.transform
		if obj.name in ["RiverTrellis","DayFlowers"]:obj.material_override=v.material
	for id in ROOTS:
		var samples=[]
		for k in 3:samples.append(parts[id+str(k)])
		fruit.append(samples)
	for k in 3:shade.append(parts["Shade"+str(k)])
	knot=w.pivot(RAIL,root)
	var line=[Vector3(-.09,-.213,-.084),Vector3(-.083,-.157,-.057),Vector3(-.058,-.072,-.038),Vector3(-.057,.013,-.017),Vector3(-.039,.043,-.008),Vector3(.003,.055,.004),Vector3(.041,.042,.005),Vector3(.055,.003,.003),Vector3(.046,-.045,.005),Vector3(.0,-.055,.005),Vector3(-.053,-.047,.007),Vector3(-.066,.004,.021),Vector3(-.044,.044,.022),Vector3(.006,.056,.028),Vector3(.047,.041,.013),Vector3(.055,.003,.012),Vector3(.047,-.041,.013),Vector3(.0,-.054,.015),Vector3(-.066,-.084,.012),Vector3(-.134,-.136,.044)]
	for j in line.size()-1:w.tube(line[j],line[j+1],.012,"f5e5c2",knot)
	for j in [-1.,1.]:
		w.tube(Vector3(-.132,-.136,.044),Vector3(-.165,-.158,.044+j*.014),.006,"f0d7a5",knot)
	parts.Handkerchief.hide()
	parts.BrownPacket.hide()
	for j in 2:
		var jar=parts["PeachTin"+str(j)]
		for k in 2:
			var turn=-.23+k*.474
			var tumbler=w.ink("黄桃"[k],sin(turn)*.091,.082,cos(turn)*.091,.033,"f4dfa2",turn,0,jar)
			tumbler.font=g.ui.press.hand
	for row in [[-11.729,.501,.369,2.377],[-3.589,.523,.224,2.331],[-7.641,1.302,8.129,.446],
		[-8.681,1.26,.758,.728],[-3.383,-2.023,.937,.84]]:
		v.wall(w,row[0],row[1],row[2],row[3])

func dest(crop):
	match crop:
		0:return Transform3D(Basis(Vector3.BACK,1.404).scaled(Vector3.ONE*.889),BASKET+Vector3(-.192,.032,-.153))
		1:return Transform3D(Basis(Vector3.RIGHT,.408),BASKET+Vector3(-.126,.152,.0))
		_:return Transform3D(Basis(Vector3.RIGHT,-.257).scaled(Vector3.ONE*.759),BASKET+Vector3(.091,-.109,.073))

func put_back(r):
	for k in original:
		parts[k].transform=original[k]
	parts.TelephoneLine.show()
	knot.visible=r.has("patch_knot")
	parts.Handkerchief.visible=r.get("patch_note","")=="keep"
	parts.BrownPacket.visible=r.get("patch_note","")=="post"
	for c in 3:
		if r.has(KEYS[c]):fruit[c][r[KEYS[c]]].transform=dest(c)

func focus(g,which):
	var to=BEDS[which]
	var at=HEADS[which]
	g.hold_view(P+at-Vector3.UP*1.58,P+to,[53.,53.,47.][which])

func enter(g,v):
	build(g,v)
	put_back(g.read)
	preload("res://scripts/audio/vegetables.gd").fill(g.snd)
