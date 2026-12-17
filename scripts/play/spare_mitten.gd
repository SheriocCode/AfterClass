extends "res://scripts/play/in_the_gatehouse.gd"
# The knitted shapes and darns are baked into both faces of the mesh.
# Never decide correctness from material colour or a screen-space distance.
const KIND=["山字纹","手背上补着块皮","两道菱花","红的，背上有雪花"]
const INSIDE=["一针白线","两针白线","三针白线","四针白线"]
const NAME=["蒙着手指头的，擦玻璃好使。","这皮是从书包带上剪下来的。","中指上那截线，我妈教我这么挑过。","虎口上那道歪的是我缝的。"]
const TIED=["陈小满    这副揣书包里能装两根粉笔。","门房师傅    放这边。人家刚来问过。","陈小满    左手那只，磨得比右手的狠。"]
var placed=[]
var flipped=[]
var selected=0
var lifted=-1
var tying=-1
var held=.0
var pos=[]
var spare=false
var helping=false
var guide=.0

func begin(g):
	start(g,"rack")
	placed=g.read.get("porter_pairs",[]).duplicate()
	flipped=[]
	pos=[]
	for i in 7:
		flipped.append(false)
		pos.append(Vector2.ZERO)
	lifted=-1
	tying=-1
	held=.0
	selected=-1
	spare=placed.size()==3
	helping=false
	guide=.0
	next(g,1)
	step(g,.0)

func cancel_press():
	helping=false
	guide=.0

func next(g,dir):
	for i in range(1,8):
		var j=posmod(selected+dir*i,7)
		if Room.HANDS[j] not in placed and j!=lifted:
			selected=j
			if now>0.:g.snd.fx("paper",-25.,1.18+.05*j)
			return

func pick(g,i):
	if i<0 or i>6 or Room.HANDS[i] in placed or selected==i:return
	selected=i
	g.snd.fx("paper",-23.,1.12+i*.07)
	age=.0

func take(g):
	if spare:
		done(g,"porter_pegs",true)
		return
	if lifted<0:
		lifted=selected
		g.snd.fx("key",-18.,1.32)
		next(g,1)
		age=.0
	elif selected==lifted:
		lifted=-1
		say("先挂好。")
	elif Room.OTHER[lifted]!=selected:
		if Room.OTHER[lifted]==-1:
			lifted=-1
			say("陈小满    红的先挂回去吧，还没人来问。")
		else:
			say("陈小满    试试翻过来。数一数虎口下的白线。")
			flipped[lifted]=true
			flipped[selected]=true
		g.snd.fx("bobbin",-21.,.741)
	else:
		tying=Room.HANDS[lifted]
		held=.0
		say(TIED[tying],2.672)
		g.snd.fx("paper",-17.,.856)

func match_pair(g):
	placed.append(tying)
	g.read.porter_pairs=placed.duplicate()
	for i in 7:
		if Room.HANDS[i]==tying:room.fingers[i].hide()
	g.snd.fx("key",-17.,1.297)
	tying=-1
	lifted=-1
	held=.0
	if placed.size()==3:
		spare=true
		selected=3
		flipped[3]=false
		say("远然    ……这只怎么都多出来了。")
	else:next(g,1)

func step(g,dt):
	if screen!=g.ui.size:fit(g)
	now+=dt
	age=maxf(.0,age-dt)
	if tying!=-1:
		held+=dt
		if held>=.856:match_pair(g)
	for j in 7:
		var hand=room.fingers[j]
		if not hand.visible:continue
		var target=room.pegs[j]
		var angle=.022*sin(now*2.48+j*3.71)
		if j==lifted:
			target+=Vector3(.0,-.013,.169)
			angle=sin(now*3.7)*.079
		elif j==selected:
			target+=Vector3(.0,.014,.045)
			angle=.068*cos(now*2.897)
		if tying==Room.HANDS[j] or spare:
			var offset=-.054 if j==lifted else .054
			target=Room.LINE+Vector3(.0 if spare else offset,.044,.382)
			if not spare:
				target.y-=.72*smoothstep(.47,.876,held)
				angle=offset*2.43
		hand.position=hand.position.lerp(target,1.-exp(-dt*13.64))
		hand.rotation.z=lerp_angle(hand.rotation.z,angle,1.-exp(-dt*12.54))
		hand.rotation.y=lerp_angle(hand.rotation.y,PI-.01 if flipped[j] else .0,1.-exp(-dt*15.))
		pos[j]=g.eye.unproject_position(hand.global_position-Vector3.UP*.11)
	if helping and tying<0 and not spare:
		guide+=dt
		if guide>.491:
			guide=.0
			if lifted!=-1 and Room.OTHER[lifted]==-1:lifted=-1
			if lifted==-1 and Room.OTHER[selected]==-1:next(g,1)
			if lifted!=-1:selected=Room.OTHER[lifted]
			take(g)

func nearest(point):
	var best=screen.y*.13
	var found=-1
	for j in 7:
		if not room.fingers[j].visible:continue
		var d=(point-pos[j])*Vector2(1.1,.689)
		if d.length()<best:
			best=d.length()
			found=j
	return found

func input(g,e,k,click):
	if close(e,k):
		if spare:done(g,"porter_pegs",true)
		elif lifted!=-1 and tying<0:
			cancel_press()
			lifted=-1
			age=.0
		else:
			cancel_press()
			done(g,"porter_pegs",false)
		return
	if spare:
		if click or k in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_F]:take(g)
		return
	if tying!=-1:return
	if k==KEY_SPACE:
		helping=not helping
		guide=.0
		return
	if k!=0 or click:cancel_press()
	if helping:return
	if e is InputEventMouseMotion or click:
		var j=nearest(e.position)
		if j!=-1:
			pick(g,j)
			if click:take(g)
		return
	if k>=KEY_1 and k<=KEY_7:pick(g,k-KEY_1)
	if k in [KEY_RIGHT,KEY_D]:next(g,1)
	if k in [KEY_LEFT,KEY_A]:next(g,-1)
	if k in [KEY_DOWN,KEY_UP,KEY_F]:
		flipped[selected]=not flipped[selected]
		age=.0
		g.snd.fx("paper",-19.,.904)
	if k in [KEY_E,KEY_ENTER]:take(g)

func draw(u):
	if spare:
		draw_words(u,"只剩一只","陈小满    你看看，眼熟吗？","E    摘下来")
		return
	var w=u.size.y
	if tying<0:
		for i in 7:
			if not room.fingers[i].visible:continue
			if i==lifted or i==selected:
				var p=pos[i]+Vector2(.0,-w*(.178 if i==lifted else .159))
				var color=LIT if i==lifted else CREAM
				u.draw_polyline(PackedVector2Array([p+Vector2(-11,0),p+Vector2(-1,7),p+Vector2(10,-1)]),color,2.43,true)
				if i==lifted:u.draw_circle(p-Vector2.UP*15.,2.612,color,true,-1.,true)
	var k=Room.HANDS[selected]
	var line="小满正在搭手。" if helping else ("旁边哪一只是它的？" if lifted!=-1 else "拿一只，再给它找个伴。")
	if flipped[selected]:line="掌心这里有"+INSIDE[k]+"。"
	elif age<=.0 and lifted<0 and not helping:line="陈小满    "+NAME[k]
	draw_words(u,KIND[k],line,"左右挑    E 拿起    F 翻到掌心    空格 搭把手    X 放下")
