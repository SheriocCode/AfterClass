extends RefCounted
# Two hands with the pairs already put aside. The odd card is the lamp.
# A joker can travel back across the table only once before it has to rest.
const Desk=preload("res://scripts/world/july_lamp.gd")
const INK=Color("f3ead0")
const SUN=Color("ffd490")
const TALK=["灯先归你。","她说尖儿得念成腰。","两分钱的冰棍。她说从没吃过。","三个同桌？她算上了过道那边那个。","妹妹四岁，手还握不住这么多牌。","五角钱，刚好够坐一趟七路。"]
var mine=[]
var hers=[]
var history=[]
var asking=true
var streak=0
var choose=0
var lamp
var pose=[]
var clock=.0
var stage=""
var elapsed=.0
var status=""
var picked=-1
var pair=-1
var source=[]
var turn=[]
var fingers=[]
var outcome=""

static func rank(k):return (k-1)%5+1 if k else 0

static func valid_deal(d):
	if not d is Dictionary or not d.get("asking") is bool or not d.get("streak") is int or d.streak<0 or d.streak>2:return false
	var seen={}
	var used={}
	if not d.get("past") is Array or d.past.size()>4:return false
	for value in d.past:
		if not value is int or value<1 or value>5 or used.has(value):return false
		used[value]=true
	for key in ["mine","hers"]:
		var a=d.get(key)
		if not a is Array or a.is_empty() or a.size()>6:return false
		var ranks={}
		for k in a:
			if not k is int or k<0 or k>10 or seen.has(k) or ranks.has(rank(k)) or used.has(rank(k)):return false
			ranks[rank(k)]=true
			seen[k]=true
	return seen.has(0) and seen.size()+2*used.size()==11 and (d.streak==0 or (d.hers if d.asking else d.mine).has(0))

static func valid(r):
	if r.has("husk_hands") and (not valid_deal(r.husk_hands) or r.has("husk_guard")):return false
	if r.has("husk_guard") and r.husk_guard not in ["she","me","both"]:return false
	if r.has("husk_pip") and (not r.has("husk_guard") or not r.husk_pip is int or r.husk_pip<1 or r.husk_pip>5):return false
	return true

func state():
	return {"mine":mine.duplicate(),"hers":hers.duplicate(),"past":history.duplicate(),"asking":asking,"streak":streak}

func deal(r):
	if r.has("husk_hands"):
		var d=r.husk_hands
		mine=d.mine.duplicate()
		hers=d.hers.duplicate()
		history=d.past.duplicate()
		asking=d.asking
		streak=d.streak
		return
	mine=[6,2,8,4,10]
	hers=[1,7,3,9,5,0]
	mine.shuffle()
	hers.shuffle()
	history=[]
	asking=true
	streak=0

func begin(g):
	lamp=g.late_summer.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	var centre=g.north.P+Desk.Table
	g.hold_view(centre+Vector3(.0,1.087-1.58,.524),centre+Vector3(.0,.0,.046),43.)
	deal(g.read)
	stage="pick"
	clock=.0
	elapsed=.0
	outcome=""
	status=""
	picked=-1
	pair=-1
	choose=0
	skip_lamp(1)
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	arrange(g,true)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func available():return hers if asking else mine

func can(k):return k!=0 or streak<2 or available().size()==1

func skip_lamp(direction):
	if not can(available()[choose]):choose=posmod(choose+direction,available().size())

func cancel_press():pass

func save_pose():
	source.clear()
	turn.clear()
	for card in lamp.cards:
		source.append(card.position)
		turn.append(card.rotation.x)

func transfer():
	var from_row=available()
	var to=mine if asking else hers
	choose=clampi(choose,0,from_row.size()-1)
	skip_lamp(1)
	picked=from_row.pop_at(choose)
	pair=-1
	var value=rank(picked)
	if value:
		pair=(picked+5 if picked<=5 else picked-5)
		to.erase(pair)
		history.append(value)
		streak=0
		status=TALK[value]
	else:
		to.insert(randi_range(0,to.size()),0)
		streak+=1
		status="陈小满    这盏灯又回来了。这回换一张。" if streak==2 else ("远然    烫手。她把灯抽走了。" if not asking else "陈小满    灯是你抽走的啊。")
	asking=not asking
	if mine.is_empty() or hers.is_empty():outcome="she" if mine.is_empty() else "me"
	choose=0
	if outcome=="":skip_lamp(1)

func take(g):
	save_pose()
	transfer()
	stage="open"
	elapsed=.0
	g.snd.fx("night_card",-12.,1.111)

func input(g,e,key,click):
	var confirm=key in [KEY_SPACE,KEY_E,KEY_ENTER,KEY_KP_ENTER]
	if key==KEY_X and outcome=="":
		g.read["husk_hands"]=state()
		finish(g)
		return
	if key==KEY_F and outcome=="":
		outcome="both"
		finish(g)
		return
	if stage=="done":
		if elapsed>.218 and (click or confirm or key==KEY_F):finish(g)
		return
	if stage!="pick":
		if confirm or click:elapsed+=.29
		return
	if key in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
		var d=1 if key in [KEY_D,KEY_RIGHT] else -1
		choose=posmod(choose+d,available().size())
		skip_lamp(d)
		return
	if click or e is InputEventMouseMotion:
		var closest=g.ui.size.y*.082
		var n=-1
		for j in fingers.size():
			var dist=fingers[j].distance_to(e.position)
			if dist<closest and can(available()[j]):
				closest=dist
				n=j
		if n<0:return
		choose=n
	if confirm or click:take(g)

func position_of(k):
	var row=mine if k in mine else hers
	var i=row.find(k)
	if i<0:
		var order=history.find(rank(k))
		return Desk.Table+Vector3(-.492+.016*(order%2),.012+.0031*(order*2+int(k>5)),.043+.021*order)
	var x=(i-(row.size()-1)*.5)*.112
	var z=.217 if k in mine else -.266
	var high=.014
	if stage=="pick" and i==choose and k in available():
		z+=(-.041 if k in mine else .039)
		high+=.024
	return Desk.Table+Vector3(x,high,z)

func arrange(g,immediate=false):
	for k in lamp.cards.size():
		var card=lamp.cards[k]
		var at=position_of(k)
		var flip=PI if k in hers else .0
		var spin=.0 if (k in hers or k in mine) else .073*sin(4.73*k)
		if stage=="open":
			var a=smoothstep(.021,.376,elapsed)
			if k in [picked,pair]:
				var x=(.0 if pair<0 else (-.063 if k==picked else .063))
				at=source[k].lerp(Desk.Table+Vector3(x,.037+.166*sin(a*PI),-.026),a)
				flip=lerpf(turn[k],.0,a)
			else:
				at=source[k]
				flip=turn[k]
			spin=.0
		elif stage=="fold":
			var a=smoothstep(.0,.316,elapsed)
			at=source[k].lerp(at,a)+Vector3.UP*(.069*sin(a*PI) if k in [picked,pair] else .0)
			flip=lerpf(turn[k],flip,a)
		elif stage=="done" and k==0:
			at=Desk.Table+Vector3(.0,.064+.017*sin(clock*2.42),-.016)
			flip=.0
			spin=-.129
		var speed=1. if immediate or stage in ["open","fold"] else .41
		card.rotation=Vector3(lerpf(card.rotation.x,flip,speed),spin,.0)
		card.position=card.position.lerp(at,speed)
	fingers.clear()
	if stage=="pick":
		for k in available():fingers.append(g.eye.unproject_position(lamp.cards[k].global_position))

func step(g,dt):
	clock+=dt
	elapsed+=dt
	arrange(g)
	if stage=="open" and elapsed>1.731:
		save_pose()
		stage="fold"
		elapsed=.0
		g.snd.fx("night_card",-14.,.824)
	elif stage=="fold" and elapsed>.339:
		stage="done" if outcome else "pick"
		elapsed=.0
		arrange(g)

func finish(g):
	lamp.reset_cards()
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	g.read.erase("shade_cards")
	if outcome!="":
		g.read.erase("husk_hands")
		g.read["husk_guard"]=outcome
		if history:g.read["husk_pip"]=history[0]
		g.timeline=g.story["shade_"+outcome].duplicate(true)+g.timeline
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	stage=""
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var h=y-minf(y*.054,41.)
	var line=status
	var keys="E  接着抽"
	if stage=="pick":
		line="陈小满    抽我的。有一样大的就搁边上。" if asking else "陈小满    你往前推哪张，我就抽哪张。"
		if streak==2:line="远然    这回先把灯放一边。"
		keys="点一张牌或 ← → 选、E 抽    X 等会儿再打    F 一起守夜"
		if choose<fingers.size():
			var p=fingers[choose]+Vector2.DOWN*(.073 if asking else -.078)*y
			var dy=7. if asking else -7.
			var pts=PackedVector2Array([p+Vector2(-8.,dy),p,p+Vector2(8.,dy)])
			u.draw_polyline(pts,Color("2e1a14b5"),4.294,true)
			u.draw_polyline(pts,SUN,2.131,true)
	if stage=="done":
		line="远然    灯在我手里。她把蒲扇让给我了。" if outcome=="me" else "陈小满    我来。你先睡一会儿。"
		keys="E  把牌摞好"
	u.draw_texture_rect(u.grad,Rect2(.0,y-145.,x*2.,147.),false,Color(1.,1.,1.,.94))
	d.print_ink(u,line,Vector2(x,h-39.),27 if u.large else 24,INK,d.hand,1,3,x*1.854)
	d.print_ink(u,keys,Vector2(x,h),23 if u.large else 21,Color("c7dacf"),d.hand,1,3,x*1.816)
