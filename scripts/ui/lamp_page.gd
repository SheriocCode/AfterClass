extends RefCounted
# A copy in ballpoint. Playing it follows the path of the three actual
# transparencies saved at the lectern. Does not touch world lighting.
const Beam=preload("res://scripts/play/mirror_path.gd")
const BLUE=Color("345467")
const JADE=Color("385751")
const RED=Color("a1402b")
const FAINT=Color("64716987")
const PAGE=2.67
const ANSWER=[
	["袖扣","她把那颗铜扣子","缝在我书包带上了。","校门口，你还摸过。"],
	["门卫的电话","家里有鸡蛋了。","你别照着我的价儿付。","下回该我请你。"],
	["我那辆车","谁教你画铃铛的？","我看一眼就能听出来。","明天，你骑前头。"]]
const MINE=[
	"我按了两下。她把手伸到灯底下。","门房的大爷叫我替他剥一个。","第一笔画了个尾巴。她笑了。"]
var t=-1.

static func back(r):
	return ANSWER[Beam.picked(r)]

func play():
	t=.0 if t<.0 else -1.

func tick(dt):
	if t<.0:return
	t+=dt
	if t>PAGE*3:stop()

func stop():t=-1.

func note(u,p,s,size=23,c=BLUE):
	u.press.print_ink(u,s,p,size,c,u.press.hand,1,0,302.)

func xy(pt):
	return Vector2(-219,-109)+Vector2(pt)*Vector2(35.4,35.4)

func draw(u,r):
	var page=int(t/PAGE) if t>=.0 else 2
	var part=fmod(t,PAGE)/PAGE if t>=.0 else 1.
	var mask=r.glass_path[page]
	var path=Beam.ray(page,mask)
	var end=path.end
	var tag=Beam.SIGN[page][end]
	note(u,Vector2(-111,-117),"灯  影     "+["一","二","三"][page],24,RED)
	for i in 6:
		var x=-193.+74.*i
		u.draw_line(Vector2(x,116.),Vector2(x+49.,116.),FAINT,1.8,true)
	for i in page+1:
		var x=92.+i*36.
		u.draw_arc(Vector2(x,-121.),7.,.0,TAU,13,BLUE,2.,true)
		if i==page:u.draw_circle(Vector2(x,-121.),4.3,RED)
	for i in Beam.END[page].size():
		var pt=xy(Beam.END[page][i])
		var box=Rect2(pt-Vector2(16.,14.),Vector2(32.,28.))
		u.draw_rect(box,BLUE,false,2.)
		u.draw_line(pt-Vector2(0,14),pt+Vector2(0,14),BLUE,1.6,true)
		u.draw_line(pt-Vector2(15,5),pt+Vector2(15,-5),JADE,1.55,true)
	for i in Beam.OBJECTS[page].size():
		var p=xy(Beam.OBJECTS[page][i])
		var d=Vector2(14.,14. if (mask&(1<<i)) else -14.)
		if i==Beam.CHIP and Beam.chip(page,mask):
			d=Vector2(16.,1.6)
			p.y+=13
		u.draw_line(p-d,p+d,BLUE,4.7,true)
	var points=PackedVector2Array()
	for p in path.path:points.append(xy(p))
	var factor=clampf(part*1.33,.0,1.)
	var left=.0
	for k in range(1,points.size()):left+=points[k-1].distance_to(points[k])*factor
	u.draw_circle(points[0],7.,JADE,true,-1.,true)
	for i in range(1,points.size()):
		var a=points[i-1]
		var b=points[i]
		var q=a.move_toward(b,left)
		u.draw_line(a,q,RED,2.82,true)
		u.draw_circle(q,4.64,RED,true,-1.,true)
		left-=a.distance_to(b)
		if left<=0.:break
	if factor>=1.:
		u.draw_arc(points[-1],23.,.06,TAU-.012,35,RED,2.,true)
	note(u,Vector2(0,146),tag if page<2 else "灯停在"+tag,24,JADE)
