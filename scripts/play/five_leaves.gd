extends RefCounted
# Play a phrase across the street. Any one to seven notes count. The audience
# can also see the reply on the five leaves, including the missed high note.
const House=preload("res://scripts/world/bean_house.gd")
const Call=preload("res://scripts/audio/leaf_call.gd")
const CAMERA=Vector3(1.865,1.223,-1.114)
const LOOK=Vector3(1.853,.94,-.133)
const KEYS=["1","2","3","4","5"]
var hits=[]
var eye
var title=""
var picked=2
var time=.0
var since=.0
var last=-1
var playing=false
var answer=false
var fading=false
var slot=0
var next=.0
var mouse=false
var direct=true

func begin(g):
	eye=g.eye
	g.beans.focus(g,House.P+CAMERA,House.P+LOOK,43.)
	g.ui.game=self
	picked=2
	last=-1
	playing=false
	answer=false
	fading=false
	time=.0
	since=.0
	title=""
	hits=g.read.get("bean_draft",g.read.get("bean_song",[])).duplicate(true)
	direct=not g.read.has("bean_draft")
	mouse=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	mouse=false

func finish(g,keep):
	if keep:
		g.read["bean_song"]=hits.duplicate(true)
		g.read["bean_songbook"]=true
		g.read.erase("bean_draft")
	else:
		g.read.erase("bean_songbook")
		if not direct and not hits.is_empty():g.read["bean_draft"]=hits.duplicate(true)
		else:g.read.erase("bean_draft")
	g.beans.back(g)
	g.ui.game=null
	eye=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if keep:g.play_lines("bean_echo")
	else:
		g.timeline=[]
		g.advance()

func tap(g,n):
	if direct or hits.size()>=Call.LIMIT:
		hits.clear()
		direct=false
	hits.append([n,0 if hits.is_empty() else clampi(roundi(1000.*(time-since)),147,608)])
	title=""
	playing=false
	answer=false
	last=n
	picked=n
	since=time
	Call.blow(g.snd,n)
	if hits.size()==Call.LIMIT:title="喘口气儿，等她回。"

func start(pair):
	if hits.is_empty():
		title="先挑片叶子。"
		return
	playing=true
	answer=false
	slot=0
	next=.084
	fading=pair
	title="树叶动了一下。"

func point(i):
	return eye.unproject_position(House.P+Vector3(1.861+(2-i)*.123+.019*sin(2.05+.874*(4-i)),.889,-.236-.005*(4-i)))

func where(pos,h):
	for i in 5:
		var dx=pos-point(i)
		if absf(dx.x)<h*.082 and absf(dx.y)<h*.145:return i
	return -1

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed):
		finish(g,false)
		return
	if playing and fading:return
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		mouse=false
	elif e is InputEventMouseMotion or click:
		var p=where(e.position,g.ui.size.y)
		if click:mouse=true
		if p>=0:
			if click or (mouse and p!=picked):tap(g,p)
			picked=p
		elif click and e.position.y>g.ui.size.y-132.:
			if e.position.x<g.ui.size.x*.34:start(false)
			elif e.position.x>g.ui.size.x*.825:finish(g,false)
			else:start(true)
	elif k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		picked=posmod(picked+(1 if k in [KEY_D,KEY_RIGHT] else -1),5)
	elif k in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:tap(g,k-KEY_1)
	elif k==KEY_SPACE:tap(g,picked)
	elif k==KEY_F:
		hits=Call.EXAMPLE.duplicate(true)
		direct=false
		start(false)
	elif k==KEY_R:
		hits.clear()
		direct=false
		playing=false
		last=-1
		title="再来。"
	elif k in [KEY_UP,KEY_W]:start(false)
	elif k in [KEY_E,KEY_ENTER]:start(true)

func step(g,dt):
	time+=dt
	if not playing:return
	next-=dt
	if next>.0:return
	if slot==hits.size():
		if not fading:
			playing=false
			title="再吹一回，妈就能听见。"
		elif answer:
			finish(g,true)
		else:
			answer=true
			slot=0
			next=.573
			title="听。桥那边。"
		return
	var n=hits[slot][0]
	Call.blow(g.snd,n,answer)
	since=time
	picked=3 if answer and n==4 else n
	last=picked
	slot+=1
	next=float(hits[slot][1])*.001 if slot<hits.size() else (.828 if answer else .446)

func draw(u):
	var h=u.size.y
	var w=u.size.x
	var ivory=Color("fff0ce")
	var mist=Color("c6dad2")
	for i in 5:
		var p=point(i)+Vector2(.0,h*.033)
		var size=h*.024
		u.draw_circle(p,size*1.095,Color("302f2491"),true,-1.,true)
		if i==picked:
			u.draw_arc(p,size*1.28,.314,5.843,24,Color("f2e1adc4"),1.42,true)
		if last==i and time-since<.382:
			var t=clampf((time-since)/.382,.0,1.)
			u.draw_arc(p,size*(1.254+t*1.734),.774,6.213,28,Color(mist,1.-t),2.,true)
		u.press.print_ink(u,KEYS[i],p+Vector2(.0,6.),26 if u.large else 22,ivory if i==picked else mist,u.press.hand,1,3,44.)
	# Spacing preserves the player's rests. Light echoes the answer pitch.
	var origin=Vector2(w*.5,h*.246)
	var width=.0
	for hit in hits:width+=hit[1]*.153
	origin.x-=width*.5
	for j in hits.size():
		var note=hits[j]
		origin.x+=note[1]*.153
		var y=(2-note[0])*11.
		var col=ivory if not playing or j<slot else Color(mist,.58)
		u.draw_circle(origin+Vector2(1,y+1),4.3,Color("31271fb8"),true,-1.,true)
		u.draw_circle(origin+Vector2(0,y),3.7,col,true,-1.,true)
		if answer and j<slot:
			u.draw_circle(origin+Vector2(0,21.+maxf(y,-11.)),3.86,Color("f4cd8f"),false,1.77,true)
	u.draw_texture_rect(u.grad,Rect2(.0,h-158.,w,161.),false,Color(1.,1.,1.,.892))
	var phrase=title if not title.is_empty() else "挑片叶子，吹一小段，短短一声也行。"
	var keys="1 到 5   吹       ↑   先听       E   等她回       R   重来       F   跟王姨学       X   先收起"
	if playing and fading:keys="X   先收起"
	u.press.print_ink(u,phrase,Vector2(w*.5,h-78.),28 if u.large else 25,ivory,u.press.hand,1,3,w*.92)
	u.press.print_ink(u,keys,Vector2(w*.5,h-34.),24 if u.large else 21,mist,u.press.hand,1,3,w*.94)
