extends RefCounted
# The scene stays in view. The same anchors drive labels, keyboard and pointer.
const SPOT=Vector2(287,0)
const BACK=Rect2(-256,-282,526,535)
var echo=""
var voice=""
const EV=[KEY_ESCAPE,KEY_M,KEY_B,KEY_BACKSPACE,KEY_R,KEY_Q,KEY_J,KEY_F,KEY_F8]
const K=["Esc","M","B","退格","R","Q","J","F","F8"]
const LABEL=["继续","翻旧事","错题本","回到刚才","回到标题","退出游戏","回北巷","设置","声音与电台"]
var tuner=preload("res://scripts/ui/receiver.gd").new()
var position=0.
var reverse=false
var cursor=0
var stamp_time=0.
var stamp="高二（三）班"
var scene_line=""
var note=""
var margin=""
var show_all=false
var actions=[]
var pos=Vector2(-200,-200)
var over_card=false
var hover_t=-1
var secret=false
var admission=""

# Keep the two useful coordinates. A school chapter has no place in
# Xiaoman's childhood, or when the player is reading a separate notebook.
func location(g,where):
	var u=g.ui
	var life=preload("res://scripts/chapters/seasons.gd").title(g.phase,"")
	var pieces=PackedStringArray()
	var used=(stamp+note).replace("（","").replace("）","").replace(" ","")
	if u.west:
		pieces.append(["雨廊","借阅室","广播站","暗房","乒乓球台","水房"][g.west.nearest(g)])
	else:
		if not u.home.active and not ("岁" in stamp or "那年" in stamp or g.phase=="oldfair") and life!="" and life not in used:
			pieces.append(life)
		for piece in where.replace("/"," ").split(" ",false):
			if piece not in used and piece not in pieces:pieces.append(piece)
		if pieces.size()>2:pieces.remove_at(1)
	if u.side_trip:pieces.append("选读")
	elif u.home.active:pieces.append("回北巷")
	return "   ·   ".join(pieces)

func keep_voice(u):
	echo=""
	voice=""
	if u.title or secret:return
	var line=""
	# An answer that is still being performed has not yet entered history.
	if u.caption!="" and u.options.is_empty():
		voice=u.who
		line=u.caption
	elif not u.history.is_empty():
		voice=u.history.back()[0]
		line=u.history.back()[1]
	line=line.strip_edges()
	if line=="" or line=="……":return
	echo="「"+line+"」"

func open(g):
	focus_line=-1
	position=0.
	reverse=false
	stamp_time=0.
	cursor=0
	over_card=false
	hover_t=-1
	var u=g.ui
	var chapter="序    最后一班车"
	for pair in u.journal.PLACE:
		if g.phase in pair[0].split(" "):
			chapter=pair[2].strip_edges()
			break
	note="乘车须知" if u.title else "下课了"
	if u.west:note="雨还没停"
	if u.caption!="":note="话说到一半"
	show_all=g.can_browse() or u.title
	margin=""
	actions=[0]
	if show_all and not u.title:actions.append(1)
	if u.can_return:actions.append(3)
	actions.append(7)
	actions.append(5 if u.title else 4)
	stamp="高二（三）班" if not g.phase in ["dorm","moonoven","halfstorey","stand","bags","swipe","walkout","camera","goodbye","blackrag","raincheck","eaves","sendoff","mailbox","lastdesk","lastglass"] else "高三（三）班"
	secret=g.phase in ["player","answer","satchel","roll","receipt","rewind"] or g.read.get("west_mix","")=="empty" and u.west or (g.phase=="walkout" and not g.read.has("returned_signal"))
	admission=""
	if u.title:admission="末班车过了县中，再往前就是老书店。"
	if g.phase in ["stop","alight","bus","notice","lastdesk","lastglass"]:
		stamp="二〇〇六年   六月"
		note="等一会儿" if not u.title and u.caption=="" else note
		if not u.title:admission="下回来的时候，站牌得往西挪一挪。" if g.read.has("notice") else ""
	elif g.phase=="midnight":
		admission="第三锅。奶奶还在剥蒜。"
		if u.caption=="":note="北巷十二号    ·    圆桌边"
	elif g.phase in ["northyard","yardmeal"]:
		admission="院里的旺火亮到初一早上。" if g.phase=="yardmeal" else "春联卷在一起，有记号的朝外。"
		if u.caption=="":note="北巷十二号    ·    院子里"
	elif g.phase in ["snowcut","nightline","firelight"]:
		admission="三十八号，电话能打通吗？" if g.read.has("eve_paper") else "最后一点糨糊，给我留着。"
		if u.caption=="":note="看看剪出了几瓣" if u.game==g.eve.scissors else "除夕，北巷十二号"
	elif g.phase in ["sendoff","mailbox"]:
		if g.phase=="sendoff":
			admission="头班车，六点十分。"
			if u.caption=="":note="帮她装行李" if u.game==g.station.bag else "等车"
		else:
			admission="最后开箱，下午四点半。"
			if u.caption=="":note="挑邮票" if u.game==g.station.letter else "寄照片"
	elif g.phase in ["blackrag","raincheck"]:
		admission="第四把伞，在我这儿。" if g.read.has("june_drip") else "等考完了，我想……"
		if u.caption=="":note="擦一半的黑板" if u.game==g.june.duster else "在等雨停"
	elif g.phase in ["dub","dub_gate"]:
		admission="带子很短。先别摁录音。" if not g.read.has("duet") else "十一月十一，画两个轱辘。"
		if u.caption=="":note="先按暂停"
	elif g.phase in ["ride","racks","uphill","snack","downhill","palace","paper","study"]:
		admission="今天星期六。"
		if u.caption=="":note="歇会儿"
	elif g.phase=="gatehouse":
		stamp="家长会    初雪"
		admission="七只手套，谁也没说少。"
		if u.caption=="":note="在暖气边等她"
	elif g.phase=="reopen":
		stamp="二〇〇六年    六月"
		admission="窗台底下还留着一排小钉子。"
		if u.caption=="":note="北窗开了"
	elif g.phase=="beanmorning":
		stamp="陈小满    八岁"
		admission="我妈昨天就起床了。" if g.read.has("bean_lesson") else "妈的毛巾，挂得比我高一点儿。"
		if u.game==g.beans.leaves:
			note="隔着街吹"
			margin="回去吹一声。E 等她回，X 过会儿再来。"
		elif u.game==g.beans.peel:
			note="第一张豆皮"
			margin="回去以后，按 F 请王姨扶一下筷子。"
		elif u.caption=="":note="我去接妈妈"
	elif g.phase=="waterlane":
		stamp="远然    那年夏天"
		admission={"dry":"最后那一下，刚好落在石头上。","wet":"鞋倒过来，里面还有一捧水。"}.get(g.read.get("creek_cross",""),"奶奶，我另一只鞋呢？")
		if u.caption=="":note="在水边蹲会儿"
	elif g.phase=="peachyard":
		stamp="七月    后巷六号"
		if u.caption=="":note="乘凉"
		admission="一人一把勺子。还有一只缸子。"
		if g.read.has("peach_name"):admission="我坐在秋兰同学旁边。" if g.read.peach_name=="school" else "这俩字，咱俩一人写一个。"
		if u.game==g.peach.dishes:margin="空格舀。方向换碗。E 开吃，X 起身。"
	elif g.phase=="studio":
		stamp="七月    向阳照相馆"
		admission="灯底下那个，能不能别动？"
		if u.caption=="":note="试光"
		if u.game==g.studio.paste:margin="空格揭，F 帮忙。E 粘好，X 歇会儿。"
		elif u.game==g.studio.camera:
			margin="F 挤一挤，空格拍。H 看怎么摆。"
			if u.game.album.size()==u.game.MAXIMUM:
				margin="王杰想给咱俩拍一张。可卷儿已经用完了。" if u.game.spare else "卷儿到头了。X 放下，去挂历后边。"
		elif u.game==g.studio.wet:margin="晃到两边都有影儿。空格两个人一起。"
		elif g.read.has("photo_given"):admission="我替它坐了十七年。今儿我下班了。"
		elif g.read.has("photo_roll"):admission="片号抄好了，搁我这儿丢不了。"
	elif g.phase=="moonoven":
		stamp="八月十四    镇上"
		admission="你把手挪开一点儿，我给你写名。"
		if u.caption=="":note="等最后两盘"
		if u.game==g.batch.bake:margin="先拉出来的那一盘，火就小了。"
		elif u.game==g.batch.tie:margin="还给你留着半截红线。"
		elif u.game==g.batch.halves:margin="烫。换一只手。"
	elif g.phase=="halfstorey":
		stamp="二〇〇二年    元旦"
		admission="姥姥在楼上，搬家的人在楼下。"
		if u.caption=="":note="还没搬完"
		if u.game==g.loft.tale:margin="没画完的地方，下回还在。"
		elif u.game==g.loft.pear:margin="顺着裂纹敲。八块冰，慢慢剥。"
	elif g.phase=="oldfair":
		stamp="河湾    过会"
		admission="谁家的篮子，提手上有个豁？"
		if u.caption=="":note="在树底下乘凉"
	elif g.phase=="backhill":
		stamp="那年十月"
		admission="够得着那辆车了么？"
		if u.caption=="":note="爸爸在烤山药蛋"
	elif u.game==g.garden.hatch:
		stamp="远然    五岁"
		note="马圈里没有马"
		admission="白白，你挪个地方。"
		margin="等它吃过一粒米。X 歇会儿，J 里留折角。"
		if u.game.phase=="raise":margin="方向键找太阳。F 举起来，E 去找白白。"
		elif u.game.phase in ["choose","tuck","listen"]:margin="两处都暖和。E 放下，再按一回给它盖好。"
	elif g.phase=="homebus":
		stamp="回县城   17:40"
		admission="奶奶还在门口站着。"
		if u.caption=="":note="等咱俩上车"
	elif g.phase=="longstreet":
		stamp="二〇〇一年   暑假"
		if u.caption=="":note="在街上逛逛"
		admission="两个孩子。一个天没亮就醒了，一个睡到晌午。" if g.read.has("bean_call") else "屋里那么响的钟，没把他吵醒。"
	elif g.phase in ["village","apricot","hill"]:
		stamp="二〇〇一年   暑假"
		if u.caption=="":note="乘会儿凉"
		admission="你看，这个院子里，影子走得最快。"
	elif g.phase=="dorm":
		note="熄灯了"
		admission="三〇六还醒着两个人。"
		if g.read.has("jar_seen"):admission={"yard":"晾衣绳上还有一件大号的短袖。","bus":"这班车，谁也不用下。","whale":"那条鲸的尾巴还在三〇六。"}[g.read.jar_seen]
		elif g.read.has("jar_mask"):admission="手电没拆电池，接着照。"
	elif g.phase in ["duty","erase","soda","caps","girl","book","drawer","orange","podium","door"]:
		admission="今天值日，等我敲两下。" if g.read.has("knock_twice") or g.read.has("duty") else "放学后请从东门出校。"
	if u.west:
		stamp="西教学楼"
		admission="下课十分钟，借给你了。" if g.read.has("west_card") else "雨小点儿再走。"
	if secret:admission="已离校    21:47" if g.phase=="walkout" else "本人尚未离校"
	if u.exchange:
		stamp="十二月十八日    星期一"
		note="隔了两排"
		chapter="高二三班"
	scene_line=location(g,chapter)
	keep_voice(u)
	pos=u.get_local_mouse_position()

func advance(dt):
	if tuner.active:tuner.advance(dt)
	var target=1. if reverse else 0.
	position=move_toward(position,target,dt*3.64)
	stamp_time+=dt

func hinge(u):
	return Transform2D(0.,u.size*.5+SPOT)

# The paused picture is still the place where we stood. Only the commands
# for this stop are on its front. F turns to controls, F8 still tunes directly.
func shown(u):
	if reverse:return [0,8,5] if u.title else [0,8,7,5]
	return actions

func center(u,id):
	var rows=shown(u)
	var j=rows.find(id)
	return u.size*.5+Vector2(-563,85+(j-(rows.size()-1)*.5)*66.)

func zone(u,id):
	if id not in shown(u):return Rect2()
	return Rect2(center(u,id)+Vector2(-28,-44),Vector2(292,63))

func hit(u,mouse):
	over_card=reverse and BACK.has_point(hinge(u).affine_inverse()*mouse)
	var list=shown(u)
	for id in list:
		if zone(u,id).has_point(mouse):
			cursor=list.find(id)
			return EV[id]
	if over_card and position>.98:
		var q=hinge(u).affine_inverse()*mouse
		for n in 7:
			if setting_zone(n).has_point(q):
				hover_t=n
				if not n in [3,4] and q.x>15.:
					var left=q.x<(choice(n,0).x+choice(n,1).x)*.5
					if state(u,n)==left:return 0
				return SET_KEYS[n]
	return 0

func respond(g,event,k,click):
	if tuner.active:return tuner.respond(g,event,k)
	var u=g.ui
	var right=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT
	if event is InputEventMouse and (pos!=event.position or click):
		pos=event.position
		focus_line=-1
		hover_t=-1
		var command=hit(u,pos)
		if click:k=command
	if k and not click:hover_t=-1
	var list=shown(u)
	cursor=clampi(cursor,0,list.size()-1)
	if reverse:
		if focus_line==-1 and k==KEY_RIGHT:
			focus_line=0
			hover_t=-1
			return -1
		if focus_line>=0:
			if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
				focus_line=posmod(focus_line+(1 if k in [KEY_S,KEY_DOWN] else -1),SIDE.size())
				return -1
			var row=SIDE[focus_line]
			if k in [KEY_ENTER,KEY_SPACE]:return SET_KEYS[row]
			if k in [KEY_LEFT,KEY_RIGHT] and row==3:return KEY_MINUS if k==KEY_LEFT else KEY_EQUAL
			if k==KEY_LEFT:
				focus_line=-1
				return -1
			if k==KEY_RIGHT:return -1
	if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		cursor=posmod(cursor+(1 if k in [KEY_S,KEY_DOWN] else -1),list.size())
		return -1
	if k==KEY_ENTER:k=EV[list[cursor]]
	if k==KEY_F8:
		tuner.open(g)
		return -1
	if k in [KEY_F,KEY_TAB,KEY_LEFT,KEY_RIGHT] or right:
		reverse=not reverse
		focus_line=-1
		cursor=0
		hover_t=-1
		u.journal.rustle()
		return -1
	if k==KEY_J:
		if show_all and not u.side_trip and not u.west:
			g.pause_game(false)
			u.home.open(g)
		return -1
	if k in [KEY_M,KEY_B,KEY_G,KEY_N,KEY_I]:
		if not show_all or (u.title and k in [KEY_I,KEY_B,KEY_N]):return -1
		g.pause_game(false)
	return k

const SET_KEYS=[KEY_F6,KEY_F7,KEY_F11,KEY_MINUS,KEY_EQUAL,KEY_F9,KEY_F10]
const SIDE=[6,5,0,1,2,3]
const NAMES=["镜头","走路","画幅","","","闪光","对白"]
const STYLES=[["旧胶片","清晰"],["随脚步","平稳"],["全屏","窗口"],[],[],["减弱","原样"],["大字","常规"]]
const KEY_HINT=["F6","F7","F11","−","＋","F9","F10"]
var focus_line=-1

func setting_zone(n):
	if n in [3,4]:return Rect2(31+(n-3)*132,158,87,63)
	var h=[-50,9,68,0,0,-136,-196][n]
	return Rect2(-247,h,506,57)

func choice(n,half):
	return Vector2(76+123*half,setting_zone(n).get_center().y)

func state(u,n):
	return [u.film,u.bob,u.get_window().mode==Window.MODE_FULLSCREEN,false,false,u.dim_flash,u.large][n]

func accent(u,p,w):
	var ink=Color("f5c283")
	u.reply.pencil(u,p+Vector2(-w*.55,8),p+Vector2(w*.54,6),ink,1.77)
	u.reply.pencil(u,p+Vector2(-w*.41,10),p+Vector2(w*.13,11),Color(ink,.53),1.06)

func settings(u):
	var d=u.press
	var focus=d.WHEAT
	var text=d.MILK
	var dim=d.PENCIL
	var drift=Vector2((1.-position)*17.,0.) if u.bob else Vector2.ZERO
	u.draw_set_transform(hinge(u).origin+drift)
	var example="「下一站，县中。」" if u.title else "「下课了。再坐会儿吧。」"
	if echo!="":example=echo
	elif admission!="" and not u.title:example="「"+admission+"」"
	if example.length()>15:example=example.left(13)+"…」"
	d.print_ink(u,example,Vector2(-253,-246),43 if u.large else 34,d.CHALK,d.hand,0,2,523)
	for n in SIDE:
		var stop=setting_zone(n).get_center()
		var picked=hover_t==n or (focus_line>=0 and SIDE[focus_line]==n)
		var at=Vector2(-219,stop.y+9.)
		if picked:d.corner(u,at-Vector2(12,11),focus)
		if n==3:
			d.print_ink(u,"转头",at,28,focus if picked else text,d.hand,0,1)
			d.print_ink(u,str(roundi(u.sensitivity*100))+"%",at+Vector2(120,-1),26,dim,d.narrow,0,1)
			for key in [3,4]:
				var plus=setting_zone(key).get_center()+Vector2(0,11)
				d.print_ink(u,KEY_HINT[key],plus,34,focus if hover_t==key or picked else text,d.hand,1,1)
			continue
		d.print_ink(u,NAMES[n],at,28,focus if picked else text,d.hand,0,1)
		d.print_ink(u,KEY_HINT[n],at+Vector2(83,-2),19,dim,d.narrow,0,1)
		for half in 2:
			var p=choice(n,half)+Vector2(.0,9.)
			var active=state(u,n)==(half==0)
			var w=d.print_ink(u,STYLES[n][half],p,26 if active else 24,focus if active else dim,d.hand,1,1)
			if active:accent(u,p,w)
	u.draw_set_transform(Vector2.ZERO)
	var foot=u.size*.5+Vector2(-564,301)
	d.print_ink(u,"WASD    走动　　　 E    互动　　 右键    近看",foot,22,dim,d.hand,0,1,537)
	if show_all:d.print_ink(u,"H    找方向　　 Tab    回看　　 M    翻旧事",foot+Vector2(0,43),22,dim,d.hand,0,1,537)
	if focus_line>=0:
		var keys="←  →   调整     Esc   继续" if SIDE[focus_line]==3 else "↑  ↓     Enter    切换        ←    返回"
		d.print_ink(u,keys,u.size*.5+Vector2(293,321),22,text,d.narrow,1,1,493)

func draw(u):
	var d=u.press
	var mid=u.size*.5
	d.lamplight(u,.59 if reverse else .234)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.45,u.size.x,u.size.y*.55),false,Color(1.,1.,1.,.76))
	if tuner.active:
		tuner.draw(u)
		return
	var pos0=mid+Vector2(-564,-232)
	var warm=d.WHEAT
	var milk=d.MILK
	var cool=d.PENCIL
	var label=stamp if not u.title else "七路末班车"
	d.print_ink(u,label,pos0+Vector2(0,-38),22,cool,d.hand,0,1)
	d.print_ink(u,note,pos0+Vector2(-4,42),53,milk,d.hand,0,1,545)
	if not u.title:d.print_ink(u,scene_line,pos0+Vector2(0,92),23,cool,d.hand,0,1,540)
	var list=shown(u)
	for i in list.size():
		var j=list[i]
		var focus=cursor==i and focus_line<0 and hover_t<0
		var at=center(u,j)
		if focus:d.corner(u,at+Vector2(-17,-13),warm)
		var words=LABEL[j]
		if j==0:words="返回" if u.title else "继续"
		if j==7 and reverse:words="收起设置"
		var w=d.print_ink(u,words,at,34 if focus else 30,warm if focus else milk,d.hand,0,1)
		if focus:d.print_ink(u,K[j],at+Vector2(w+24,-2),21,Color(warm,.87),d.narrow)
	if reverse:
		settings(u)
	else:
		var pt=mid+Vector2(590,276)
		var hearing=echo!="" and not secret
		var words=echo if hearing else admission
		var extra="" if secret else margin
		var px=34 if u.large else 28
		var rows=d.wrap_line(words,d.hand,px,630.) if words!="" else []
		var step=px+14
		if extra!="":
			d.print_ink(u,extra,pt,25 if u.large else 23,cool,d.hand,2,1,632)
			pt.y-=step
		pt.y-=maxi(0,rows.size()-1)*step
		if hearing and voice!="":
			d.print_ink(u,voice.replace("   /   ","  ·  "),pt-Vector2(0,step),26 if u.large else 23,warm,d.hand,2,1,636)
		for line in rows:
			d.print_ink(u,line,pt,px,Color("efb59a") if secret else Color(milk,.94),d.hand,2,2,639)
			pt.y+=step
