extends RefCounted
# A rubbing of the mended umbrella and a strip of the weather from that walk.
const Drops=preload("res://scripts/play/raindrops.gd")
const Tone=preload("res://scripts/audio/pans.gd")
const TEAL=Color("375d59")
const BLUE=Color("355368")
const RUST=Color("99463e")
const NAME=["红","白","青"]
var players=[]
var when=-1
var gap=.0
var sequence=[]

static func note(r):
	var wet=Drops.LABELS[Drops.sleeves(r.rain_path)]
	var a=wet+"湿透了。"
	return [a,"约在车站，别叫别人。" if r.rain_reply=="meet" else "寄到修表铺，要写清楚谁收。"]

static func back(r):
	if r.rain_reply=="meet":return ["茶叶蛋的纸袋","剥好了。","不爱吃的给你。","我可没说不爱吃。"]
	return ["信封背后的字","远然同学收。","这一行，谁写得下，","就算谁的。"] if r.get("pouch_names") else ["信封背后的字","你要搬家了就告诉我。","照片我都收到了。","你收到我的了吗？"]

func stop():
	for speaker in players:speaker.stop()
	when=-1
	gap=.0
	sequence=[]

func ring(g,r):
	if when>=0:
		stop()
		return
	if r.rain_beats.is_empty():return
	Tone.prepare(g.snd)
	sequence=r.rain_beats
	if not players:
		for n in 4:
			var player=AudioStreamPlayer.new()
			player.process_mode=Node.PROCESS_MODE_ALWAYS
			g.ui.add_child(player)
			player.volume_db=-14.
			players.append(player)
	for i in 4:players[i].stream=g.snd.bank[Tone.KEYS[sequence[i]]]
	when=0
	tick(.0)

func tick(dt):
	if when<0:return
	gap-=dt
	if gap>.0:return
	if when>=4:
		stop()
		return
	if preload("res://scripts/audio/sound.gd").can_mix():players[when].play()
	gap+=Drops.GAP[when]+(.447 if when==3 else .0)
	when+=1

func label(u,x,y,txt,sz,c=BLUE):
	u.press.print_ink(u,txt,Vector2(x,y),sz,c,u.press.hand,1,0,214.)

func draw(u,r):
	var fig=preload("res://scripts/ui/paper_figures.gd").new()
	fig.u=u
	fig.umbrella(-101,-64,.96)
	label(u,105,-117,"借 伞 登 记",24,TEAL)
	for y in [-98.,-94.,-51.,-9.]:
		u.draw_line(Vector2(7.,y),Vector2(194.,y-3.),Color(TEAL,.72),1.38,true)
	label(u,94,-62,"远 然     陈小满" if r.has("pouch_names") else "陈 小 满",22)
	label(u,101,-21,"东 门    晚自习",22)
	for side in [-1.,1.]:
		var y=58.+18.*side
		label(u,-194.,y+8.,"我" if side<.0 else "她",22,TEAL)
		for j in Drops.POSTS.size():
			var center=Vector2(-159.+Drops.POSTS[j]*13.717,y+sin(j*.68+side)*2.83)
			if r.rain_path[j]==(1 if side<0. else 2):
				u.draw_line(center+Vector2(2.65,-6.11),center,RUST,2.05,true)
				u.draw_circle(center,3.68,RUST,true,-1.,true)
			else:u.draw_circle(center,1.94,Color(BLUE,.68),true,-1.,true)
	label(u,-4.,65,"雨 棚",20,TEAL)
	if r.rain_beats.is_empty():
		label(u,8.,135,"风把水吹回来。",22)
	else:
		for i in 4:
			var x=(i-1.5)*59.
			var active=when==i+1
			label(u,x,143,NAME[r.rain_beats[i]],30 if active else 26,RUST if active else BLUE)
			if active:u.draw_arc(Vector2(x+2,132.),24.,-.37,TAU-.454,28,RUST,1.78,true)
	fig.u=null
