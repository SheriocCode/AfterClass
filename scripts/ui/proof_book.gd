extends RefCounted
# Exposed negatives stay inside a paper sleeve until the player has washed
# that particular frame. A second cover never reuses the first cover's photos.
const Roll=preload("res://scripts/play/proof_roll.gd")
const TURN=Rect2(772.,178.,337.,444.)
const DARK=Color("2f4546")
const CRAYON=Color("ab6842")
const AGED=Color("ede3c7")
const INKS=Color("355670")
var selected=-1
var back=false
var roll=[]
var textures=[]
var given=-1
var family=""
var open=.0

func clear():
	selected=-1
	back=false
	roll=[]
	textures.clear()
	given=-1
	family=""
	open=.0

func load_roll(source):
	clear()
	roll=source.get("photo_roll",[])
	if roll.is_empty():return
	given=source.get("photo_given",-1)
	family=source.get("photo_for","")
	selected=source.get("photo_given",source.get("photo_keep",source.photo_pick))
	for item in roll:
		textures.append(Roll.texture(item) if item.dry else null)

func thumb(i):
	return Rect2(1124.,169.+132.*i,146.,129.)

func handle(g,e,k,click,p,s):
	if k not in [KEY_TAB,KEY_Z] and not (click and p.x>751 and p.x<1301 and p.y>166. and p.y<669.):return false
	if selected<0:return true
	var idx=selected
	if k==KEY_TAB:
		idx=posmod(selected+(-1 if e.shift_pressed else 1),roll.size())
	elif k==KEY_Z or TURN.has_point(p) or p.y>560.:
		back=not back
	else:
		for i in roll.size():
			if thumb(i).has_point(p):idx=i
	if selected!=idx:back=false
	selected=idx
	open=s.t
	g.ui.journal.rustle()
	return true

func inscription():
	if selected==given:
		if family=="door":
			return ["我妈夹的。","十七。","底下用铅笔写着，","『还来』。","小满"]
		return ["一寸两块。","糨糊是我妹熬的。","明儿起，","本人下班。","王杰"]
	var shot=roll[selected]
	if not shot.dry:
		return ["片袋留好","单子在我这儿。","啥时候想起来，","再洗也行。","王杰"]
	if shot.pose[0]:
		if shot.pose[5]:return ["两位。","戴花的是我。","不许弄反。","","陈小满"]
		return ["刚从地里来。","站一块儿倒挺像的。","","","远然"]
	return ["它自己。","说好只照一个，","我一直在旁边站着。","","小满"] if not shot.pose[4] else ["试光的。","领子是小满的，","领带是从我作业本上","撕下来的。","远然"]

func edge(s,at,w,h):
	var corners=[-1.,1.]
	for i in corners:
		for j in corners:
			var off=at+Vector2(i*w*.5,j*h*.5)
			s.flat([i*6.,j*7.,-i*26.,j*5.,i*6.,-j*24.],Color("625848"),off)
			s.line(off.x-i*23.,off.y+j*4.,off.x+i*5.,off.y-j*22.,Color(AGED,.641),1.39)

func draw(s,p,dye):
	var u=s.u
	var d=s.d
	if selected<0:
		s.pen.chalk(u,"oneinch",s.basis,s.t,Vector2(811,263),1.184)
		s.ink("王师傅说，下回再来。",1028,513,29,dye,1,485,d.hand)
		return
	var age=1. if s.printing or open==.0 else clampf((s.t-open)*5.33,.0,1.)
	var at=Vector2(938,377)
	u.draw_set_transform_matrix(s.basis*Transform2D(-.049+.058*sin(age*PI),Vector2(1.-.137*sin(age*PI),1.),.0,at))
	var border=Rect2(-149.,-186.,298.,382.)
	u.draw_rect(Rect2(border.position+Vector2(5.,5.),border.size),Color("564c3b59"))
	u.draw_rect(border,Color("f0ebd5"))
	if back:
		u.draw_texture_rect(u.grain,border,true,Color("8769481a"))
		var lines=inscription()
		for i in 4:
			s.line(-122.,-78.+54.*i,119.,-79.+54.*i,Color("50657946"),1.4)
			d.print_ink(u,lines[i],Vector2(-112.,-85.+54.*i),26,INKS,d.hand,0,0,229)
		d.print_ink(u,lines[4],Vector2(101,151),26,INKS,d.hand,2,0,173)
		d.print_ink(u,"向阳照相馆",Vector2(-116,-143),19,CRAYON,d.hand)
	elif textures[selected]:
		u.draw_texture_rect(textures[selected],Rect2(-137.,-173.,274.,342.5),false)
		d.print_ink(u,"向 阳    /    0"+str(selected+1),Vector2(3,187),16,INKS,d.hand,1)
	else:
		u.draw_rect(border,Color("c3ad85"))
		s.flat([-148,-173,147,-173,147,-50,121,-57,48,-69,-149,-49],Color("ac8d649a"))
		s.flat([-148,-173,147,-173,147,-90,82,-66,-148,-87],Color("d6c096"))
		d.print_ink(u,"底   片   袋",Vector2(0,10),38,DARK,d.hand,1)
		s.line(-116.,32.,116.,32.,Color("765c4c"),2.)
		d.print_ink(u,"还没洗    ·    0"+str(selected+1),Vector2(0,80),24,CRAYON,d.hand,1)
		d.print_ink(u,"暗房里给你留着盘子",Vector2(0,144),22,DARK,d.hand,1)
	edge(s,Vector2(.0,5.),298.,382.)
	u.draw_set_transform_matrix(s.basis)
	for i in roll.size():
		var box=thumb(i)
		var c=box.get_center()
		var tint=dye if selected==i else Color(dye,.694)
		var rect=Rect2(c-Vector2(39.,49.),Vector2(78.,98.))
		u.draw_rect(rect.grow(5),Color("f7ebd3"))
		if textures[i]:u.draw_texture_rect(textures[i],rect,false)
		else:
			u.draw_rect(rect,Color("715140"))
			for j in 7:
				for x in [-31.,31.]:u.draw_rect(Rect2(c+Vector2(x-2.5,-45.+14.*j),Vector2(5,6)),Color("c8b48b"))
			d.print_ink(u,"待洗",c+Vector2(.0,9.),19,AGED,d.hand,1)
		d.print_ink(u,"0"+str(i+1),Vector2(c.x-56.,c.y+47.),17,tint,d.mono,2)
		if given==i:
			d.print_ink(u,"橱",Vector2(c.x+61.,c.y-4.),18,CRAYON,d.hand,1)
			d.print_ink(u,"窗",Vector2(c.x+61.,c.y+18.),18,CRAYON,d.hand,1)
		if selected==i or box.has_point(p) and not s.printing:
			s.strokes([-42.,51.,16.,54.,48.,49.,17.,58.],CRAYON,2.31,c)
	var label=["头一张","第二张","第三张"][selected]
	var sub=label+"。"
	if selected==given:sub+="王杰还给放了张大的。"
	elif roll[selected].dry:sub+="背后有人写了字。"
	else:sub+="先搁在纸袋里。"
	d.print_ink(u,sub,Vector2(779,617),24,DARK,d.hand,0,0,512)
	if not s.printing:
		var guide=("Tab   抽一张          " if roll.size()>1 else "")+"Z   "+("翻回来" if back else "看看背面")
		d.print_ink(u,guide,Vector2(1282,658),22,dye,d.hand,2,0,502)
