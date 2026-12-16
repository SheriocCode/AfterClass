extends RefCounted

# Clicks and pencil marks follow the actual perspective of these two tables.
const Gold=Color("fad699")
const Ivory=Color("f8f1d7")
const Mint=Color("cee4d6")
const Red=Color("ef976d")
var root
var parts={}
var view
var extent=Vector2.ZERO
var pose=[]
var tip=""
var time_left=.0
var labels={}

func load_table(yard,table,loc):
	root=table
	yard.root.add_child(root)
	root.position=loc
	for m in root.find_children("*","MeshInstance3D",true,false):parts[m.name]=m

func view_table(g):
	labels.clear()
	view=g.eye
	g.ui.game=self
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.ui.dot=false
	g.ui.bike_talk=.0
	g.ui.date_time=.0
	g.ui.action=""
	time_left=.0
	extent=Vector2.ZERO
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.snd.fx("paper",-12.,.931)

func back(g,lines):
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	pose=[]
	g.focusing=false
	g.ui.game=null
	g.ui.dot=true
	g.timeline=lines+g.timeline
	g.advance()

func desk(p,h):
	var world=Plane(Vector3.UP,root.global_position.y+h)
	var hit=world.intersects_ray(view.project_ray_origin(p),view.project_ray_normal(p))
	if not hit:return Vector3(40.,.0,40.)
	return root.to_local(hit)

func point(p):
	return view.unproject_position(root.to_global(p))

func brief(s,seconds=2.41):
	tip=s
	time_left=seconds

func fit(u,txt,limit,px,hand=false):
	var font=u.pen if hand else u.font
	var n=px
	while n>12 and font.get_string_size(txt,1,-1,n).x>limit:n-=1
	return n

func foot(u,words,keys,bright=false):
	var bottom=clampf(u.size.y*.16,79.,128.)
	var x=u.size.x*.5
	var y=u.size.y
	var limit=u.size.x*.935
	var fade=bottom*1.41
	u.draw_texture_rect(u.grad,Rect2(.0,y-fade,u.size.x,fade),false,Color(1.,1.,1.,.99))
	var px=fit(u,words,limit,clampi(int(y*.038),19,31 if u.large else 26),true)
	u.say(words,Vector2(x,y-bottom*.65),px,Gold if bright else Ivory,1,true)
	px=fit(u,keys,limit,clampi(int(y*.029),16,23 if u.large else 19))
	u.say(keys,Vector2(x,y-bottom*.234),px,Mint)

# Leave the number on the table while its object is in the player's hand.
# The six-pixel lip is part of the hit area as well.
func which_label(p):
	for i in labels:
		if labels[i].has_point(p):return i
	return -1

func tag(u,words,p,c=Ivory,index=-1):
	var px=clampi(int(u.size.y*.029),15,22 if u.large else 19)
	var width=u.font.get_string_size(words,1,-1,px).x
	var b=Vector2(clampf(p.x,width*.5+13.,u.size.x-width*.5-13.),clampf(p.y,px+8.,u.size.y*.79))
	var h=px*.97
	var l=b+Vector2(-width*.5-10.,-h)
	var r=b+Vector2(width*.5+10.,h*.36)
	var a=1.76 if index%2==0 else -1.26
	var warm=c==Gold
	var shade=Color("dfcfaa") if warm else Color("d9d3b8",.94)
	var ink=Color("8b3928") if warm or c==Red else Color("23393c")
	var paper=PackedVector2Array([l+Vector2(.0,a),Vector2(r.x,l.y-a),Vector2(r.x-1.74,b.y-4.),r-Vector2(-.3,a),Vector2(l.x-.88,r.y+a),Vector2(l.x+1.66,b.y-1.)])
	var under=paper.duplicate()
	for j in under.size():under[j]+=Vector2(1.24,2.26)
	u.draw_colored_polygon(under,Color(.072,.053,.037,.46))
	u.draw_colored_polygon(paper,shade)
	u.press.print_ink(u,words,b,px,ink,u.font,1)
	if warm:u.reply.pencil(u,Vector2(l.x+6.,r.y-1.04),r-Vector2(3.71,1.24),Color(ink,.76),1.57)
	if index>=0:labels[index]=Rect2(l,r-l).grow(6.)
