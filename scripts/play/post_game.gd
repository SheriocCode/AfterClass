extends "res://scripts/play/at_table.gd"

const Mail=preload("res://scripts/play/local_stamps.gd")
const LOOSE=["ThinPaper","News","Schedule"]
const POSTAGE=["Sparrow","Blossom","Tower","Bridge"]
const WORDS=["把她画的七排课桌摹给她。","夹一角校刊，还沾着浆糊。","小册子到手时，头班车还得再往前挪半小时。"]
const STAMP=Vector3(.106,.010,.053)
var rules=Mail.new()
var dial
var dated
var copies=[]
var post_timer=-1.
var reading=.0
var speed=.0
var bucket
var slip
var hover_id=-1

func setup(g,yard,on):
	if on and not root:
		load_table(yard,g.room.load_set("LetterScale07"),yard.POST)
		var w=g.room
		dial=w.pivot(Vector3(.0,.157,-.169),root)
		dial.rotation.x=-.981
		parts.RedHand.reparent(dial,false)
		parts.RedHand.position.z=.011
		for i in range(0,41,10):
			var a=(-1.+i/20.)*1.98
			var label=w.ink(str(i),sin(a)*.058,cos(a)*.058,.0066,.0161,"362f25" if i<=20 else "892f22",.0,.0,dial)
			label.shaded=false
		w.ink("克",.0,-.047,.0064,.016,"514434",.0,.0,dial)
		var tray=parts.TrayPlate
		tray.position=Vector3(.0,.098,.078)
		var note=parts.Letter
		note.reparent(tray,false)
		note.position=Vector3(.0,.01,.0)
		for row in [["东门外    修表铺",-.036,-.024],["赵小满    收",-.026,.017],["县中    周远 寄",-.058,.059]]:
			var writing=w.ink(row[0],row[1],.0089,row[2],.024 if row[2]==.017 else .0184,"294155",0,-PI*.5,note)
			writing.font=g.ui.press.hand
			writing.shaded=false
		dated=w.pivot(STAMP,note)
		var ring=TorusMesh.new()
		ring.inner_radius=.032
		ring.outer_radius=.034
		ring.rings=37
		ring.ring_segments=7
		var mark=MeshInstance3D.new()
		mark.mesh=ring
		var pigment=StandardMaterial3D.new()
		pigment.albedo_color=Color("923323")
		mark.material_override=pigment
		dated.add_child(mark)
		dated.rotation.y=-.228
		for j in 2:
			w.ink("汽 站" if j==0 else "02.7.1",.0,.0,-.011+j*.022,.014,"803127",0,-PI*.5,dated)
		dated.hide()
		for k in LOOSE.size():
			var extra=parts[LOOSE[k]]
			extra.position=side(k)
			var x=[.018,.056,.059][k]
			var label=w.ink(["北 窗","征 文","七 路"][k],x,[.014,.021,.024][k],.004,.021,"fff2d4" if k==2 else "3b423e",.0,-PI*.5,extra)
			label.font=g.ui.press.hand
		for k in POSTAGE.size():
			var stamp=parts[POSTAGE[k]]
			stamp.position=loose(k)
			var label=w.ink(str(Mail.VALUES[k])+" 角",.0,.009,.028,.0173,"392d25",0,-PI*.5,stamp)
			label.shaded=false
		for i in Mail.LIMIT:
			var row=[]
			for id in POSTAGE:
				var copy=parts[id].duplicate()
				note.add_child(copy)
				copy.position=slot(i)
				copy.scale=Vector3.ONE*.467
				copy.rotation.y=.069-.041*i
				copy.hide()
				row.append(copy)
			copies.append(row)
		# A spare envelope enters the slot edge first. Keep the objects on
		# the scales stationary so the desk can be revisited after a preview.
		bucket=w.pivot(Vector3(-2.739,1.151,1.82),yard.root)
		slip=note.duplicate()
		bucket.add_child(slip)
		bucket.hide()
	if root:
		root.visible=on
		bucket.hide()

func side(k):
	return Vector3(-.347,.0,-.161+.169*k)

func loose(k):
	return Vector3(.313,.0,-.208+.123*k)

func slot(k):
	return Vector3(.127-.049*k,.009,-.066)

func present(data,playing):
	rules.clear()
	if data:
		rules.extra=data[0]
		rules.stamps=data[1].duplicate()
	hover_id=-1
	post_timer=-1.
	parts.Postmark.hide()
	dated.hide()
	parts.Letter.visible=playing or not data
	reading=.0 if data or playing else float(Mail.INITIAL)
	speed=.0
	refresh()
	tock(.0)

func begin(g):
	view_table(g)
	present([],true)
	angle(g)

func cancel_press():
	hover_id=-1

func angle(g):
	var next=view.get_viewport().get_visible_rect().size
	if extent==next:return
	extent=next
	var center=root.global_position
	g.hold_view(center+Vector3(-.039,-.594,.516),center+Vector3(-.039,.101,.043),maxf(38.,rad_to_deg(2.*atan(.481/maxf(extent.aspect(),.614)))))

func refresh():
	for k in LOOSE.size():
		var taken=(rules.extra&(1<<k))!=0
		var extra=parts[LOOSE[k]]
		extra.position=side(k)+Vector3(.031,.006,.0) if taken else side(k)
		extra.rotation.y=(-.08+.066*k) if taken else .018*(1-k)
		extra.scale=Vector3.ONE*(.78 if taken else 1.)
	for i in copies.size():
		for j in POSTAGE.size():
			copies[i][j].visible=i<rules.stamps.size() and j==rules.stamps[i]

func tock(dt):
	var goal=float(Mail.grams(rules.extra)) if parts.Letter.visible else .0
	speed+=(goal-reading)*dt*218.
	speed*=exp(-11.38*dt)
	reading=clampf(reading+speed*dt,.0,40.)
	parts.RedHand.rotation.z=(1.-reading/20.)*1.98
	parts.TrayPlate.position.y=.098-reading*.000764

func toggle(g,k):
	rules.include(k)
	g.snd.fx("paper",-11.,.799+.163*k)
	refresh()
	brief("周远    "+(WORDS[k] if rules.extra&(1<<k) else "把"+Mail.NAMES[k]+"抽出来。"))

func push(g,k):
	if not rules.attach(k):
		brief("代办员    没地儿了。点信上的邮票揭下来，换一张。")
		g.snd.fx("key",-14.,.703)
		return
	refresh()
	g.snd.fx("paper",-11.,1.46)
	brief("周远    "+Mail.STAMPS[k]+"。"+["翅膀上有个白点儿。","拆信的时候，花会不会掉？","她以前老说我画不直。","桥底下像是坐着个人。"][k])

func remove(g,i):
	if not rules.lift(i):return
	refresh()
	time_left=.0
	g.snd.fx("paper",-12.,1.691)

func help(g,all):
	var taken=rules.lend()
	if all:
		for i in Mail.LIMIT*2:
			if not rules.lend():break
	refresh()
	if taken==0:
		brief("代办员    正正好好，往信筒里投去吧。")
		return
	g.snd.fx("paper",-13.,1.273)
	if all:brief("代办员    你再瞧瞧，我给你贴齐了。")
	elif taken<0:brief("代办员    揭下来一张，不然挤不下。")
	else:brief("代办员    再来张"+Mail.STAMPS[taken-1]+"。")

func which(p):
	var label=which_label(p)
	if label>=0:return label
	var hit=desk(p,.024)
	for k in LOOSE.size():
		var d=hit-parts[LOOSE[k]].position
		if absf(d.x)<.134 and absf(d.z)<.079:return k
	for k in POSTAGE.size():
		var d=hit-loose(k)
		if absf(d.x)<.079 and absf(d.z)<.0615:return k+3
	hit=desk(p,parts.TrayPlate.position.y+.022)
	for j in rules.stamps.size():
		var d=hit-parts.TrayPlate.position-slot(j)
		if absf(d.x)<.025 and absf(d.z)<.035:return 7+j
	if absf(hit.x)<.181 and absf(hit.z-.078)<.116:return 11
	if p.y>=extent.y*.826:return 11
	return -1

func finish(g):
	var due=rules.change_due()
	if due!=0:
		brief("代办员    还差"+str(due)+"角。看看右边那些。" if due>0 else "代办员    多了"+str(-due)+"角。揭一张吧。")
		g.snd.fx("key",-11.,.673)
		return
	post_timer=.0
	time_left=.0

func undo(g):
	if post_timer>=.0:
		post_timer=-1.
		parts.Postmark.hide()
		dated.hide()
	else:rules.undo()
	refresh()
	cancel_press()
	time_left=.0
	g.snd.fx("paper",-12.,.779)

func input(g,ev,key,click):
	if key==KEY_X:
		g.read.erase("weigh")
		present([],false)
		back(g,["代办员|先给你搁这儿。四点半才开箱呢。"])
		return
	if key in [KEY_Z,KEY_BACKSPACE] or (ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed):
		undo(g)
		return
	if post_timer>=.0:return
	if key>=KEY_1 and key<=KEY_3:toggle(g,key-KEY_1)
	if key>=KEY_4 and key<=KEY_7:push(g,key-KEY_4)
	if key in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]:finish(g)
	if key in [KEY_H,KEY_F]:help(g,key==KEY_F)
	if not ev is InputEventMouse:return
	hover_id=which(ev.position)
	if not click or hover_id<0:return
	if hover_id<3:toggle(g,hover_id)
	elif hover_id<7:push(g,hover_id-3)
	elif hover_id<11:remove(g,hover_id-7)
	else:finish(g)

func step(g,dt):
	angle(g)
	time_left-=dt
	tock(dt)
	if post_timer<.0:return
	var last=post_timer
	post_timer+=dt
	var press=smoothstep(.0,.313,post_timer)-smoothstep(.397,.746,post_timer)
	parts.Postmark.visible=press>.037
	parts.Postmark.position=parts.TrayPlate.position+STAMP+Vector3((1.-press)*.491,.01+.411*(1.-press),.0)
	if last<.304 and post_timer>=.304:
		g.snd.fx("key",-7.,.704)
		dated.show()
		speed=62.
	if post_timer>=1.102:
		g.read.coach_letter=rules.state()
		parts.Letter.hide()
		parts.TrayPlate.position.y=.098
		parts.RedHand.rotation.z=1.98
		back(g,["代办员|纪念戳给你盖这头了，离邮票远点儿。","周远|我把拇指按在邮戳上，红墨水过到手上一个七字。"])

func drop(g,t):
	if not bucket.visible:
		for i in copies.size():
			for j in POSTAGE.size():
				var pick=i<rules.stamps.size() and rules.stamps[i]==j
				if rules.stamps.is_empty():pick=i==0 and j==3
				var original=copies[i][j]
				slip.get_child(original.get_index()).visible=pick
		slip.get_child(dated.get_index()).visible=not rules.stamps.is_empty()
		bucket.show()
		parts.Letter.hide()
		parts.Postmark.hide()
	var a=smoothstep(.0,.512,t)
	var b=smoothstep(.728,1.116,t)
	slip.position=Vector3(.046*(1.-a),.018*(1.-b),.37-.24*a-.264*b)
	slip.rotation=Vector3(-.085+.116*b,.147*(1.-a),.0)
	slip.visible=b<.87
	g.hold_view(bucket.global_position+Vector3(.078,-1.29,.887),bucket.global_position+Vector3(.0,-.037,.074),43.)

func draw(u):
	labels.clear()
	var grams=Mail.grams(rules.extra)
	var due=rules.change_due()
	var amount=Mail.price(rules.extra)
	var line=str(grams)+" 克    应贴 "+str(amount)+" 角    "+("正好" if due==0 else (("还差 " if due>0 else "多了 ")+str(absi(due))+" 角"))
	if post_timer>=.0:
		foot(u,"代办员    给你盖个纪念戳。","Z 收手    X 暂放",true)
		return
	for k in LOOSE.size():
		var taken=rules.extra&(1<<k)
		var p=point(side(k)+Vector3(.0,.0,.081))
		var s=str(k+1)+" "+Mail.NAMES[k]+"  "+("已夹" if taken else str(Mail.WEIGHT[k])+"克")
		tag(u,s,p,Gold if taken or hover_id==k else Ivory,k)
	for k in POSTAGE.size():
		var p=point(loose(k)+Vector3(.105,.0,.01))
		tag(u,str(k+4)+"   "+str(Mail.VALUES[k])+"角",p,Gold if hover_id==3+k else Ivory,k+3)
	var about="代办员    二十克以内六角，再重就翻一番。"
	if time_left>.0:about=tip
	elif due==0:about="周远    "+Mail.explain(rules.extra)+"。就寄这些吧。"
	var keys="1 2 3 夹进信里    4 至 7 贴票    点邮票揭下    Z 撤销    H 帮一次    F 贴足    E 收信    X 歇会"
	tag(u,line,Vector2(u.size.x*.5,u.size.y*.787),Gold if due==0 else (Red if due<0 else Ivory),11)
	foot(u,about,keys,due==0)
