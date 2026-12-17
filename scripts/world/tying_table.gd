extends RefCounted
# Real hinges round the square of cakes. All coordinates here are relative
# to the paper, so the loose string stays put when the parcel is turned over.
const C=Vector3(3.189,.848,-2.627)
# Keep the handwriting on the cart, in the book and in a print identical.
const ADDRESS={"me":["陈小满　收"],"them":["爸　妈","等我","小满"]}
const THICK=.096
const SPREAD=.184
const ENDS=[Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.FORWARD]
var body
var parts
var cords=[]
var crease=[.0,.0,.0,.0]
var over=.0
var steps=.0
var tied=false
var printing

func create(g,site):
	var root=site.root
	parts=site.parts
	body=Node3D.new()
	body.name="RoundParcel"
	root.add_child(body)
	body.position=C
	for name in ["ParcelCore","ParcelTicket","LittleKnot","FoldWing0","FoldWing1","FoldWing2","FoldWing3","FoldWall0","FoldWall1","FoldWall2","FoldWall3"]:
		var obj=parts[name]
		obj.reparent(body,false)
		obj.position=Vector3.ZERO
	printing=g.room.ink("河　湾",.0,THICK+.006,.079,.034,"f3d291",.0,-PI*.5,body)
	printing.font=g.ui.press.hand
	for i in 12:
		cords.append(g.room.tube(Vector3.ZERO,Vector3.UP,.0069,"8e2d20",body))

func reset(r):
	var draft=r.get("batch_paper",[])
	tied=r.has("batch_knot")
	for j in 4:crease[j]=1. if j in draft or tied else .0
	steps=4. if tied else float(r.get("batch_loop",0))
	over=.0
	pose(r.get("batch_knot","")=="bottom")

func pose(under=false):
	var stamp=true
	for i in 4:
		if crease[i]<.978:stamp=false
		var b=Basis(Vector3.UP,(i+1)*PI*.5)
		var h=.087+.0018*i
		var edge=b.z*SPREAD
		var pitch=clampf(crease[i]*1.35,.0,1.)*PI*.5
		var wall=parts["FoldWall"+str(i)]
		wall.basis=b*Basis(Vector3.RIGHT,-pitch)
		wall.position=edge+wall.basis.z*h*.5
		var wing=parts["FoldWing"+str(i)]
		wing.basis=wall.basis*Basis(Vector3.RIGHT,-smoothstep(.27,1.,crease[i])*PI*.5)
		wing.position=edge+wall.basis.z*h+wing.basis.z*.107
	parts.ParcelTicket.position=Vector3.UP*THICK
	parts.ParcelTicket.visible=stamp
	printing.visible=stamp
	body.rotation.z=over*PI
	body.position=C+Vector3.UP*(sin(over*PI)*.252+over*THICK+(.023 if under and tied else .006))
	for j in 4:
		var fraction=clampf(steps-j,.0,1.)*3.
		var hand=ENDS[[0,2,1,3][j]]*.19
		var a=Vector3.UP*(THICK+.006+j*.001)
		var b=Vector3.DOWN*(.005+j*.001)
		var points=[a,a+hand,b+hand,b] if j%2==0 else [b,b+hand,a+hand,a]
		for i in 3:
			var dist=clampf(fraction-i,.0,1.)
			var line=cords[3*j+i]
			line.visible=dist>.001
			if line.visible:
				var v=points[i+1]-points[i]
				line.rotation=Quaternion(Vector3.UP,v.normalized()).get_euler()
				line.scale=Vector3(.0069,v.length()*dist,.0069)
				line.position=points[i]+v*(dist*.5)
	parts.LittleKnot.visible=tied
	parts.LittleKnot.position=Vector3.UP*(-.009 if under else .108)
	parts.LittleKnot.rotation.z=PI if under else .0

func edge(which):
	return body.global_transform*(ENDS[which]*(.189 if crease[which]>.97 else .41)+Vector3.UP*.034)
