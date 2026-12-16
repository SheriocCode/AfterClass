extends RefCounted
# Reconstruct the original pencil and both pens. In particular, do not ask
# the current computer opponent to guess what a previous version drew.
const Board=preload("res://scripts/play/grid_fish.gd")
const Cat=preload("res://scripts/world/canteen_cat.gd")
const INK=[Color("27547a"),Color("963528"),Color("867865")]
const SPEED=.49
const NOTES=[
	["李佳","早上值日的人看一眼。","今天星期三。","你们喊错的后果自负。"],
	["李佳","请周远同学负责通知各班。","食堂没有加餐。","也没有加饭。"],
	["校刊勘误","上期末页第三行","星期天加餐五个字","中间不要加逗号。"],
	["校刊编辑","我照着爪子做了块橡皮章。","你们要不要？","下期校刊还得用一回。"]]
const REPLY=[
	["赵小满","手上那点红洗不掉？","去传达室找我。","我这儿有块香皂。"],
	["吴秋兰","我那张报名表还在。","我闺女留下的小手印","要比这个再大些。"],
	["李佳","这笔账我销了。","以后凭它本人的叫声","直接去三号窗口领。"]]
var watch=Board.new()
var sheet=[]
var t=-1.

static func back(facts,id):
	if id=="receipt_cat":return REPLY[facts.paw_mark]
	return NOTES[facts.fish_by]

func remember(data):
	sheet=data.get("fish_grid",[])
	if not sheet.is_empty():watch.load_game(sheet)

func play():
	if t>=.0:
		stop()
		return
	t=.0
	watch.reset(sheet[0],sheet[1])

func stop():
	if t>=.0:watch.load_game(sheet)
	t=-1.

func tick(dt):
	if t<.0:return
	t+=dt
	while watch.order.size()<mini(sheet[2].size(),floori(t/SPEED)):
		watch.stroke(sheet[2][watch.order.size()])
	if t>SPEED*sheet[2].size()+1.2:stop()

func p(i):
	return Vector2(-137+92*(i%4),-96+92*(i/4))

func note(u,words,at,c,px=24):
	u.press.print_ink(u,words,at,px,c,u.press.hand,1,0,316.)

func draw(u,facts,id):
	if id=="receipt_cat" or sheet.is_empty():
		ticket(u,facts.paw_mark if id=="receipt_cat" else -1)
		return
	var next=sheet[2][watch.order.size()] if watch.used!=Board.ALL else -1
	for e in Board.COUNT:
		if watch.available(e) and e!=next:continue
		var dots=Board.dots(e)
		var a=p(dots[0])
		var b=p(dots[1])
		var side=watch.owner[e]
		if e==next:
			b=a.lerp(b,clampf(fmod(t,SPEED)*3.2,.0,1.))
			side=watch.turn
			u.draw_circle(b,5.8,INK[side],true,-1.,true)
		u.draw_line(a,b,INK[side if side>=0 else 2],3.7 if side>=0 else 2.15,true)
	for j in 12:u.draw_circle(p(j),4.36,Color("393d3a"),true,-1.,true)
	for j in 6:
		var owner=watch.cells[j]
		if owner<0:continue
		var mid=p(j+j/3)+Vector2(46,46)
		var fish=[[-24,1],[-9,-12],[5,-9],[14,-1],[24,-9],[24,9],[13,2],[0,10],[-14,8],[-24,1]]
		var head=[[-21,-18],[-9,-11],[7,-12],[17,-21],[20,2],[11,10],[0,15],[-15,10],[-21,1],[-21,-18]]
		var line=PackedVector2Array()
		for xy in (head if owner else fish):line.append(mid+Vector2(xy[0],xy[1]))
		u.draw_polyline(line,INK[owner],2.8,true)
		if owner:
			for k in [-1,1]:
				u.draw_circle(mid+Vector2(9*k,-3),2.63,INK[1])
				u.draw_line(mid+Vector2(14*k,.0),mid+Vector2(26*k,3.),INK[1],2.,true)
		else:u.draw_circle(mid+Vector2(-12,-1),2.67,INK[0])
	for k in 2:
		var x=-185+371*k
		note(u,"小满" if k else "周远",Vector2(x,-39),INK[k])
		note(u,str(watch.score[k]),Vector2(x,11),INK[k],44)
	note(u,Board.title(facts) if next<0 else "第 "+str(watch.order.size()+1)+" 笔",Vector2(0,127),INK[0],26)

func ticket(u,signature):
	var c=INK[1]
	u.draw_rect(Rect2(-191,-85,382,171),Color("ded0a2"))
	u.draw_rect(Rect2(-174,-70,348,140),c,false,2.,true)
	u.draw_line(Vector2(-174,-14),Vector2(174,-14),c,1.6,true)
	note(u,"稿 费     鱼 壹 条",Vector2(0,-45),c,26)
	for i in 3:
		var x=(i-1)*116
		if i:u.draw_line(Vector2(x-58,-14),Vector2(x-58,70),c,1.6,true)
		note(u,Cat.SIGNERS[i],Vector2(x,46),INK[0],26)
	if signature>=0:
		var x=(signature-1)*116
		u.draw_circle(Vector2(x,19),10.,c,true,-1.,true)
		for j in 4:
			var a=Vector2(-15,0).rotated(.14+j*.94)
			u.draw_circle(Vector2(x,20)+a,5.,c,true,-1.,true)
	else:note(u,"敲两声。等它自己来。",Vector2(0,115),INK[0])
