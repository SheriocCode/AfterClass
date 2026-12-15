extends RefCounted
# The three dated drawings are lit by the same window as their author.
const Paper=preload("res://scripts/play/charcoal.gd")
const DATES=["十一月廿六   雪","十二月五日   第六节","十二月十四日   放学后"]
const NOTES=["窗户上的冰花，第一节课还在。","修一支笔，动用了两支好笔。","他在给我写便利贴。我假装没看见。"]
const GRIP=Vector3(.114,-.142,.002)
var book
var grip
var sheets=[]
var current=-1
var unlocked=-1

func binding(g):
	var w=g.room
	var art=g.term.autumn
	book=w.pivot(Vector3.ZERO,g.eye)
	book.name="ThreeStudies"
	w.module("RedBinding",Vector3.ZERO,book)
	grip=w.module("Grip",GRIP,book)
	for i in 3:
		var hinge=w.pivot(Vector3(-.096,0,.001),book)
		sheets.append(hinge)
		w.module("TurnSheet",Vector3.ZERO,hinge)
		var ink=art.attach_ink(hinge,Vector2(.185,.178),Vector3(.112,.008,.0021))
		var p=Paper.new()
		match i:
			0: winter_glass(p)
			1: fixing_a_pen(p)
			2: a_note(p)
		ink.albedo_texture=art.finish(p)
		var date=w.ink(DATES[i],.085,.121,.0022,.0122,"484339",0,0,hinge)
		date.rotation.z=.036
		date.shaded=false
		date.font=w.sans
		var note=w.ink(NOTES[i],.107,-.108,.0023,.0114,"27201b",0,0,hinge)
		note.rotation.z=-.021
		note.shaded=false
		note.font=w.sans
		var n=w.ink(str(i+1),.184,-.133,.002,.0088,"7b4735",0,0,hinge)
		n.shaded=false
		hinge.hide()
	for part in book.find_children("*","GeometryInstance3D",true,false):
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func open(g,i,narrate=true):
	if book==null: binding(g)
	if narrate: unlocked=i
	if i==current:return false
	g.locked=true
	g.ui.dot=false
	g.snd.fx("paper",-10,1.06+i*.09)
	var anim=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	anim.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var prev=current
	current=i
	sheets[i].show()
	if prev<0:
		g.room.book.hide()
		g.girl.hold_item=""
		g.hold_view(Vector3(-1.268,0,-.47),Vector3(-2.304,1.037,.238),45.)
		book.position=Vector3(.1,-.268,-.53)
		book.rotation=Vector3(-.64,-.014,-.087)
		anim.tween_property(book,"position",Vector3(.116,.036,-.503),.435)
		anim.parallel().tween_property(book,"rotation",Vector3(-.078,-.174,.074),.481)
	else:
		var forward=i>prev
		var moving=sheets[prev] if forward else sheets[i]
		sheets[prev if forward else i].position.z=.004
		sheets[i if forward else prev].position.z=.0006
		moving.rotation.y=0. if forward else -2.92
		anim.tween_property(grip,"position",GRIP+Vector3(.022,-.042,.021),.128)
		anim.parallel().tween_property(book,"rotation:x",-.154,.124)
		anim.tween_property(moving,"rotation:y",-2.92 if forward else 0.,.334).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		anim.tween_callback(sheets[prev].hide)
		anim.tween_property(grip,"position",GRIP,.151)
		anim.parallel().tween_property(book,"rotation:x",-.078,.14)
	anim.tween_callback(func():
		if prev>=0:
			sheets[prev].hide()
			sheets[prev].rotation.y=0.
		sheets[i].position.z=.001
		g.locked=false
		g.ui.dot=true
		if narrate:g.advance())
	return true

func browse(g,key,ev):
	if current<0 or unlocked<=0:return false
	var wheel=ev.button_index if ev is InputEventMouseButton and ev.pressed else -1
	var back=key in [KEY_A,KEY_LEFT] or wheel==MOUSE_BUTTON_WHEEL_UP
	if back or key in [KEY_D,KEY_RIGHT] or wheel==MOUSE_BUTTON_WHEEL_DOWN:
		open(g,clampi(current+(-1 if back else 1),0,unlocked),false)
		return true
	return false

func close(g):
	if book: book.hide()
	g.focusing=false
	g.eye.fov=53.
	current=-1

func winter_glass(p):
	p.line([73,445,88,71,664,47,696,446,73,445,49,468,723,472,696,446],.82,3)
	for x in [96,262,459,650]:
		p.line([x,442,x-3,121,x+4,64,x+16,63,x+17,443],.83,3)
		for k in 4: p.line([x+3+3*k,66,x+2+3*k,445],.39,1)
	p.line([79,158,674,142,677,154,79,173,79,158],.9,3)
	for x in [119,292,489]:
		for i in 13:
			p.line([x+i*9,87,x+i*9+31,66],.39,1)
	p.line([283,298,528,230,607,256,657,252],.34)
	for i in 6:
		var x=303+54*i
		var y=306-(x-302)*.22
		p.line([x,y+19,x,y,x+23,y-4,x+23,y+17,x,y+19],.31)
	# Isolated pencil strokes curve outwards like ice ferns.
	for i in 7:
		var base=Vector2(134+78*i,433.)
		var span=119+i*4.+sin(i*1.53)*44.
		var dir=Vector2(sin(3.313*i)*.426,-1.)
		p.drag(base,base+span*dir,.77,2)
		for j in 16:
			var a=base+span*(.06+.055*j)*dir
			var length=span*(.28-.014*j)
			for s in [-1.,1.]:
				var to=a+dir.rotated(s*.761)*length
				p.drag(a,to,.65,2)
				p.drag(to,to+Vector2(s*6,-9),.55,1)
				if j%2==1: p.drag((a+to)*.5,to+Vector2(s*8,5),.47,1)
	for i in 29:
		p.line([91+i*19,469,105+i*19,457],.42,2)
	p.line([193,358,235,351,252,449,205,448,193,358],.91)
	p.ellipse(Vector2(214,354),Vector2(21,5))
	for i in 10:
		p.line([216,356,224+7*i,309-31*sin(.385*i),263+i*4,329],.78,2)
		p.line([213,356,204-8*i,295+44*sin(i*.597),142-i*4,341],.7,2)

func fixing_a_pen(p):
	# Front view, head bent. A piece of spring leans against two dismantled pens.
	p.line([94,407,119,251,159,212,231,186,261,154,273,119,328,87,392,72,449,85,471,143,465,175,449,205,426,228,399,237,358,230,319,201,301,176],.79,3)
	p.line([263,174,229,139,227,92,244,72,257,71,247,53,274,58,304,39,344,31,369,42,401,37,435,44,459,64,473,62,465,74,488,103,480,164,463,129,458,144,444,120,425,137,403,115,389,146,363,123,340,155,321,135,304,159,291,146,285,132,265,133,264,149,283,172],.91,3)
	for i in 27:
		var x=244+8.*i
		p.line([x,93-33*sin(i*.128),x+9,107,x+25,135+12*sin(i*2.)],.51,2)
	p.line([343,169,361,178,383,176],.91,3)
	p.line([425,172,442,171,450,165],.83,3)
	p.line([412,172,419,191,415,197,407,196],.6)
	p.line([390,212,406,214,424,209],.72)
	p.line([231,192,266,242,298,234,333,277,369,236,389,244,403,236],.84)
	p.line([232,188,255,261,283,243,326,297,350,282,369,246],.65)
	p.line([397,239,445,232,498,243,563,362,557,399,511,413,495,398],.8,3)
	p.line([179,276,166,348,313,341,332,380,286,417,149,418,97,406,87,374],.92,3)
	p.line([109,317,104,370,154,408,282,404,317,381],.81)
	p.line([288,345,314,391,323,402,334,387,304,344],.76)
	p.line([311,350,343,343,381,312,412,312,431,338,424,349,393,335,381,348,419,367,412,379,381,371,349,383,331,380],.9,3)
	p.line([551,392,514,365,491,374,457,356,428,365,414,386,425,395,438,381,449,397,462,389,477,403,506,403,518,393],.79,3)
	p.line([495,265,526,315,545,364,502,341,477,358],.65)
	p.line([410,361,443,302,450,305,418,365],.93,3)
	p.line([54,427,207,421,335,429,662,419,706,482,82,495,47,426],.78,3)
	for i in 9:p.line([352+i*7,414,355+i*7,400,360+i*7,413],.63)
	for pos in [[298,442],[456,453]]:
		var x=pos[0]
		var y=pos[1]
		p.line([x,y,x+95,y+3,x+94,y+14,x+2,y+8,x,y],.85)
	p.line([206,467,338,454,341,464,209,474,206,467],.91)
	p.line([375,479,423,469,426,480,378,486,375,479],.81)
	for i in 17:p.line([124+5*i,258,168+i*4,221],.38,1)

func a_note(p):
	# The last page changes point of view. His elbow is closer to her than the note.
	p.line([96,451,152,357,253,318,285,332,361,485,254,503,167,492,93,452],.8,3)
	p.line([106,430,171,357,229,341,274,350],.83)
	p.line([115,426,179,364,238,346,269,355],.72)
	p.line([249,318,294,302,335,332,370,398,383,458,357,484],.81,3)
	p.line([293,316,325,302,388,255,417,245,456,247,508,269,543,305,530,317,502,304,467,282,461,292,493,307,512,341,506,365,482,356],.9,3)
	p.line([376,454,400,435,475,425,508,408,498,396,488,391,423,399,483,382,510,377,523,356,516,344,484,351,411,365],.86,3)
	p.line([393,335,434,301,460,302,482,317,512,353],.84)
	p.line([504,322,527,358,551,386,514,365],.9,3)
	p.line([518,277,410,110,394,116,466,250],.98,4)
	p.line([404,121,482,252],.72)
	p.line([410,116,404,99,387,106,395,118],.72)
	p.line([315,202,640,162,697,405,388,468,376,433],.77)
	p.line([324,216,630,178,637,208,355,243,324,216],.75)
	p.line([342,221,385,233,453,222],.43)
	p.line([397,468,400,483,710,419,696,364],.58)
	for i in 5:
		p.line([530,253+i*29,617,238+i*29,647,230+i*29],.28,1)
	p.line([61,85,245,60,304,177,108,196,61,85,56,122,103,227,306,207,304,177],.83,3)
	p.line([75,111,222,89,248,124,88,146],.71)
	for i in 21:p.line([132+5*i,474,152+5*i,494],.34,1)
	p.line([570,355,587,351,596,363,607,355,635,347],.72,2)
	p.line([577,371,607,365],.57)
