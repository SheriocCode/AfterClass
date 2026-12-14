extends Control
var font
var pen
var caption = ""
var offering = false
var who = ""
var options := []
var action = ""
var hint = ""
var hint_time = 0.
var title = true
var paused = false
var drawing=false
var revisit=false
var final = false
var page := -1
var picked := 0
var epilogue = ""
var fade := 0.
var dot = true
var intro := 0.
var amber := Color("ffcf89")
var white := Color("fff6e4")
var shade := Color("101720")
var grad := GradientTexture2D.new()
var lens := ShaderMaterial.new()
var veil := ColorRect.new()
var guide := Vector2.ZERO
var history=[]
var offset=0
var log_open=false
var form=false
var written=""
var film=true
var bob=true
var sensitivity=1.
var tape_choice=false
var bookmark=""
var resume_label=""
var flash=0.
var date_card=""
var date_time=0.


func remember(speaker,line):
	history.append([speaker,line])
	offset=0

func option_at(p):
	if options.is_empty(): return -1
	for j in 2:
		if choice_rect(j).has_point(p): return j
	return -1

func choice_rect(j):
	return Rect2(size.x*.5-347,size.y-136+53*j,694,46)

func draw_log():
	draw_rect(Rect2(Vector2.ZERO,size),Color(.017,.03,.034,.95))
	var x=size.x*.5-503
	var top=size.y*.5-327
	say("对 话 回 看",Vector2(x,top),36,white,0,true)
	draw_line(Vector2(x,top+34),Vector2(x+1006,top+34),Color(.93,.83,.62,.37),1.5)
	var start=maxi(0,history.size()-10-offset)
	for n in range(start,mini(history.size(),start+10)):
		var pair=history[n]
		var y=top+99+(n-start)*56
		var speaker=pair[0].split("   /")[0]
		say(speaker,Vector2(x,y),22,amber,0,true)
		var px=minf(24.,835./maxi(1,pair[1].length()))
		say(pair[1],Vector2(x+162,y),int(px),white,0)
	say("滚轮 / 上下键   翻阅          Tab / Esc   返回",Vector2(size.x*.5,top+685),20,amber)

func form_card(mid):
	draw_rect(Rect2(Vector2.ZERO,size),Color(.025,.036,.046,.52))
	draw_set_transform(mid-Vector2(0,84),-.023,Vector2.ONE)
	draw_rect(Rect2(-372,-223,756,458),Color(.035,.028,.026,.52))
	draw_rect(Rect2(-378,-231,756,462),Color("e3d8bb"))
	draw_rect(Rect2(-342,-133,684,322),Color("706954"),false,1.5)
	say("家 长 会 回 执",Vector2(0,-167),38,shade,1,true)
	for y in [-71,104]:
		draw_line(Vector2(-342,y),Vector2(342,y),Color("6f6654"),1.4)
	say("高二（三）班       姓名    周 远",Vector2(-314,-91),24,shade,0,true)
	say("你希望家长回家后做的第一件事？",Vector2(-314,-21),26,shade,0,true)
	draw_line(Vector2(-309,66),Vector2(304,66),Color("96917c"),1.5)
	if written!="":
		say(written,Vector2(-269,51),33,Color("2a4360"),0,true)
	say("家长签名    ______________",Vector2(16,161),23,shade,0,true)
	draw_set_transform(Vector2.ZERO)

func init(r):
	font=r.sans
	pen=r.serif
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.shader=preload("res://scripts/lens.gdshader")
	veil.material=lens
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	get_parent().add_child(veil)
	get_parent().move_child(veil,0)
	grad.gradient=Gradient.new()
	grad.gradient.colors=PackedColorArray([Color("07111900"),Color("060c13f5")])
	grad.fill_from=Vector2(.5,0)
	grad.fill_to=Vector2(.5,1)

func tip(s,duration=5.):
	hint=s
	hint_time=duration

func _process(dt):
	if not paused:
		hint_time-=dt
		intro+=dt
		flash=maxf(0.,flash-dt*2.4)
		date_time=maxf(0.,date_time-dt)
	lens.set_shader_parameter("darken",fade)
	queue_redraw()

func say(txt,pos,px=26,c=Color.WHITE,align=HORIZONTAL_ALIGNMENT_CENTER,hand=false):
	var f = pen if hand else font
	var w=f.get_string_size(txt,align,-1,px).x
	var left=pos-Vector2(w*.5 if align==HORIZONTAL_ALIGNMENT_CENTER else 0,0)
	if c!=shade:
		draw_string(f,left+Vector2(1,2),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(0,0,0,.46*c.a))
	draw_string(f,left,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func _draw():
	var mid=size*.5
	var x=mid.x
	var h=size.y
	if log_open:
		draw_log()
		return
	if paused or final:
		draw_rect(Rect2(Vector2.ZERO,size),Color(.018,.04,.059,.89))
		say("放 学 以 后" if final else "暂 停",mid+Vector2(0,-128),58,white,1,true)
		if not final and bookmark!="": say("最近存档    "+bookmark,mid+Vector2(0,-66),21,amber,1,true)
		if final:
			say(epilogue,mid+Vector2(0,-14),25,white)
			say("夏  ·  二〇二六     /     完",mid+Vector2(0,62),23,amber,1,true)
		else:
			say("W A S D   移动       鼠标   环顾       右键   近看       E / 左键   互动",mid+Vector2(0,-10),23,white)
			say("H   方向提示        Tab   对话回看        1 / 2   选择        F11   全屏",mid+Vector2(0,36),21,white)
			say("F6   旧镜头 "+("开" if film else "关")+"       F7   走路晃动 "+("开" if bob else "关")+"       − / +   鼠标灵敏度 "+str(roundi(sensitivity*100))+"%",mid+Vector2(0,94),21,amber)
		say("R   回到标题          Q   退出" if final else "Esc   继续          R   回到标题          Q   退出",mid+Vector2(0,164),23,amber)
		return
	if title:
		draw_texture_rect(grad,Rect2(0,h*.19,size.x,h*.85),false)
		var at=Vector2(size.x*.083,h*.62)
		draw_rect(Rect2(at+Vector2(2,-133),Vector2(42,3)),amber)
		say("二〇二六年  ·  六月       19:30",at+Vector2(0,-91),23,amber,0,true)
		say("放学以后",at,78,white,0,true)
		say("E    从末班车开始",at+Vector2(3,79),25,Color(1,.94,.8,.83+.16*sin(intro*3)),0)
		if resume_label!="":
			say("←   "+resume_label+"   →        回车  续玩",at+Vector2(3,131),22,amber,0,true)
		return
	if fade>.98: return
	if flash>0.: draw_rect(Rect2(Vector2.ZERO,size),Color(1.,.95,.81,flash))
	if date_time>0.:
		say(date_card,Vector2(63,72),27,Color(1.,.97,.84,minf(1.,date_time)),0,true)
	if drawing:
		draw_texture_rect(grad,Rect2(0,h-146,size.x,146),false)
		say("左键  画几笔        右键  擦去        E  "+("离开窗边" if revisit else "收回手"),Vector2(x,h-54),23,white)
		return
	if page>=0: sketch(mid)
	if form: form_card(mid)
	if caption!="":
		draw_texture_rect(grad,Rect2(0,h-325,size.x,325),false)
		var base=h-114 if options.is_empty() else h-177
		if who!="" and not options.size(): say(who,Vector2(x,base-52),25,amber,1,true)
		if not options.size(): say(caption,Vector2(x,base),30,white)
		if options.is_empty():
			if offering:
				say("E   接过铁盒",Vector2(x,h-48),21,amber)
			elif history.size()<=2:
				say("E   继续     ·     Tab   回看",Vector2(x,h-48),18,Color("dac9ac"))
			else:
				draw_circle(Vector2(x,h-56),2.6,Color(1,.94,.8,.48+.24*sin(intro*3)))
		else:
			for i in options.size():
				var rect=choice_rect(i)
				draw_rect(rect,Color(.06,.093,.094,.91) if picked==i else Color(.036,.045,.048,.82))
				if picked==i: draw_rect(Rect2(rect.position,Vector2(3,46)),amber)
				say(str(i+1)+"      "+options[i],rect.position+Vector2(25,31),23,amber if picked==i else white,0)
	elif dot:
		draw_circle(mid,3.7,Color(0,0,0,.32))
		draw_circle(mid,2.2,Color(1,.96,.86,.78))
		if action!="":
			draw_arc(mid,8,0,TAU,32,Color(1,.92,.73,.86),1.4,true)
			draw_texture_rect(grad,Rect2(0,h-145,size.x,145),false)
			say("E    "+action,Vector2(x,h-54),23,white,1,true)
		elif hint_time>0:
			draw_texture_rect(grad,Rect2(0,h-183,size.x,183),false)
			say(hint,Vector2(x,h-57),23,white)
			if guide!=Vector2.ZERO:
				var u=guide.normalized()
				var p=mid+u*132
				draw_line(p,p-u.rotated(.57)*12,amber,2,true)
				draw_line(p,p-u.rotated(-.57)*12,amber,2,true)

func line(points):
	draw_polyline(PackedVector2Array(points),Color("474248"),2.4,true)

func sketch(mid):
	draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,.5))
	draw_set_transform(mid+Vector2(0,-83),-.043,Vector2.ONE)
	draw_rect(Rect2(-317,-275,634,550),Color("803e35"))
	draw_rect(Rect2(-310,-267,620,534),Color("ecdebc"))
	for i in 19:
		draw_circle(Vector2(-285,-239+i*26),5,Color("806f55"))
	say(["十一月廿六  /  雪","十二月三日  /  第六节","十二月十日  /  放学后"][page],Vector2(-232,-204),23,shade,0,true)
	if page==0:
		for i in 3:
			var x=-205+i*145
			draw_rect(Rect2(x,-109,137,229),Color("49414a"),false,3)
			draw_line(Vector2(x,-43),Vector2(x+137,-43),shade,2)
			for j in 3:
				draw_line(Vector2(x+27+j*43,-47),Vector2(x+26+j*43,119),shade,1.)
		for i in 4:
			var x=-154+i*91
			line([Vector2(x,112),Vector2(x+4,40),Vector2(x-12,7),Vector2(x+3,35),Vector2(x+10,-22),Vector2(x+11,26),Vector2(x+36,-7)])
		say("窗户上的冰花，第一节课还在。",Vector2(0,200),25,shade,1,true)
	else:
		# Graphite contour study of a student with his sleeves rolled up
		draw_set_transform(mid+Vector2(0,-83),-.043,Vector2(1.,1.))
		line([Vector2(-213,122),Vector2(197,123),Vector2(244,146),Vector2(-181,144),Vector2(-214,122)])
		line([Vector2(-169,114),Vector2(-151,-21),Vector2(-118,-60),Vector2(-51,-76),Vector2(-37,-134),Vector2(34,-145),Vector2(71,-115),Vector2(65,-74),Vector2(53,-44),Vector2(43,-15),Vector2(8,0),Vector2(-22,-16),Vector2(-51,-41),Vector2(-63,-4),Vector2(-6,52)])
		line([Vector2(-47,-61),Vector2(-72,-111),Vector2(-34,-156),Vector2(7,-149),Vector2(64,-161),Vector2(54,-145),Vector2(91,-129),Vector2(78,-122),Vector2(89,-76),Vector2(50,-104),Vector2(51,-83),Vector2(4,-94),Vector2(-15,-61),Vector2(-21,-77),Vector2(-39,-65)])
		line([Vector2(2,-56),Vector2(20,-45),Vector2(31,-44)])
		line([Vector2(-114,8),Vector2(-99,80),Vector2(20,74),Vector2(39,109),Vector2(-94,121),Vector2(-152,110)])
		line([Vector2(10,72),Vector2(51,65),Vector2(87,79),Vector2(99,93),Vector2(86,101),Vector2(65,87),Vector2(56,105),Vector2(37,106)])
		line([Vector2(28,1),Vector2(67,8),Vector2(140,91),Vector2(115,121),Vector2(82,110)])
		for i in 18:
			draw_line(Vector2(-56+i*6,-122),Vector2(-35+i*6,-99),shade,1,true)
		if page==1:
			draw_line(Vector2(57,34),Vector2(94,119),shade,4)
			say("修一支笔，动用了两支好笔。",Vector2(0,200),25,shade,1,true)
		else:
			for i in 3:
				draw_rect(Rect2(135,108-16*i,84,15),shade,false,2)
			say("他在给我写便利贴。我假装没看见。",Vector2(0,200),25,shade,1,true)
	draw_set_transform(Vector2.ZERO)
