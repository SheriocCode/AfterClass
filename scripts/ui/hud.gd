extends Control
var font
var press=preload("res://scripts/ui/edition.gd").new()
var home=preload("res://scripts/ui/river_map.gd").new()
var sleeve=preload("res://scripts/ui/sleeve.gd").new()
var west=false
var can_return=false
var postscript=""
var pen
var caption = ""
var margin_note=""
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
var asked=false
var exchange
var title = true
var paused = false
var pass_card=preload("res://scripts/ui/gate_pass.gd").new()
var drawing=false
var steam
var hands=false
var touch_time=0.
var touch_line=""
var touch_name=""
var touch_voice=""
var revisit=false
var final = false
var stack=preload("res://scripts/ui/keepsakes.gd").new()
var turning=false
var dial=false
var dial_again=false
var picked := 0
var epilogue = ""
var fade := 0.
var dot = true
var faces=[]
var intro := 0.
var amber := Color("ffcf89")
var white := Color("fff6e4")
var shade := Color("101720")
var grad := GradientTexture2D.new()
var lens := ShaderMaterial.new()
var veil := ColorRect.new()
var paper=preload("res://scripts/ui/study_leaf.gd").new()
var guide := Vector2.ZERO
var history=[]
var replay=preload("res://scripts/ui/transcript.gd").new()
var log_open=false
var form=false
var written=""
var reply=preload("res://scripts/ui/reply.gd").new()
var film=true
var bob=true
var sensitivity=1.
var tape_choice=false
var bookmark=""
var resume_label=""
var flash=0.
var dim_flash=true
var large=false
var game
var grain
var pocket=preload("res://scripts/ui/pocket.gd").new()
var journal=preload("res://scripts/ui/corrections.gd").new()
var veil_weight=1.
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
var leaf=0
const CONTENTS=preload("res://scripts/chapters/timetable.gd").CONTENTS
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
	press.surround(self,photo,.894)
	var p=photo.position
	var q=photo.end
	var ink=Color(press.MILK,.85)
	for h in [-1,1]:
		for v in [-1,1]:
			var dir=Vector2(h,v)
			var corner=photo.get_center()+dir*(photo.size*.5-Vector2(13,13))
			draw_polyline(PackedVector2Array([corner-Vector2(h*39,0),corner,corner-Vector2(0,v*39)]),ink,2.,true)
			var c=photo.get_center()+dir*Vector2(51,34)
			draw_polyline(PackedVector2Array([c-Vector2(h*16,0),c,c-Vector2(0,v*14)]),ink,1.6,true)
	draw_circle(photo.get_center(),2.,ink)
	press.print_ink(self,"1/250    F5.6    ISO 200",Vector2(p.x,p.y-29),20,press.PENCIL,press.mono)
	press.print_ink(self,str(focal)+" mm     01",Vector2(q.x,p.y-29),21,press.WHEAT,press.mono,2)
	press.print_ink(self,"鼠标或 WASD  取景         滚轮或 ↑ ↓  变焦         E 或左键  拍一张",Vector2(size.x*.5,q.y+56),27 if large else 23,press.MILK,press.hand,1,1,size.x*.86)


func remember(speaker,line):
	history.append([speaker,line])

func option_at(p):return reply.hit(self,p)
func choice_rect(j):return reply.pose(self)*reply.row(self,j)
func draw_log():replay.draw(self)

func form_card(mid):reply.receipt(self,mid)

# The action text is enough when we are looking straight at someone.
# Keep the ring over their book, desk or hands when there is a second target.
func looking_at_face():
	if faces.is_empty():return false
	var eye=get_viewport().get_camera_3d()
	if not eye:return false
	var forward=-eye.global_basis.z
	for actor in faces:
		if not actor.is_visible_in_tree():continue
		var eyes=1.12 if actor.seated else 1.54
		var to_face=actor.to_global(Vector3(0.,eyes+(.075 if actor.is_dad else .0),.083))-eye.global_position
		var depth=to_face.dot(forward)
		if depth>.02 and depth<3.45 and to_face.distance_squared_to(forward*depth)<.050625:
			return true
	return false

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
	paper.bind(self)
	grad.gradient=Gradient.new()
	grad.gradient.colors=PackedColorArray([Color("100e1000"),Color("110e11ee")])
	grad.fill_from=Vector2(.5,0)
	grad.fill_to=Vector2(.5,1)

func clue_visible():
	return asked and hint_time>0. and band=="" and not form

func tip(s,duration=5.):
	asked=false
	hint=s
	hint_time=duration

func _process(dt):
	journal.advance(dt)
	paper.step(self,dt)
	# The same light falls away when we stop or turn a page. Timers below
	# belong to the room and should not elapse while its book is open.
	var leaf=home.opened or album or log_open or journal.opened or pocket.opened
	var rest=2. if paused or leaf else (1. if title else 0.)
	veil_weight=move_toward(veil_weight,rest,dt*7.8) if bob else rest
	lens.set_shader_parameter("quiet",smoothstep(.0,1.,veil_weight)+smoothstep(1.,2.,veil_weight))
	if home.opened:
		home.step(dt)
		queue_redraw()
		return
	if title and not album and not paused:sleeve.advance(self,dt)
	if album:atlas.time+=dt
	if pocket.opened:pocket.prop.step(dt)
	elif log_open:replay.step(dt)
	elif paused:pass_card.advance(dt)
	if not paused and not album:
		if steam:steam.step(self,dt)
		if not log_open and not journal.opened:reply.advance(dt)
		if final and not journal.opened:stack.step(dt)
		if bike_talk<=0. or riding or action!="":hint_time-=dt
		touch_time-=dt
		if not riding: bike_talk-=dt
		intro+=dt
		flash=maxf(0.,flash-dt*2.4)
		date_time=maxf(0.,date_time-dt)
		band_time=maxf(0.,band_time-dt)
	lens.set_shader_parameter("darken",fade)
	queue_redraw()

func say(txt,pos,px=26,c=Color.WHITE,align=HORIZONTAL_ALIGNMENT_CENTER,hand=false):
	var f = pen if hand else font
	var w=f.get_string_size(txt,align,-1,px).x
	var left=pos-Vector2(w*.5 if align==HORIZONTAL_ALIGNMENT_CENTER else 0,0)
	if c!=shade:
		draw_string(f,left+Vector2(1,2),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(0,0,0,.46*c.a))
	draw_string(f,left,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func burst():
	return minf(.066,flash*.092) if dim_flash else flash

func _draw():
	if home.opened:
		home.draw(self)
		return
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
	if pocket.opened:
		pocket.draw(self)
		return
	if paused or final:
		if final:stack.draw(self)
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
	if flash>0.: draw_rect(Rect2(Vector2.ZERO,size),Color(1.,.95,.81,burst()))
	if date_time>0. and band=="" and not clue_visible():press.caption_card(self)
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
		press.print_ink(self,bike_speaker,Vector2(x,h-158),24,amber,press.narrow,1,1)
		press.print_ink(self,pedal_text,Vector2(x,h-96),33,press.CHALK,press.hand,1,2,size.x*.82)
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
		if steam:
			steam.draw(self)
			return
		draw_texture_rect(grad,Rect2(0,h-146,size.x,146),false)
		say("左键  画几笔        右键  擦去        E  "+("离开窗边" if revisit else "收回手"),Vector2(x,h-54),23,white)
		return
	if form: form_card(mid)
	if caption!="":press.dialogue(self)
	elif dot:
		press.action(self)
		if not hands and not riding and not drawing and not sketching and not form and band=="" and bike_talk<=0.:pocket.hem(self)

