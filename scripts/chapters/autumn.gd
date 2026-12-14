extends RefCounted
# One pencil line runs from the falling page to the easel and the back of the bus ticket.
const Paper=preload("res://scripts/play/charcoal.gd")
const BAG=Vector3(-1.772,.625,.23)
const DROP=Vector3(-1.577,.006,-.128)
var bag
var leaf
var hand
var picture
var essay
var cover
var revised
var original

func build(w):
	bag=w.module("BrokenStrap",BAG,w)
	leaf=w.module("DrawingPaper",DROP,w)
	hand=w.module("Grip",Vector3(.142,-.098,-.0003),leaf)
	hand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hand.hide()
	picture=attach_ink(leaf,Vector2(.258,.18),Vector3(.006,0,.0018))
	essay=w.pivot(Vector3(.078,1.88,4.776))
	essay.rotation.y=PI
	w.module("CanteenEssay",Vector3.ZERO,essay)
	var sketch=attach_ink(essay,Vector2(.326,.226),Vector3(0,-.004,.003))
	sketch.albedo_texture=cat()
	w.ink("我 的 理 想",0,.219,.005,.039,"3b3831",0,0,essay).rotation.z=.023
	w.ink("每 天 吃 鱼",-.013,-.166,.003,.04,"40372c",0,0,essay).rotation.z=-.032
	var stamp=w.ink("阅",.134,-.181,.006,.046,"9c3123",0,0,essay)
	stamp.rotation.z=.18
	cover=w.module("LiftingPage",Vector3(.391,.232,.018),essay)
	w.ink("十 年 后 的 我",-.143,-.016,.004,.03,"3b3831",0,0,cover)
	arrange("")

func arrange(id):
	bag.visible=id in ["newmate","duty","girl"]
	leaf.hide()
	essay.visible=id=="duty"
	cover.rotation=Vector3.ZERO
	if id=="newmate":
		bag.rotation.x=-.061
		leaf.position=DROP
		if original==null:
			original=bikes(false)
			revised=bikes(true)
		picture.albedo_texture=original

func attach_ink(parent,size,position):
	var surface=MeshInstance3D.new()
	parent.add_child(surface)
	surface.position=position
	surface.mesh=QuadMesh.new()
	surface.mesh.size=size
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var graphite=StandardMaterial3D.new()
	surface.material_override=graphite
	graphite.roughness=1.
	graphite.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	graphite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return graphite

func finish(sheet):
	sheet.pixels.generate_mipmaps()
	return ImageTexture.create_from_image(sheet.pixels)

func cat():
	var p=Paper.new()
	p.line([206,218,198,167,208,67,302,139,374,119,471,134,564,60,580,216,606,293,593,342,548,373,467,396,342,402,249,385,180,349,167,302,181,261,206,218],.83,5)
	p.line([221,148,219,98,267,139,229,128,231,147],.72,4)
	p.line([518,133,553,102,556,167,546,130,525,143],.68,4)
	p.line([244,250,253,230,277,218,301,222,319,243],.91,6)
	p.line([442,241,465,219,492,215,519,228,526,241],.94,6)
	p.line([350,258,392,255,378,277,369,275,350,258,379,262,370,266],.91,5)
	p.line([374,274,372,290,344,304,320,299,310,286],.88,4)
	p.line([372,290,399,302,418,300,427,279],.84,4)
	for i in 3:
		p.line([274,282+i*16,192,278+i*29,98+6*i,263+40*i],.75,4)
		p.line([488,278+i*15,568,269+i*27,664+8*i,266+40*i],.69,4)
		p.line([342+i*29,132,352+i*25,159+21*(i%2)],.54,7)
	p.line([256,383,223,421,221,465,244,479,297,479,317,463,309,427,290,410],.88,5)
	p.line([471,406,461,432,459,471,485,485,535,481,553,464,548,419,520,387],.86,5)
	for x in [254,278,491,517]: p.line([x,478,x+3,456],.68,4)
	# The fish is facing the cat. The same two shapes reappear in the final classroom.
	p.line([445,442,409,420,375,415,353,422,336,437,315,421,320,458,340,446,357,461,399,462,426,455,445,442],.88,4)
	p.line([409,422,405,446,416,454],.84,3)
	p.dab(Vector2(419,435),.93,5)
	p.line([106,116,92,101,100,86,111,91,119,112,132,85,150,89,149,104,119,126,107,117],.65,4)
	return finish(p)

func bikes(taller):
	var p=Paper.new()
	for x in [169,518]:
		p.ellipse(Vector2(x,350),Vector2(108,111))
		p.ellipse(Vector2(x,348),Vector2(101,103),.71,.44)
		for i in 15:
			var end=Vector2(x,350)+Vector2.from_angle(TAU*i/15)*105.
			p.line([x,350,end.x,end.y],.42,1)
	p.line([169,350,278,236,319,354,168,350,278,236,438,217,322,354],.85,3)
	p.line([521,353,441,217,421,169,465,148,483,156],.91,3)
	p.line([75,207,231,207,209,216,58,216,74,207,169,349,193,217],.85,3)
	p.line([465,177,569,169,590,235,488,239,465,177],.84)
	for i in 7:p.line([479+i*13,179,496+i*13,233],.51,1)
	p.ellipse(Vector2(319,354),Vector2(33,34),.74,.83)
	p.line([308,319,331,387,376,384],.86,4)
	p.line([271,213,287,231,276,238,267,214],.88)
	p.line([262,219,236,209,245,192,255,204,265,175,275,189,285,186,293,174,298,185,286,200,310,209,301,222,273,214],.93,3)
	for i in 5:p.line([267+i*6,198,251+i*9,215],.67,1)
	for i in 32:p.line([79+15*i,468,122+15*i,464+4*sin(i*.41)],.39,1)
	# The man bending over the missing saddle now stands a little taller. See the eraser smudge.
	var rise=32 if taller else 0
	p.line([141,424,142,364,138,268,124,183-rise,144,125-rise,183,103-rise,243,119-rise,247,141-rise,271,176,261,187,226,164-rise,218,139-rise],.93,3)
	p.line([163,168-rise,199,215,245,194,247,204,205,232,184,228,147,185-rise],.84,3)
	p.line([215,142-rise,177,193,164,274,173,329,175,417,199,433,173,438,156,431,160,365,147,288],.81,3)
	p.line([139,424,126,434,142,436,154,427],.75,3)
	p.line([231,116-rise,225,89-rise,245,70-rise,271,75-rise,280,94-rise,274,113-rise,263,128-rise,248,119-rise],.91,3)
	p.line([229,109-rise,222,97-rise,226,76-rise,240,66-rise,262,66-rise,277,75-rise,282,94-rise,274,90-rise,255,94-rise,246,103-rise,229,109-rise],.88,4)
	for i in 8:p.line([228+5*i,80-rise,236+4*i,97-rise],.65,3)
	for i in 11:p.line([138+i*4,150-rise,154+i*4,130-rise],.49,2)
	for i in 7:p.line([139+i*3,289,149+i*3,308],.41,2)
	var f=.09 if taller else .58
	p.ellipse(Vector2(661,144),Vector2(22,33),0,f)
	p.line([658,175,623,192,615,249,650,274,642,425,660,432,670,275,681,308,708,422,726,422,700,270,699,198,671,174],f)
	if taller:
		for i in 17:p.line([605+3*(i%4),169+i*9,707,135+i*9],.061,4)
	p.line([54,79,528,65,697,54],.34)
	p.line([549,73,561,155],.24)
	p.line([571,403,734,391],.41)
	return finish(p)

func event(g,cmd):
	match cmd:
		"drop":
			g.locked=true
			g.hold_view(Vector3(-1.194,0,-.411),Vector3(-1.744,.533,.217),57.)
			g.snd.fx("paper",-7,.93,BAG)
			leaf.position=BAG+Vector3(.109,-.432,-.065)
			leaf.rotation=Vector3(-1.14,.56,.25)
			leaf.show()
			var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
			t.set_trans(Tween.TRANS_SINE)
			t.tween_property(bag,"rotation:x",.16,.12)
			t.parallel().tween_property(leaf,"position",Vector3(-1.586,.156,-.037),.252)
			t.parallel().tween_property(leaf,"rotation",Vector3(-1.27,.02,.054),.252)
			t.tween_property(bag,"rotation:x",-.07,.17)
			t.parallel().tween_property(leaf,"position",DROP,.27)
			t.parallel().tween_property(leaf,"rotation",Vector3(-PI/2,0,-.612),.27)
			t.parallel().tween_property(g.eye,"rotation:x",-1.32,.29)
			t.tween_property(bag,"rotation:x",.02,.142)
			t.tween_callback(func():
				g.locked=false
				g.focusing=false
				g.advance())
			return true
		"inspect_drawing":
			g.hold_view(Vector3(-1.218,0,-.443),Vector3(-2.338,1.05,.192),43.)
			leaf.reparent(g.eye,false)
			hand.show()
			leaf.position=Vector3(.112,-.28,-.46)
			leaf.rotation=Vector3(-.08,.04,-.228)
			leaf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.snd.fx("paper",-12,.854)
			var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
			t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			t.tween_property(leaf,"position",Vector3(.098,.012,-.461),.437)
			t.parallel().tween_property(leaf,"rotation",Vector3(-.069,-.104,.067),.501)
			g.locked=true
			t.tween_callback(func():
				g.locked=false
				g.advance())
			return true
		"taller":
			g.snd.fx("paper",-15,1.8)
			picture.albedo_texture=revised
		"pass_back":
			leaf.hide()
			hand.hide()
			leaf.reparent(g.room,false)
			g.hold_view(Vector3(-1.317,0,-.381),Vector3(-2.089,1.063,.527),42.)
		"corner":
			g.hold_view(Vector3(.023,0,3.65),Vector3(.059,1.886,4.774),36.)
			g.snd.fx("paper",-8,.92)
			g.locked=true
			var t=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
			t.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_interval(.151)
			t.tween_property(cover,"rotation:z",1.21,.41)
			t.tween_property(cover,"rotation:z",1.03,.17)
			t.tween_callback(func():
				g.locked=false
				g.advance())
			return true
		"beside":
			g.place(Vector3(1.206,0,3.697),Vector3(-.96,1.31,4.21))
			g.eye.fov=43.
			g.focusing=true
	return false
