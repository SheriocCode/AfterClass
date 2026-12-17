extends RefCounted
# On the reverse the two short lines always belong to the pair the
# player knocked for. Turning the front never changes that dedication.
const Sill=preload("res://scripts/play/breath.gd")
const Blue=Color("334e5f")
const Rust=Color("96492e")
const Wash=Color("687c766b")
var options=[]
var saved=[0,0]
var page=[0,0]
var pencil
var centre
var side=-1
var pinned=false
const AREA=[Rect2(-291,-208,177,265),Rect2(112,-208,179,265)]

func load_print(g):
	options=Sill.Lines.read(g.read)
	if not options:return false
	pinned=g.read.has("sill_pair")
	saved=Sill.resolve(options,g.read.get("sill_pair",[]))
	pencil=g.mist.sill.pencil
	centre=g.mist.tex
	restore()
	return true

func restore():
	page=saved.duplicate()
	side=-1

func reverse():
	return [options[0][saved[0]].post,options[1][saved[1]].post]

func click(pos):
	for i in 2:
		if AREA[i].has_point(pos):return i
	return -1

func turn(g,k):
	if k==KEY_SPACE:restore()
	else:
		var i=0 if k==KEY_UP else 1
		if side==i:page[i]=posmod(page[i]+1,options[i].size())
		side=i
	g.snd.fx("paper",-18.,.861)

func stamp(u,tex,rect,w):
	u.draw_texture_rect(tex,rect,false,Color(w,.276)+Color(.08,.065,.07,.0))
	u.draw_texture_rect(tex,Rect2(rect.position-Vector2(.0,1.7),rect.size),false,w)

func separate(line):
	if line.length()<=21:return [line]
	var n=floori(line.length()*.5)
	var best=n
	for offset in 6:
		for at in [n-offset,n+offset]:
			if line[at] in "，！？。":return [line.left(at+1),line.substr(at+1)]
	if line[best] in "，！？。":best+=1
	return [line.left(best),line.substr(best)]

func draw(u):
	var d=u.press
	var edge=Color("3f514e")
	var stone=Color("a4b0a0")
	var frame=Rect2(-294,-221,588,276)
	u.draw_rect(frame,edge)
	for i in 3:
		var span=187. if i==1 else 177.
		var x=[-288,-94,111][i]
		var y=-211
		var r=Rect2(x,y,span,254)
		u.draw_rect(r,stone)
		u.draw_rect(Rect2(x,y+23,span,19),Color("778981"))
		u.draw_rect(Rect2(x,y+49,span,31),Color("c5cab3"))
		u.draw_rect(Rect2(x,y+209,span,32),Color("bbc0a7"))
		for col in 3:u.draw_rect(Rect2(x+col*span/3.+3,y+85,span/3.-8,116),Color("5d747335"))
		for j in 21:
			var at=x+fposmod(float(i*122+j)*.61803399,1.)*span
			var drop=48.*cos(j*19.15)
			d.rule(u,Vector2(at,-151+drop),Vector2(at+3*cos(j),-46.-drop*.76),Color("d7d9b647"),.86)
		var texture=centre if i==1 else pencil.get_mask(options[i>>1][page[i>>1]].id)
		var marked=(i==0 and side==0 or i==2 and side==1)
		var bounds=Rect2(-90,-196,180,225) if i==1 else Rect2(x+7,-163,164,164)
		stamp(u,texture,bounds,Rust if marked else Color("344e50"))
		if i!=1:
			var image=options[i>>1][page[i>>1]]
			d.print_ink(u,image.title,Vector2(r.get_center().x,31),21,Rust if marked else Blue,d.hand,1,0,158.)
	u.draw_texture_rect(u.grain,frame,false,Color(.85,.77,.58,.156))
	d.rule(u,Vector2(-287,170),Vector2(287,166),Wash,1.2)
	if side>=0:
		var words=separate(options[side][page[side]].line.get_slice("|",1))
		for j in words.size():d.print_ink(u,words[j],Vector2(0,122+(2*j+1-words.size())*19.),25,Blue,d.hand,1,0,556)
	else:
		d.print_ink(u,"我把它们画在一扇窗户上。",Vector2(.0,117),28,Blue,d.hand,1)
