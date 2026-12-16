extends RefCounted
# The family puts the paper and scissors away on the same footprint.
# Everything in the fruit tray shares a pivot. The dumplings do not.
const H=Vector3(2300.,0.,0.)
const TRAY=Vector3(-.744,.741,.226)
const PLATE=Vector3(2.494,.793,.158)
const TABLE=Vector3(-.504,.0,.049)
var root
var pieces={}
var tray
var sugar=[]
var rest=[]
var pleats=[]
var before=[]
var sticks=[]
var extra=[]
var cap
var pin
var amber

func build(g):
	if root:return
	var w=g.room
	root=w.load_set("Midnight08")
	g.eve.root.add_child(root)
	for a in root.find_children("*","MeshInstance3D",true,false):pieces[a.name]=a
	tray=w.pivot(TRAY,root)
	for part in pieces.values():
		var tag=part.name
		if tag=="FruitBox" or tag.begins_with("Sweet") or tag.begins_with("Remains"):
			var pos=part.position
			part.reparent(tray,false)
			part.position=pos-TRAY
	for j in 8:
		sugar.append(pieces["Sweet"+str(j)])
		rest.append(sugar.back().position)
		pleats.append(pieces["Pleat"+str(j)])
		before.append(pleats.back().position)
	for i in 2:sticks.append(pieces["Stick"+str(i)])
	# Rounded edge keeps a path to the bed, even on its narrow side.
	for j in 9:
		var dz=.155*(j-4)
		var wdt=2.*sqrt(.762*.762-dz*dz)
		extra.append(w.solid(H.x+TABLE.x,1.43,TABLE.z+dz,wdt,2.95,.158))
	extra.append(w.solid(H.x+1.521,1.43,1.63,.574,2.95,.413))
	cap=pieces.LuckyCoin
	pin=w.ink("给    姑",1.491,.471,1.66,.03,"844635",PI+.162,-PI*.5,root)
	pin.font=g.ui.press.hand
	amber=w.lamp(2.207,1.624,.493,.328,"f4c885",2.562,root)

func letter(r):
	pin.text={"join":"吃 完 了","note":"给 姑  你 也"}.get(r.get("feast_lunch",""),"给    姑")

func arrange(r):
	letter(r)
	tray.rotation.y=.0
	var sweets=r.get("feast_tin",{})
	for j in 8:
		pleats[j].transform=Transform3D(Basis.IDENTITY,before[j])
		pleats[j].show()
		sugar[j].position=rest[j]
		sugar[j].rotation=Vector3.ZERO
		sugar[j].scale=Vector3.ONE
		sugar[j].visible=j not in sweets.values()
	for piece in sticks:piece.hide()
	cap.hide()

func set_out(g,id):
	var here=id=="midnight"
	if here:build(g)
	if not root:return
	root.visible=here
	g.eve.pieces.PasteTable.visible=not here
	g.eve.pieces.DinnerTray.visible=not here
	for shape in extra:shape.set_deferred("disabled",not here)
	if not here:return
	arrange(g.read)
	g.eve.broadcast(["县 有 线 台","正 月 初 一","明 早 七 点"])
	g.place(H+Vector3(1.748,0,-1.448),H+Vector3(-.584,.931,.381))
	g.ui.date_time=3.884
	g.ui.date_card="除夕     炕头上    ·    第三锅"
	g.ui.tip("糖盘放在圆桌上。想睡就去炕上找印花枕头。",5.76)

func hold(g,eye,at,fov):
	g.hold_view(H+eye-Vector3.UP*1.58,H+at,fov)

func face(g,kind):
	if kind=="tin":
		hold(g,TRAY+Vector3(.0,.642,.339),TRAY+Vector3(.0,.063,.064),49.)
	else:
		hold(g,PLATE+Vector3(-.664,.558,.064),PLATE+Vector3(-.037,.036,0.),44.)

func lamp(g):
	hold(g,Vector3(-.41,1.084,-.47),Vector3(-.216,1.766,-2.472),61.)
