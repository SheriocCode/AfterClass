extends RefCounted
# Monday, December. The same person and chair reappear in April.
# One tap, two taps, or none. There is no time limit or right answer.
const SEAT=Vector3(2.105,0.,-2.183)
const SIGNAL=Vector3(2.172,.853,-2.532)
const ME="靠窗第三排"
const HERS="靠门第一排"
var pile
var waiting=false
var count=0
var age=.0
var since=.0
var remembered
var clip

func set_out(g):
	if not pile:
		var at=g.room.seat_position(0,5)
		pile=g.room.pivot(at+Vector3(.222,.801,.013))
		var stack=g.room.module("ExamStack",Vector3(.064,0,.023),pile,Vector3(.0,PI,.0))
		stack.scale=Vector3(.838,1.13,.899)
		clip=g.room.pivot(Vector3(-.149,.023,.087),pile)
		clip.rotation.y=-.128
		g.room.tube(Vector3.ZERO,Vector3(.0,.118,-.08),.0085,"934c34",clip)
		g.room.tube(Vector3(.0,.095,-.065),Vector3(.0,.103,-.070),.0096,"ccb16e",clip)
	pile.show()
	g.girl.position=SEAT
	g.girl.rotation.y=-2.766
	g.girl.following=false
	g.girl.carry(false)
	g.girl.hold_item="workbooks"
	g.girl.turn_back=.0
	g.girl.pen_lift=.0
	g.girl.stand(false)
	g.girl.show()
	g.girl.update_contact()

func leave(g):
	if pile:pile.hide()
	g.girl.turn_back=.0
	g.girl.pen_lift=.0
	if g.girl.hold_item=="workbooks":g.girl.hold_item=""
	if waiting:put_away(g)

func hear(g):
	waiting=true
	count=0
	age=.0
	since=.0
	remembered=g.room.stub.transform
	g.ui.exchange=self
	var look=SEAT+Vector3(-.555,.887,-.106)
	g.place(Vector3(-2.856,0.,.619),look)
	g.eye.position.y=.97
	g.eye.look_at(look)
	g.eye.fov=26.65
	g.snd.fx("knock",-7.5,1.78,SIGNAL)

func step(g,dt):
	var old=age
	age+=dt
	since+=dt
	if old<.24 and age>=.24:g.snd.fx("knock",-9.,1.96,SIGNAL)
	var knock_at=age if age<.24 else age-.24
	var lift=sin(PI*smoothstep(.0,.226,knock_at))
	g.girl.pen_lift=.034*lift
	clip.rotation.x=.34*lift
	# She stops counting at one tap. At two she looks over her shoulder.
	g.girl.turn_back=(.978 if count==2 else (.317 if count==1 else .0))*smoothstep(.08,.55,since)
	if count and g.bob:
		var turn=sin(PI*smoothstep(.0,.205,since))
		g.room.stub.transform=remembered
		g.room.stub.rotate_object_local(Vector3.FORWARD,.161*turn)
		g.room.stub.position.y=remembered.origin.y+.012*turn

func tap(g):
	if count>=2:return
	count+=1
	since=.0
	g.ui.who=ME
	g.ui.caption="嗒。" if count==1 else "嗒。嗒。"
	g.snd.fx("knock",-11. if count==1 else -13.,1.52 if count==1 else 1.66,g.room.stub.global_position)

func note():
	if age<.474 and count==0:return ""
	if count==2:return "E    收起铅笔"
	return "E    收起铅笔          R    "+("再敲一下" if count else "敲一下")

func put_away(g):
	if not waiting:return
	waiting=false
	g.ui.exchange=null
	g.girl.pen_lift=.0
	clip.rotation.x=.0
	g.room.stub.transform=remembered
	g.room.stub.hide()
	g.snd.fx("paper",-19.,1.21)
	if count>0:
		g.read["front_reply"]=count
		g.ui.remember(ME,"嗒。" if count==1 else "嗒。嗒。")

func staple(g):
	match g.read.get("front_reply",0):
		1:
			g.timeline=["陈小满|还差一下。","远然|订书钉？","!one_more","陈小满|换座那天，你在后头只敲了一下。","远然|都四月了。","陈小满|又没说非得当天敲完。"]+g.timeline
		2:
			g.timeline=["陈小满|三十六，三十七，三十七。","远然|你数什么呢？","陈小满|换座那天，你一敲，我把你那本数了两遍。"]+g.timeline
