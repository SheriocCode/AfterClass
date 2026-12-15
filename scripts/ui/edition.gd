extends RefCounted
# Print styles for a school notice, a blue-carbon ticket and a private pencil note.
# The typefaces travel with the build. The four title characters are drawn here.
const CHALK=Color("faf3dc")
const OCHRE=Color("edba72")
const MINT=Color("b1d6c7")
const TEAL=Color("1f504c")
const VERMILION=Color("a83e30")
const BLACK=Color("202f32")
var body=SystemFont.new()
var header=SystemFont.new()
var narrow=SystemFont.new()
static var ink_face
static var sign_face
var hand
var sign
var mono=SystemFont.new()
var shadow=GradientTexture2D.new()
var strokes=[]
var cursor=-1
var nav_key=false
var pointed=-1
var seen_mouse=Vector2(-1,-1)
const WORD=[
# Each group contains fitted (x, y, width) samples of one brush stroke.
[
[26,4,2,30,8,8,32,18,3],
[2,29,2,8,30,6,31,24,5,48,21,2],
[28,26,6,22,41,5,13,59,6,2,71,.45],
[22,41,2,35,38,6,41,40,5,36,54,5,28,73,7,22,80,7,15,72,.5],
[70,0,2,68,10,8,57,27,6,43,40,.5],
[56,30,1,67,27,5,85,21,7,95,22,1],
[80,26,2,79,35,8,70,58,6,51,78,5,31,88,.6],
[49,39,1,57,50,4,70,62,6,89,76,8,102,79,.7]],
[
[16,12,.6,25,16,7,27,23,2],
[39,5,.5,44,11,7,46,20,3],
[79,0,1,75,7,9,57,26,.8],
[12,23,.5,11,32,6,6,42,7,4,41,1],
[14,30,2,37,26,4,75,23,6,88,24,9,77,35,.6],
[28,41,1,40,39,5,63,36,5,53,44,5,44,50,.5],
[44,49,1,52,55,6,54,70,5,49,87,8,45,92,7,32,82,.6],
[8,61,1,18,62,6,44,57,5,72,54,5,91,53,7,95,54,.6]],
[
[16,11,.5,21,16,8,20,68,6,23,74,8,46,53,.7],
[39,14,.6,51,21,8,55,32,5,51,32,1],
[81,4,2,83,17,8,75,42,6,64,60,6,48,79,5,27,89,.7],
[65,56,.8,79,64,5,91,76,9,93,83,1]],
[
[77,2,.7,74,7,9,55,13,6,23,19,.5],
[23,17,2,27,25,7,23,47,6,15,69,5,0,85,.8],
[29,37,2,38,37,6,72,31,5,93,30,6,98,31,.5],
[33,53,1,37,59,7,41,87,5],
[37,57,2,54,53,5,78,50,7,83,53,8,75,77,5],
[40,82,3,67,78,5,81,78,7,87,80,1]]
]

func _init():
	body.font_names=PackedStringArray(["Noto Serif SC","STZhongsong","SimSun","Songti SC","Microsoft YaHei"])
	body.font_weight=530
	header.font_names=PackedStringArray(["STZhongsong","Noto Serif SC","SimSun","Songti SC"])
	header.font_weight=700
	if not ink_face:
		ink_face=FontFile.new()
		ink_face.data=FileAccess.get_file_as_bytes("res://assets/fonts/LXGWWenKai-Medium.ttf")
		ink_face.fallbacks=[body]
		sign_face=FontFile.new()
		sign_face.data=FileAccess.get_file_as_bytes("res://assets/fonts/SmileySans-Oblique.ttf")
		sign_face.fallbacks=[ink_face]
	hand=ink_face
	sign=sign_face
	narrow.font_names=PackedStringArray(["FangSong","STFangsong","Noto Serif SC","SimSun"])
	mono.font_names=PackedStringArray(["Consolas","Courier New","Monospace"])
	shadow.gradient=Gradient.new()
	shadow.gradient.offsets=PackedFloat32Array([0.,.245,.6,1.])
	shadow.gradient.colors=PackedColorArray([Color("061316bb"),Color("0c1d2397"),Color("13232724"),Color("08162316")])
	shadow.fill_from=Vector2(.0,.5)
	shadow.fill_to=Vector2(1.,.5)
	var rng=RandomNumberGenerator.new()
	rng.seed=713
	for i in WORD.size():
		for stroke in WORD[i]:
			var path=[]
			var offset=[Vector2(0,5),Vector2(107,1),Vector2(207,7),Vector2(308,1)][i]
			var turn=[-.042,.035,-.029,-.058][i]
			for j in range(0,stroke.size(),3):
				var p=Vector2(stroke[j],stroke[j+1]).rotated(turn)+offset
				path.append(Vector3(p.x,p.y,stroke[j+2]))
			var smooth=[]
			for j in range(1,path.size()):
				for k in range(6):
					var p=path[j-1].cubic_interpolate(path[j],path[max(0,j-2)],path[min(j+1,path.size()-1)],k/6.)
					p.z=maxf(.38,p.z*rng.randf_range(.89,1.08))
					smooth.append(p)
			smooth.append(path.back())
			var high=PackedVector2Array()
			var low=PackedVector2Array()
			var section=[]
			for j in smooth.size():
				var p=smooth[j]
				var t=smooth[min(j+1,smooth.size()-1)]-smooth[maxi(0,j-1)]
				var n=Vector2(-t.y,t.x).normalized()*p.z*.52
				var a=Vector2(p.x,p.y)
				high.append(a+n*rng.randf_range(.87,1.125))
				low.append(a-n*rng.randf_range(.92,1.15))
				if j:
					section.append(PackedVector2Array([high[j-1],high[j],low[j],low[j-1]]))
			strokes.append([section,high,low])

func masthead(ui,at,scale,ink=CHALK):
	ui.draw_set_transform(at,-.036,Vector2.ONE*scale)
	for s in strokes:
		for seg in s[0]:
			ui.draw_primitive(seg,PackedColorArray([ink]),PackedVector2Array())
		ui.draw_polyline(s[1],Color(ink,.54),.69,true)
		ui.draw_polyline(s[2],Color(ink,.38),.57,true)
	ui.draw_set_transform(Vector2.ZERO)

func print_ink(ui,txt,p,px,ink,face=null,align=0,outline=0,width=0):
	if not face:face=body
	var w=face.get_string_size(txt,0,-1,px).x
	if width>0 and w>width:
		px=maxi(13,int(px*width/w))
		w=face.get_string_size(txt,0,-1,px).x
	var pos=(p-Vector2(w*align*.5,0)).round()
	if outline:
		ui.draw_string_outline(face,pos+Vector2(0,1),txt,0,-1,px,outline,Color(.027,.036,.049,ink.a*.61))
	ui.draw_string(face,pos,txt,0,-1,px,ink)
	return w

func rule(ui,a,b,color=TEAL,weight=1.):
	ui.draw_line(a,b,color,weight,true)

func dashed(ui,a,b,color=TEAL,weight=1.,length=7.):
	ui.draw_dashed_line(a,b,color,weight,length,true)

func box(ui,at,size,color,wide=0.):
	ui.draw_rect(Rect2(at,size),color,wide<=0.,-1. if wide<=0. else wide)

func seal(ui,p,top,bottom,scale=1.,turn=-.09):
	ui.draw_set_transform(p,turn,Vector2.ONE*scale)
	var tint=Color("ac4533")
	box(ui,Vector2(-23,-33),Vector2(46,66),tint)
	box(ui,Vector2(-20,-30),Vector2(40,60),Color("eab180"),1.4)
	print_ink(ui,top,Vector2(0,-3),26,CHALK,hand,1)
	print_ink(ui,bottom,Vector2(0,23),26,CHALK,hand,1)
	ui.draw_set_transform(Vector2.ZERO)

func key(ui,s,p,ink=CHALK):
	var w=maxf(31.,9.+10.5*s.length())
	box(ui,p+Vector2(0,-21),Vector2(w,27),Color(ink,.68),1.2)
	print_ink(ui,s,p+Vector2(w*.5,0),20,ink,mono,1)
	return w

func strip(ui):
	return Vector2(ui.size.x*.078,ui.size.y*.552)

func row(ui,i):
	if i==1 and ui.resume_label=="":return Rect2(-40,-50,1,1)
	var y=(i if i==0 or ui.resume_label!="" else i-1)*82
	return Rect2(strip(ui)+Vector2(-25,y-42),Vector2(523,81))
func resume_action(ui,point):
	if not row(ui,1).has_point(point):return ""
	var pos=row(ui,1).position
	if point.x>pos.x+347 and point.x<pos.x+396:return "previous"
	if point.x>=pos.x+396 and point.x<pos.x+445:return "next"
	return "load"

# Pictograms drawn like pen marginalia on each tear-off ticket.
func symbol(ui,i,p,c):
	match i:
		0:
			for side in [-1,1]:
				rule(ui,p+Vector2(-14,15*side),p+Vector2(14,15*side),c,2.5)
				rule(ui,p+Vector2(16*side,-12),p+Vector2(16*side,13),c,2.5)
				rule(ui,p+Vector2(12*side,15),p+Vector2(12*side,20),c,4.2)
				rule(ui,p+Vector2(17*side,-6),p+Vector2(21*side,-6),c,2.)
				ui.draw_circle(p+Vector2(10*side,9),2.45,c)
			box(ui,p+Vector2(-12,-8),Vector2(24,11),c)
			rule(ui,p+Vector2(-6,-12),p+Vector2(6,-12),c,1.8)
		1:
			ui.draw_arc(p,15.,.87,TAU+.69,56,c,2.6,true)
			rule(ui,p,p+Vector2(0,-9),c,2.4)
			rule(ui,p,p+Vector2(8,4),c,2.4)
			ui.draw_circle(p,2.7,c)
		2:
			var pts=[Vector2(-18,-12),Vector2(-6,-17),Vector2(6,-12),Vector2(17,-17)]
			for j in 4:
				rule(ui,p+pts[j],p+pts[j]+Vector2(0,30),c,1.8)
				if j>0:
					for h in [0,30]:rule(ui,p+pts[j-1]+Vector2(0,h),p+pts[j]+Vector2(0,h),c,2.2)
			dashed(ui,p+Vector2(-14,6),p+Vector2(13,-8),c,2.,3.5)
			ui.draw_circle(p+Vector2(12,-8),2.3,c)
		3:
			ui.draw_arc(p+Vector2(0,5),19.,PI+.16,TAU-.16,34,c,2.3,true)
			rule(ui,p+Vector2(0,-19),p+Vector2(0,14),c,2.4)
			ui.draw_arc(p+Vector2(-4,14),4.,-.1,PI+.24,14,c,2.1,true)
			for k in [-13,0,13]: ui.draw_arc(p+Vector2(k,6),7.67,PI+.55,TAU-.55,20,c,1.96,true)
			for side in [-1,1]:rule(ui,p+Vector2(0,-14),p+Vector2(side*7,0),c,1.6)

func ticket(ui,n,pos,selected):
	var labels=["登上末班车","接着读","剧情地图","西楼雨廊"]
	var legends=["带上西楼笔记" if ui.rain_note else "开始故事",ui.resume_label,"翻阅章节","课间十分钟"]
	var shortcut=["E","Enter","M","X"][n]
	var f=1. if selected else 0.
	var at=pos+Vector2(-4+f*14,-2)
	var left=at+Vector2(-21,-36)
	var w=491.
	var r=Rect2(left,Vector2(w,69))
	var fg=BLACK if selected else CHALK
	var ink=VERMILION if selected else MINT
	if selected:
		# Ragged outer edge, clipped corners and a detachable stub.
		var pts=PackedVector2Array()
		for side in range(2):
			for j in range(25):
				var x=4.4 if j%2==1 else 0.
				pts.append(left+Vector2(w-x if side else x,(24-j if side else j)*69./24.))
		ui.draw_colored_polygon(pts,Color("eddbab"))
		ui.draw_texture_rect(ui.grain,r.grow(-3),false,Color(.84,.599,.376,.137))
		rule(ui,left+Vector2(13,5),left+Vector2(w-14,5),Color(ink,.41),1.)
		rule(ui,left+Vector2(13,64),left+Vector2(w-14,64),Color(ink,.41),1.)
		rule(ui,left+Vector2(12,7),left+Vector2(12,62),ink,4.)
		for y in [0,69]:ui.draw_circle(left+Vector2(409,y),5.8,Color("1c2c2c"))
	else:
		rule(ui,left+Vector2(81,68),left+Vector2(387,68),Color(MINT,.2),1.)
	dashed(ui,left+Vector2(409,5),left+Vector2(409,65),Color(ink,.72 if selected else .53),1.5,5.)
	symbol(ui,n,left+Vector2(44,34),ink)
	var name=labels[n]
	var length=print_ink(ui,name,left+Vector2(82,46),35,fg,sign,0,0,164)
	if n==1:
		var sub=legends[n]
		if selected and ui.sleeve.showable():
			var item=ui.sleeve.book
			var ch=ui.sleeve.chapter_for(item.pages[item.index].id)
			sub="序章" if ch==0 else ("尾声" if ch==9 else "第"+ui.sleeve.Book.CONTENTS[ch][1]+"章")
		print_ink(ui,sub,left+Vector2(282,43),23,ink,hand,1,0,101)
		for j in 2:
			var x=left+Vector2(350+j*38,34)
			ui.draw_polyline(PackedVector2Array([x+Vector2(6-12*j,-8),x,x+Vector2(6-12*j,8)]),ink,2.4,true)
	else:
		print_ink(ui,legends[n],left+Vector2(maxf(255.,118.+length),42),22,ink if selected else Color(MINT,.94),hand,0,0,138)
	print_ink(ui,shortcut,left+Vector2(448,44),29 if n!=1 else 21,ink if selected else Color(CHALK,.93),sign if n!=1 else mono,1)
	if selected:preload("res://scripts/ui/paper_ink.gd").oval(ui,left+Vector2(448,34),61 if n==1 else 43,44,Color(ink,.84),1.58,-.12)

func service_row(ui,tune):
	var anchor=strip(ui)
	var floor_y=anchor.y+(243. if ui.resume_label=="" else 325.)
	return Rect2(anchor.x+(-14. if tune else 172.),floor_y-26.,174. if tune else 255.,58.)

func service_sign(ui,point,tune):
	var rect=service_row(ui,tune)
	var over=rect.has_point(point)
	var c=OCHRE if over else Color(MINT,.926)
	var corner=rect.position+Vector2(18,27)
	if tune:
		for r in [7.,13.,19.]:ui.draw_arc(corner,r,-.84,.84,11,c,1.75,true)
		ui.draw_circle(corner,2.7,c)
	else:
		var p=corner+Vector2(7,0)
		ui.draw_arc(p,11.,0.,TAU,22,c,1.88,true)
		ui.draw_arc(p,5.,0.,TAU,14,c,1.68,true)
		for i in 6:
			var arm=Vector2.from_angle(i*PI/3.+.183)
			rule(ui,p+arm*10.,p+arm*16.,c,2.)
	var label="F8" if tune else "Esc"
	print_ink(ui,label,corner+Vector2(36,7),20,c,mono)
	var w=print_ink(ui,"听力机" if tune else "画面与按键",corner+Vector2(70 if tune else 85,8),23,c,hand)
	if over:rule(ui,corner+Vector2(32,16),corner+Vector2((70 if tune else 85)+w,14),c,1.52)

func title(ui):
	var pos=strip(ui)
	var whole=Rect2(Vector2.ZERO,ui.size)
	ui.draw_texture_rect(shadow,whole,false)
	ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y*.45,ui.size.x,ui.size.y*.56),false,Color(1.,1.,1.,.82))
	var t=pos+Vector2(-6,-262)
	print_ink(ui,"和 平 街 站",t+Vector2(0,-43),26,MINT,hand)
	rule(ui,t+Vector2(151,-51),t+Vector2(225,-51),Color(MINT,.67))
	print_ink(ui,"2026 . 06",t+Vector2(251,-44),20,CHALK,mono)
	print_ink(ui,"19:30",t+Vector2(383,-44),20,OCHRE,mono)
	masthead(ui,t,1.335)
	seal(ui,t+Vector2(581,62),"北","城",.89,.063)
	print_ink(ui,"A F T E R    C L A S S",t+Vector2(7,167),19,Color(CHALK,.86),mono)
	var mouse=ui.get_local_mouse_position()
	if mouse!=seen_mouse:
		nav_key=false
		var held=cursor==1 and ui.sleeve.showable() and (mouse.x>row(ui,1).end.x-80. or mouse.x>seen_mouse.x+1 and ui.sleeve.grace>.0)
		cursor=-1
		for i in 4:
			if row(ui,i).has_point(mouse):cursor=i
		if held:cursor=1
		seen_mouse=mouse
	var focus=0 if cursor<0 else cursor
	for i in 4:
		if i==1 and ui.resume_label=="": continue
		ticket(ui,i,row(ui,i).position+Vector2(27,41),i==focus)
	var pt=Vector2(ui.size.x-76,ui.size.y-79)
	print_ink(ui,"07",pt+Vector2(0,-36),58,CHALK,sign,2)
	var c=Color(CHALK,.79)
	rule(ui,pt+Vector2(-184,-20),pt+Vector2(0,-20),c,1.6)
	for j in 5:ui.draw_circle(pt+Vector2(-184+j*46,-20),3.1,c)
	print_ink(ui,"图书大厦   —   和平街",pt+Vector2(0,15),23,c,hand,2)
	if focus==1:ui.sleeve.render(ui)
	service_sign(ui,mouse,true)
	service_sign(ui,mouse,false)
	if ui.hint_time>0.:print_ink(ui,ui.hint,Vector2(ui.size.x-75,70),24,OCHRE,hand,2,2,482)
func title_move(ui,step):
	var idx=posmod(maxi(cursor,0)+step,4)
	if idx==1 and ui.resume_label=="":idx+=step
	cursor=idx
	seen_mouse=ui.get_local_mouse_position()
	nav_key=true

func dialogue(ui):
	var mid=ui.size*.5
	var h=ui.size.y
	ui.draw_texture_rect(ui.grad,Rect2(0,h-314,ui.size.x,314),false)
	if not ui.options.is_empty():
		ui.reply.sheet(ui)
		return
	var p=Vector2(mid.x,h-112)
	if ui.who!="":
		var who=ui.who.replace("   /   ","  ·  ")
		var tone=MINT if ui.who in ["周远","小时候的周远"] else OCHRE
		if ui.who.contains("广播"):tone=Color("ffb39a")
		var wide=print_ink(ui,who,p+Vector2(0,-54),26,tone,sign,1,1)
		for j in [-1,1]:
			var at=p+Vector2(j*(wide*.5+19),-62)
			if ui.who.contains("广播"):
				for i in 12:
					var hh=(2.+4.*sin(i*7.+ui.intro*4.)+3.*sin(i+.76*ui.intro))*exp(-i*.096)
					rule(ui,at+Vector2(j*i*5,-hh),at+Vector2(j*i*5,hh),Color(tone,.65),1.6)
			else:
				rule(ui,at,at+Vector2(j*48,0),Color(tone,.61),1.)
				ui.draw_circle(at,1.75,tone)
	print_ink(ui,ui.caption,p,33,CHALK,hand if not ui.who.contains("广播") else body,1,2,minf(ui.size.x*.846,1266.))
	var note=""
	if ui.offering:note="E     接过铁盒"
	elif ui.turning:note="A  D   翻看      ·      E   继续"
	elif ui.history.size()<=2:note="E   继续      ·      Tab   回看"
	if note!="":
		print_ink(ui,note,p+Vector2(0,65),20,Color(CHALK,.89),narrow,1)
	else:
		var v=p+Vector2(0,60+sin(ui.intro*3.)*2.)
		ui.draw_polyline(PackedVector2Array([v+Vector2(-6,-4),v,v+Vector2(6,-4)]),Color(OCHRE,.82),1.55,true)

func caption_card(ui):
	var alpha=minf(1.,ui.date_time*1.5)
	# Put a little shade behind pale date ink on sunlit windows.
	ui.draw_set_transform(Vector2(.0,145.),PI,Vector2.ONE)
	ui.draw_texture_rect(ui.grad,Rect2(-ui.size.x,.0,ui.size.x,145.),false,Color(1.,1.,1.,.52*alpha))
	ui.draw_set_transform(Vector2.ZERO)
	var x=Vector2(68,74)
	var side=ui.date_card.split("    ·    ")
	var w=print_ink(ui,side[0],x,29,Color(CHALK,alpha),header,0,1)
	if side.size()>1:
		rule(ui,x+Vector2(w+21,-23),x+Vector2(w+21,3),Color(OCHRE,alpha))
		print_ink(ui,side[1],x+Vector2(w+42,-2),21,Color(CHALK,alpha),narrow,0,1)
	rule(ui,x+Vector2(0,13),x+Vector2(29,13),Color(OCHRE,alpha),3.5)

func action(ui):
	var mid=ui.size*.5
	var at=Vector2(mid.x,ui.size.y-64)
	var close=ui.action!=""
	ui.draw_circle(mid,3.3,Color("10171d99"))
	ui.draw_circle(mid,1.91 if close else 1.68,Color(CHALK,.88))
	if close:
		for i in range(2):ui.draw_arc(mid,10.,PI*i+.39,PI*i+2.73,27,CHALK,1.35,true)
		ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y-162,ui.size.x,162),false,Color(1,1,1,.8))
		var w=body.get_string_size(ui.action,0,-1,25).x
		key(ui,"E",at-Vector2(w*.5+27,0),OCHRE)
		print_ink(ui,ui.action,at+Vector2(28,0),25,CHALK,body,1,1)
	elif ui.hint_time>0.:
		ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y-175,ui.size.x,175),false)
		print_ink(ui,ui.hint,at,24,CHALK,body,1,1)
		if ui.guide!=Vector2.ZERO:
			var u=ui.guide.normalized()
			var p=mid+u*119.
			for j in [-1.,1.]:rule(ui,p,p-u.rotated(j*.55)*12.,OCHRE,2.)

func margin(ui):
	var p=Vector2(ui.size.x-325,71)
	var ink=Color(CHALK,minf(1.,ui.journal_tip)*.95)
	for i in 2:
		key(ui,["M","B"][i],p,ink)
		print_ink(ui,["剧情地图","错题本"][i],p+Vector2(43,-1),21,ink,narrow,0,1)
		p.x+=152.

func paused(ui):
	ui.pass_card.draw(ui)
