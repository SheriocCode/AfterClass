extends RefCounted
# Pencil tracing on Zhou's notebook. Replay the committed route, including
# places where only one girl could move. The stored paths stay read-only.
const Print=preload("res://scripts/ui/paper_ink.gd")
const Way=preload("res://scripts/play/two_doors.gd")
const A=Print.RED
const B=Print.BLUE
const MARK=Print.TEAL
const DATE="十月三十日"
const TURN={
	"lend":"我把两个方向都让给她。",
	"bowl":"红头绳先回去吃饭了。",
	"clock":"表铺先亮了灯。",
	"home":"两扇窗户都亮了。",
	"gate":"有人靠在校门口等了一会儿。",
	"bell":"两只脚踩上同一声铃。"}
const NAME={"":"十七号机","private":"悄悄回家","windows":"晾衣绳上的灯","pair":"两个人上学"}
const WORD={"":"我还没上台。","private":"这页只给我一个人看过。","windows":"她在台上偷偷往我这边看。","pair":"她念了我的名字。"}
var time=-1.
var ribbon=[]
var page=0
var n=-1

static func note(r):
	var key=Way.screen(r)
	return [NAME[key],TURN[Way.result(r)],WORD[key]]

static func back(r):
	if r.has("pouch_cover"):return ["纸圈","这两点得冲着里才行。","要不你在里头走，","我得大老远绕个圈。"]
	match Way.screen(r):
		"private":return ["盘套上的字","哪一边的牙刷是新的？","都不是，周远。","那边放的也是我。"]
		"pair":return ["第三回上机","李佳给画了个卖饼的。","咱俩的脚全让摊子挡住了。","想了想，还是把饼留下了。"]
		"windows":return ["第十七盏","王杰，灯是过年才挂的。","你说的那条裤子，","我今天收了。"]
	return ["上机报告","题目，两人一机。","故障，没法分左右。","处理，坐得近了点。"]

func stop():
	time=-1.
	n=-1

func play(r):
	if time>=.0:
		stop()
		return
	ribbon=r.get("lab_keys",[])
	if ribbon.is_empty():return
	page=0
	n=0
	time=.0

func tick(dt):
	if time<.0:return
	time+=dt
	var pace=clampf(6.36/ribbon[page].size(),.077,.337)
	if n<ribbon[page].size() and time>=pace:
		n+=1
		time=.0
	elif n==ribbon[page].size() and time>.873:
		page+=1
		if page==ribbon.size():stop()
		else:
			n=0
			time=0.

static func point(side,id):
	return Vector2(-195.+233.*side+32.*(id%6),-87.+34.*floori(id/6.))

func draw(ui,r):
	var strips=r.get("lab_keys",[])
	var which=maxi(0,strips.size()-1) if time<.0 else page
	var count=n if time>=.0 else (0 if strips.is_empty() else strips[which].size())
	var dist=Way.start(which)
	for i in 2:
		var hue=A if i==0 else B
		var x=point(i,0).x+81.
		var goal=point(i,Way.end_at(which,i))
		var dest="校 门" if which==1 else ["小 饭 桌","修 表 铺"][i]
		Print.ink(ui,dest,Vector2(x,-134.),25,hue,true)
		for j in 36:
			var pos=point(i,j)
			if not Way.lane(which,i,j):
				ui.draw_line(pos+Vector2(-6,6),pos+Vector2(5,-6),Color(MARK,.29),1.67,true)
				ui.draw_line(pos+Vector2(-2,7),pos+Vector2(9,-5),Color(MARK,.22),1.67,true)
				continue
			ui.draw_circle(pos,2.1,Color(MARK,.69),true,-1,true)
			if j%6<5 and Way.lane(which,i,j+1):ui.draw_line(pos,pos+Vector2(32.,0.),Color(hue,.29),1.5,true)
			if j<30 and Way.lane(which,i,j+6):ui.draw_line(pos,pos+Vector2(0.,34.),Color(hue,.29),1.5,true)
		Print.oval(ui,goal,13.,14.,hue,1.6)
	for k in count:
		var to=Way.go(which,dist,strips[which][k])
		for i in 2:
			if to[i]!=dist[i]:ui.reply.pencil(ui,point(i,dist[i]),point(i,to[i]),A if i==0 else B,3.05)
		dist=to
	for i in 2:
		var dot=point(i,dist[i])
		var hue=A if i==0 else B
		ui.draw_circle(dot,8.3,hue,true,-1,true)
		ui.draw_circle(dot+Vector2(-1.,-1.),3.3,Color("dcdcc5"),true,-1,true)
		if time>=.0:Print.oval(ui,dot,10.+3.*sin(time*11.),11.3,Color(hue,.53),1.6)
	Print.ink(ui,"她用两只手把路走完了" if strips.is_empty() else (("上学" if which==1 else "放学")+"     第 %d 步"%count),Vector2(1.,147.),25,MARK,true)
