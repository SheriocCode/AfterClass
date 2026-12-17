extends RefCounted
# The scene stays in view. The same anchors drive labels, keyboard and pointer.
const SPOT=Vector2(287,0)
const BACK=Rect2(-253,-291,516,560)
var echo=""
const EV=[KEY_ESCAPE,KEY_M,KEY_B,KEY_BACKSPACE,KEY_R,KEY_Q,KEY_J]
const K=["Esc","M","B","退格","R","Q","J"]
const LABEL=["继续游戏","剧情地图","翻错题本","回到刚才","回到标题","退出游戏","回北巷"]
var tuner=preload("res://scripts/ui/receiver.gd").new()
var over_freq=false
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

func open(g):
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
	if u.west:chapter="西楼   "+["雨廊","借阅室","广播站","暗房","乒乓球台","水房"][g.west.nearest(g)]
	if u.title:chapter="县中   末班车"
	scene_line=chapter.replace("   ","   ·   ").replace(" / "," · ")
	if u.side_trip:scene_line+="    /    选读"
	elif u.home.active:scene_line+="    /    J   回北巷"
	note="乘车须知" if u.title else "下课了"
	if u.west:note="雨还没停"
	if u.caption!="":note="话说到一半"
	show_all=g.can_browse() or u.title
	margin="走动时按 M 看地图，再按 V 看课间纸条"
	actions=[0]
	if show_all:
		actions.append(1)
		if not u.side_trip and not u.west:actions.append(6)
		if not u.title:actions.append(2)
	if u.can_return: actions.append(3)
	if not u.title:actions.append(4)
	actions.append(5)
	stamp="高二（三）班" if not g.phase in ["dorm","moonoven","halfstorey","stand","bags","swipe","walkout","camera","goodbye","blackrag","raincheck","eaves","sendoff","mailbox","lastdesk","lastglass"] else "高三（三）班"
	secret=g.phase in ["player","answer","satchel","roll","receipt","rewind"] or g.read.get("west_mix","")=="empty" and u.west or (g.phase=="walkout" and not g.read.has("returned_signal"))
	echo=""
	admission=""
	if u.title:
		admission="末班车到县中就不往前走了。"
	elif not u.history.is_empty():
		var words=u.history.back()[1].strip_edges()
		if words!="" and words.length()<=25:echo="「"+words+"」"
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
		elif u.game==g.studio.camera:margin="空格拍，X 放下。F 再挤一个人。"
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
	pos=u.get_local_mouse_position()
	over_freq=false

func advance(dt):
	if tuner.active:tuner.advance(dt)
	var target=1. if reverse else 0.
	position=move_toward(position,target,dt*3.64)
	stamp_time+=dt

func hinge(u):
	return Transform2D(0.,u.size*.5+SPOT)

func center(u,id):
	var i=actions.find(id)
	var n=actions.size()
	var step=minf(67.,321./(n-1))
	return u.size*.5+Vector2(-583,86+(i-(n-1)*.5)*step)

func zone(u,id):
	var h=minf(63.,321./(actions.size()-1)-1.)
	return Rect2(center(u,id)+Vector2(-28,-h*.5-10),Vector2(425,h))

func hit(u,mouse):
	var delta=mouse-u.size*.5
	over_freq=Rect2(-616,323,184,79).has_point(delta)
	if over_freq:
		over_card=false
		return KEY_F8
	over_card=(reverse and BACK.has_point(hinge(u).affine_inverse()*mouse)) or Rect2(u.size*.5+Vector2(336,320),Vector2(284,83)).has_point(mouse)
	for id in actions:
		if zone(u,id).has_point(mouse):
			cursor=actions.find(id)
			return EV[id]
	if over_card:
		if position>.98:
			var q=hinge(u).affine_inverse()*mouse
			for n in 7:
				if setting_zone(n).has_point(q):
					hover_t=n
					# A click on 开 or 关 selects that state. The label toggles it.
					if n in [5,6] and q.x>52. and (u.large if n==6 else u.dim_flash)==(q.x<117.):return 0
					if n<3 and q.y>setting_zone(n).get_center().y+5.:
						var on=[u.film,u.bob,u.get_window().mode==Window.MODE_FULLSCREEN][n]
						if on==(q.x<setting_zone(n).get_center().x):return 0
					return [KEY_F6,KEY_F7,KEY_F11,KEY_MINUS,KEY_EQUAL,KEY_F9,KEY_F10][n]
		return KEY_F
	return 0

func respond(g,event,k,click):
	if tuner.active:return tuner.respond(g,event,k)
	var u=g.ui
	var right=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT
	if event is InputEventMouse and (pos!=event.position or click):
		pos=event.position
		hover_t=-1
		var command=hit(u,pos)
		if click:k=command
	if k==KEY_F8:
		tuner.open(g)
		return -1
	if k in [KEY_F,KEY_TAB,KEY_LEFT,KEY_RIGHT] or right:
		reverse=not reverse
		hover_t=-1
		u.journal.rustle()
		return -1
	if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		cursor=posmod(cursor+(1 if k in [KEY_S,KEY_DOWN] else -1),actions.size())
		return -1
	if k==KEY_ENTER:k=EV[actions[cursor]]
	if k==KEY_J:
		if 6 in actions:
			g.pause_game(false)
			u.home.open(g)
		return -1
	if k==KEY_I and not u.title and 2 in actions:
		g.pause_game(false)
	if k in [KEY_M,KEY_B,KEY_G,KEY_N]:
		if not EV.find(KEY_M if k in [KEY_G,KEY_N] else k) in actions:return -1
		g.pause_game(false)
	return k

func setting_zone(n):
	if n==5 or n==6:return Rect2(-233,-137-(n-5)*52,472,45)
	if n<3:return Rect2(-220+n*152,34,148,85)
	return Rect2(38+(n-3)*85,138,76,57)

func accent(u,p,w):
	var ink=Color("ffdb96")
	u.reply.pencil(u,p+Vector2(-w*.51,9),p+Vector2(w*.57,7),ink,1.7)
	u.reply.pencil(u,p+Vector2(-w*.36,11),p+Vector2(w*.06,11),Color(ink,.51),1.)

func settings(u):
	var d=u.press
	var focus=Color("ffe0a8")
	var text=Color("eae6d1")
	var dim=Color("bdcbc3")
	var drift=Vector2((1.-position)*24.,0.) if u.bob else Vector2.ZERO
	u.draw_set_transform(hinge(u).origin+drift)
	var example="下课了。要不要再坐一会儿？"
	if u.caption!="" and u.caption!="……":example=u.caption.left(13)+("…" if u.caption.length()>13 else "")
	d.print_ink(u,example,Vector2(-225,-233),43 if u.large else 34,d.CHALK,d.hand,0,2,588)
	for j in [6,5]:
		var at=setting_zone(j).get_center()+Vector2(-223,10)
		var ink=focus if hover_t==j else text
		d.print_ink(u,"F10" if j==6 else "F9",at,21,ink,d.narrow,0,1)
		d.print_ink(u,"对白字号" if j==6 else "减少闪光",at+Vector2(75,0),24,ink,d.hand,0,1)
		var state=u.large if j==6 else u.dim_flash
		for side in 2:
			var lit=state==(side==0)
			var spot=Vector2(82+70*side,at.y)
			var words=["大","小"] if j==6 else ["开","关"]
			d.print_ink(u,words[side],spot,24,focus if lit else dim,d.hand,1,1)
			if lit:accent(u,spot,23.)
	for j in 3:
		var z=setting_zone(j).get_center()
		var name=["旧镜头","晃动","全屏"][j]
		var command=["F6","F7","F11"][j]
		var on=[u.film,u.bob,u.get_window().mode==Window.MODE_FULLSCREEN][j]
		d.print_ink(u,command,z-Vector2(0,49),21,dim,d.narrow,1,1)
		d.print_ink(u,name,z-Vector2(0,10),25,focus if hover_t==j else text,d.hand,1,1)
		for n in 2:
			var l=z+Vector2(-25+49*n,26)
			d.print_ink(u,"开" if n==0 else "关",l,22,focus if on==(n==0) else dim,d.hand,1,1)
			if on==(n==0):accent(u,l,20.)
	d.print_ink(u,"转头快慢",Vector2(-219,175),23,text,d.hand,0,1)
	d.print_ink(u,str(roundi(u.sensitivity*100))+"%",Vector2(-21,175),24,text,d.narrow,1,1)
	for j in 2:
		var p2=setting_zone(3+j).get_center()
		d.print_ink(u,"−" if j==0 else "＋",p2+Vector2(0,9),29,focus if hover_t==3+j else text,d.hand,1)
	# The instructions read like marginalia. Only the controls above accept clicks.
	d.print_ink(u,"WASD   走动　　　 右键   凑近看　　 H   想想往哪走",Vector2(-220,248),21,dim,d.hand,0,1,536)
	d.print_ink(u,"E / 左键   互动　　 Tab   回看对话　　 X   去西楼",Vector2(-220,286),21,dim,d.hand,0,1,536)
	d.print_ink(u,"I  口袋　 R  用物件　 N  身边　 F4  口袋提示",Vector2(-220,324),21,dim,d.hand,0,1,531)
	u.draw_set_transform(Vector2.ZERO)

func draw(u):
	var d=u.press
	var mid=u.size*.5
	var full=Rect2(Vector2.ZERO,u.size)
	u.draw_texture_rect(d.shadow,full,false)
	u.draw_rect(full,Color("111b24a6") if reverse else Color("10192376"))
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.56,u.size.x,u.size.y*.44),false,Color(1.,1.,1.,.62))
	if tuner.active:
		tuner.draw(u)
		return
	var pos0=mid+Vector2(-583,-281)
	var warm=Color("ffdfab")
	var milk=Color("e3e4d8")
	var cool=Color("c7d3ca")
	d.print_ink(u,stamp if not u.title else "七路末班车",pos0,23,cool,d.hand,0,1)
	d.print_ink(u,note,pos0+Vector2(-4,78),51,milk,d.hand,0,1)
	d.print_ink(u,scene_line,pos0+Vector2(0,126),22,cool,d.narrow,0,1,530)
	for j in actions:
		var focus=cursor==actions.find(j)
		var at=center(u,j)
		if focus:d.corner(u,at+Vector2(-17,-13),warm)
		var words="返回" if j==0 and u.title else LABEL[j]
		var w=d.print_ink(u,words,at,33 if focus else 29,warm if focus else milk,d.hand,0,1)
		if focus:d.print_ink(u,K[j],at+Vector2(w+27,-2),21,Color(warm,.86),d.narrow)
	if reverse:
		settings(u)
	else:
		var pt=mid+Vector2(586,179)
		if echo!="":
			d.print_ink(u,echo,pt-Vector2(0,51 if admission!="" else 0),25,Color(milk,.86),d.hand,2,1,612)
		d.print_ink(u,admission,pt,27,Color("efb59a") if secret else Color(milk,.89),d.hand,2,1,618)
		if not show_all:d.print_ink(u,margin,pt+Vector2(0,48),22,cool,d.narrow,2,1,618)
	d.print_ink(u,"F8    声音",mid+Vector2(-582,371),23,warm if over_freq else cool,d.narrow,0,1)
	d.print_ink(u,"F    收起按键说明" if reverse else "F    画面与按键",mid+Vector2(588,371),23,warm if over_card else cool,d.narrow,2,1)
