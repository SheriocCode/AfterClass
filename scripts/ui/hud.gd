extends Control
var font
var press=preload("res://scripts/ui/edition.gd").new()
var west=false
var can_return=false
var postscript=""
var pen
var caption = ""
var riding=false
var sketching=false
var pedal_text=""
var bike_speaker=""
var bike_tip=""
var bike_talk=0.
var bike_help=0.
var offering = false
var who = ""
var options := []
var action = ""
var hint = ""
var hint_time = 0.
var title = true
var paused = false
var pass_card=preload("res://scripts/ui/gate_pass.gd").new()
var drawing=false
var hands=false
var touch_time=0.
var touch_line=""
var touch_name=""
var touch_voice=""
var revisit=false
var final = false
var turning=false
var dial=false
var dial_again=false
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
var replay=preload("res://scripts/ui/transcript.gd").new()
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
var game
var grain
var journal=preload("res://scripts/ui/corrections.gd").new()
var journal_tip=0.
var band=""
var band_time=0.
var date_card=""
var date_time=0.
var finder=false
var focal=50
# Side trips never replace a save from a play-through.
var album=false
var side_trip=false
var rain_note=false
var leaf=4
const CONTENTS=[
	["stop","序","最后一班车","六月 · 末班"],
	["newmate","一","新同桌","九月 · 开学"],
	["duty","二","值日生","十月 · 放学后"],
	["proof","三","月考","十一月 · 早读"],
	["ride","四","星期六","十一月 · 画室"],
	["girl","五","家长会那天","十二月 · 窗边"],
	["player","六","第七排","十二月 · 夜间点名"],
	["monday","七","换座","星期一 · 早自习"],
	["camera","八","毕业照","六月 · 东门"],
	["lastdesk","终","放学以后","四年后 · 旧教室"]
]
func title_row():return press.row(self,2)
func start_row():return press.row(self,0)
func resume_action(point):return press.resume_action(self,point)
var atlas=preload("res://scripts/ui/atlas.gd").new()
func album_input(g,ev,key,click):atlas.input(g,ev,key,click)
func draw_album():atlas.draw(self)
func film_rect():
	var h=minf(size.y*.79,size.x*.62)
	var dim=Vector2(1.5,1.)*h
	return Rect2((size-dim)*.5,dim)

func draw_finder():
	var photo=film_rect()
	var mat=Color(.014,.025,.029,.948)
	for i in range(2):
		draw_rect(Rect2(Vector2(0,(photo.end.y if i else 0.)),Vector2(size.x,photo.position.y)),mat)
		draw_rect(Rect2(Vector2((photo.end.x if i else 0.),photo.position.y),Vector2(photo.position.x,photo.size.y)),mat)
	var p=photo.position
	var q=photo.end
	var ink=Color(.97,.94,.81,.83)
	for h in [-1,1]:
		for v in [-1,1]:
			var dir=Vector2(h,v)
			var corner=photo.get_center()+dir*(photo.size*.5-Vector2(13,13))
			draw_polyline(PackedVector2Array([corner-Vector2(h*39,0),corner,corner-Vector2(0,v*39)]),ink,2.,true)
			var c=photo.get_center()+dir*Vector2(51,34)
			draw_polyline(PackedVector2Array([c-Vector2(h*16,0),c,c-Vector2(0,v*14)]),ink,1.6,true)
	draw_circle(photo.get_center(),2.,ink)
	say("1 / 250        F 5.6        ISO 200",Vector2(p.x,p.y-29),20,white,0)
	say(str(focal)+" mm      [ 01 ]",Vector2(q.x-153,p.y-29),20,amber,0)
	say("鼠标 / WASD    取景         滚轮 / ↑ ↓    变焦         E / 左键    拍一张",Vector2(size.x*.5,q.y+56),23,white)


func remember(speaker,line):
	history.append([speaker,line])

func option_at(p):
	if options.is_empty(): return -1
	for j in 2:
		if choice_rect(j).has_point(p): return j
	return -1

func choice_rect(j):return press.choice(self,j)
func draw_log():replay.draw(self)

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
	grain=r.grain_map
	pen=press.hand
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	lens.shader=preload("res://shaders/lens.gdshader")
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
	journal.advance(dt)
	if log_open:replay.step(dt)
	elif paused:pass_card.advance(dt)
	if not paused and not album:
		hint_time-=dt
		touch_time-=dt
		if not riding: bike_talk-=dt
		intro+=dt
		flash=maxf(0.,flash-dt*2.4)
		date_time=maxf(0.,date_time-dt)
		band_time=maxf(0.,band_time-dt)
		if caption=="":journal_tip=maxf(0.,journal_tip-dt)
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
	if album:
		draw_album()
		return
	if journal.opened:
		journal.draw(self)
		return
	if log_open:
		draw_log()
		return
	if paused or final:
		if final:press.ending(self)
		else:press.paused(self)
		return
	if title:
		press.title(self)
		return
	if fade>.98: return
	if game:
		game.draw(self)
		return
	if band!="" and caption=="":
		var strength=.78+.22*minf(1.,band_time)
		say(band,Vector2(69,73),25,Color(white,strength),0,true)
		say("F    翻面",Vector2(69,108),20,Color(amber,strength),0)
	if dial:
		draw_texture_rect(grad,Rect2(0,h-188,size.x,188),false)
		say("刚才打错了。再看看分机号。" if dial_again else "便签上有机修二班的号码",Vector2(x,h-103),23,amber,1,true)
		say("左键或数字键   拨号        退格   清空        E   代拨",Vector2(x,h-54),23,white)
		return
	if finder:
		draw_finder()
		return
	if flash>0.: draw_rect(Rect2(Vector2.ZERO,size),Color(1.,.95,.81,flash))
	if date_time>0. and band=="":press.caption_card(self)
	if journal_tip>0. and caption=="" and dot and not riding and not sketching:press.margin(self)
	if hands:
		if touch_time>0. or touch_line!="":
			draw_texture_rect(grad,Rect2(0,h-218,size.x,218),false)
		if touch_time>0.:
			say(touch_name,Vector2(x,h-144),23,amber,1,true)
			say(touch_voice,Vector2(x,h-101),28,white)
		say(touch_line,Vector2(x,h-47),22,white)
		return
	if not riding and bike_talk>0. and caption=="" and action=="":
		draw_texture_rect(grad,Rect2(0,h-202,size.x,202),false)
		say(bike_speaker,Vector2(x,h-149),22,amber,1,true)
		say(pedal_text,Vector2(x,h-104),27,white)
	if riding:
		if bike_talk>0. or bike_help>0.:
			draw_texture_rect(grad,Rect2(0,h-252,size.x,252),false)
		if bike_talk>0.:
			say(bike_speaker,Vector2(x,h-158),24,amber,1,true)
			say(pedal_text,Vector2(x,h-109),29,white)
		if bike_help>0.: say(bike_tip,Vector2(x,h-48),21,white)
		return
	if sketching:
		draw_texture_rect(grad,Rect2(0,h-129,size.x,129),false)
		say("左键  画画     右键  撤一笔     空格  让小满起稿     E  递给她",Vector2(x,h-52),22,white)
		return
	if drawing:
		draw_texture_rect(grad,Rect2(0,h-146,size.x,146),false)
		say("左键  画几笔        右键  擦去        E  "+("离开窗边" if revisit else "收回手"),Vector2(x,h-54),23,white)
		return
	if form: form_card(mid)
	if caption!="":press.dialogue(self)
	elif dot:press.action(self)

