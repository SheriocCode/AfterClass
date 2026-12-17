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
# Key includes the font, since a broadcast and a whispered repeat can
# share their words but have different punctuation metrics.
var measured={}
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
	# The aisle and the date never move with each other on a wide monitor.
	return Vector2(maxf(137.,ui.size.x*.109),ui.size.y*.5+34.)

func row(ui,i):
	if i==1 and ui.resume_label=="":return Rect2(-40,-50,1,1)
	var y=(i if i==0 or ui.resume_label!="" else i-1)*56
	return Rect2(strip(ui)+Vector2(-38,y-39),Vector2(451,53))

func resume_action(ui,point):
	if not row(ui,1).has_point(point):return ""
	var pos=row(ui,1).position
	if point.x>pos.x+347 and point.x<pos.x+396:return "previous"
	if point.x>=pos.x+396 and point.x<pos.x+445:return "next"
	return "load"

func service_row(ui,tune):
	var base=strip(ui)+Vector2(0,311)
	return Rect2(base+Vector2(-6 if tune else 144,-37),Vector2(142 if tune else 238,57))

# Tiny folded corner in two strokes. It follows the active word, never all rows.
func corner(u,p,c):
	var a=p+Vector2(-21,-2)
	var b=p+Vector2(3,-7)
	var l=p+Vector2(-13,3)
	u.draw_colored_polygon(PackedVector2Array([a,b,l]),Color(c,.96))
	u.draw_colored_polygon(PackedVector2Array([l+Vector2(3,1),b,p+Vector2(-5,8)]),Color(c,.63))

func title(ui):
	ui.draw_texture_rect(shadow,Rect2(Vector2.ZERO,ui.size),false)
	ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y*.54,ui.size.x,ui.size.y*.46),false,Color(1.,1.,1.,.68))
	var base=strip(ui)
	var mouse=ui.get_local_mouse_position()
	if mouse.distance_to(seen_mouse)>1.:
		var held=cursor==1 and ui.sleeve.showable() and (mouse.x>row(ui,1).end.x-28. or mouse.x>seen_mouse.x+1 and ui.sleeve.grace>.0)
		var hit=-1
		for i in 5:
			if row(ui,i).has_point(mouse):hit=i
		if not held and (hit>=0 or not nav_key):
			cursor=hit
			nav_key=false
		seen_mouse=mouse
	var focus=maxi(0,cursor)
	var t=base+Vector2(-21,-264)
	masthead(ui,t+Vector2(1,3),1.227,Color("121a1e62"))
	masthead(ui,t,1.227,Color("ecead7"))
	print_ink(ui,"二 〇 〇 六 年   ·   六 月",base+Vector2(1,-89),21,Color("b5c2b8"),hand,0,1)
	var names=["从头开始","接着读","剧情地图","回北巷","去西楼"]
	for n in 5:
		if n==1 and ui.resume_label=="":continue
		var p=row(ui,n).position+Vector2(38,39)
		var active=n==focus
		var color=Color("ffe6b6") if active else Color("d7dcd0")
		if active:corner(ui,p+Vector2(-14,-12),color)
		var length=print_ink(ui,names[n],p,34 if active else 31,color,hand,0,1)
		var keyname=["E","Enter","M","J","X"][n]
		if n!=1:
			if active:print_ink(ui,keyname,p+Vector2(length+24,-3),19,Color("d9c7ab"),narrow)
			if n==3:print_ink(ui,"家里的事",p+Vector2(length+67,-3),21,Color("b5c2b8"),hand,0,1)
		else:
			var sub=ui.resume_label.replace("  "," ").strip_edges()
			print_ink(ui,sub,p+Vector2(123,-3),21,Color("dbd3bc"),hand,0,1,173)
			for side in 2:
				var q=row(ui,n).position+Vector2(371+49*side,31)
				var w=Vector2(6-12*side,7)
				var hover=resume_action(ui,mouse)==("previous" if side==0 else "next")
				ui.draw_polyline(PackedVector2Array([q+w*Vector2(1,-1),q,q+w]),CHALK if hover else Color("b6c2bc"),2.,true)
	if focus==1:ui.sleeve.render(ui)
	for n in 2:
		var rect=service_row(ui,n==0)
		var col=Color("ffe5b4") if rect.has_point(mouse) else Color("bdc9c1")
		print_ink(ui,["F8   声音","Esc   画面与按键"][n],rect.position+Vector2(6,35),22,col,narrow,0,1)
	if ui.hint_time>0.:print_ink(ui,ui.hint,Vector2(ui.size.x-75,70),24,CHALK,hand,2,2,482)

func title_move(ui,step):
	var idx=posmod(maxi(cursor,0)+step,5)
	if idx==1 and ui.resume_label=="":idx+=step
	cursor=idx
	seen_mouse=ui.get_local_mouse_position()
	nav_key=true

func wrap_line(words,face,px,width):
	var key=[words,face,px,width]
	if not measured.has(key):
		if measured.size()>=96:measured.clear()
		measured[key]=typeset(words,face,px,width)
	return measured[key]

func typeset(words,face,px,width):
	# Chinese punctuation belongs to the previous breath. Prefer that breath
	# to an exact half split, including asymmetric lines spoken on the radio.
	if face.get_string_size(words,0,-1,px).x<=width:return [words]
	var cut=words.length()/2
	var penalty=INF
	for j in range(1,words.length()):
		if words[j] in "，。？！；：…、」》）”" or words[j-1] in "（「《“":continue
		var a=face.get_string_size(words.left(j),0,-1,px).x
		var b=face.get_string_size(words.substr(j),0,-1,px).x
		var cost=absf(a-b)*.145+maxf(0.,maxf(a,b)-width)*7.
		if words[j-1] not in "，。？！；：…、」":cost+=px*2.42
		if cost<penalty:
			cut=j
			penalty=cost
	return [words.left(cut),words.substr(cut)]

func dialogue(ui):
	var mid=ui.size*.5
	if ui.margin_note!="":
		print_ink(ui,ui.margin_note,Vector2(mid.x,64.),28 if ui.large else 23,CHALK,hand,1,2)
	var h=ui.size.y
	var drop=379 if ui.large else 304
	ui.draw_texture_rect(ui.grad,Rect2(0,h-drop,ui.size.x,drop),false)
	if not ui.options.is_empty():
		ui.reply.sheet(ui)
		return
	var p=Vector2(mid.x,h-104)
	var public_voice=ui.who.contains("广播") or ui.who.contains("报站")
	var tone=Color("c2d5d5") if ui.who in ["远然","小时候的远然"] else Color("efcb99")
	if public_voice:tone=Color("e4ae9f")
	var face=body if public_voice else hand
	var limit=minf(ui.size.x*.805,1216.)
	var px=43 if ui.large else 34
	var lines=wrap_line(ui.caption,face,px,limit)
	var first=p.y+(23. if lines.size()>1 else .0)-(54. if ui.large else 45.)*(lines.size()-1)
	if ui.who!="":
		var who=ui.who.replace("   /   ","  ·  ")
		print_ink(ui,who,Vector2(mid.x,first-(61. if ui.large else 54.)),30 if ui.large else 25,tone,narrow if public_voice else hand,1,2)
	for j in lines.size():
		print_ink(ui,lines[j],Vector2(mid.x,first+j*(54 if ui.large else 45)),px,CHALK,face,1,2,limit)
	var note=""
	if ui.offering:note="E   接过铁盒"
	elif ui.turning:note="A  D   翻看      E   继续"
	elif ui.history.size()<=2:note="E   继续      Tab   回看"
	if note!="":print_ink(ui,note,p+Vector2(0,74),24 if ui.large else 20,Color(CHALK,.86),narrow,1)
	else:
		var v=p+Vector2(0,68+(sin(ui.intro*2.7)*1.88 if ui.bob else 0.))
		ui.draw_circle(v,2.48 if ui.large else 2.18,Color(tone,.79),true,-1,true)

func caption_card(ui):
	var alpha=minf(1.,ui.date_time*1.55)
	ui.draw_set_transform(Vector2(.0,175.),PI,Vector2.ONE)
	ui.draw_texture_rect(ui.grad,Rect2(-ui.size.x,.0,ui.size.x,175.),false,Color(1.,1.,1.,.57*alpha))
	ui.draw_set_transform(Vector2.ZERO)
	var side=ui.date_card.split("    ·    ",true,1)
	print_ink(ui,side[0],Vector2(68,75),31,Color(CHALK,alpha),hand,0,1)
	if side.size()>1:print_ink(ui,side[1],Vector2(70,111),21,Color("cfdbcf",alpha),narrow,0,1)

func action(ui):
	var mid=ui.size*.5
	var at=Vector2(mid.x,ui.size.y-69)
	var close=ui.action!=""
	ui.draw_circle(mid,3.22,Color("10171d77"),true,-1,true)
	ui.draw_circle(mid,2.1 if close else 1.54,Color(CHALK,.91),true,-1,true)
	if close:
		ui.draw_arc(mid,7.8+.7*cos(ui.intro*2.8),0,TAU,35,Color(CHALK,.81),1.28,true)
		ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y-184,ui.size.x,184),false,Color(1,1,1,.78))
		var px=34 if ui.large else 28
		var w=hand.get_string_size(ui.action,0,-1,px).x
		print_ink(ui,"E",at-Vector2(w*.5+14,2),23,Color("f1d2a6"),narrow,1,2)
		print_ink(ui,ui.action,at+Vector2(17,0),px,CHALK,hand,1,2)
	elif ui.hint_time>0. and ui.bike_talk<=0.:
		ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y-185,ui.size.x,185),false)
		print_ink(ui,ui.hint,at,31 if ui.large else 25,CHALK,hand,1,1,ui.size.x*.8)
		if ui.guide!=Vector2.ZERO:
			var u=ui.guide.normalized()
			var p=mid+u*119.
			for j in [-1.,1.]:rule(ui,p,p-u.rotated(j*.55)*12.,OCHRE,2.)

func margin(ui):
	var ink=Color(CHALK,minf(1.,ui.journal_tip)*.88)
	print_ink(ui,"I   口袋      M   地图  ·  V   纸条      B   错题本",Vector2(ui.size.x-68,74),22,ink,narrow,2,1)

func paused(ui):
	ui.pass_card.draw(ui)
