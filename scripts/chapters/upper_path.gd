extends RefCounted
# Father's branch starts and ends on foot. No completion flag gates the way out.
const Path=preload("res://scripts/world/upland.gd")
const Hill=preload("res://scripts/world/terrace.gd")
const P=Hill.P
const H=Path.H
const TARGETS={
	"field_gap":[P+Vector3(-10.735,.664,1.581),"看看石头墙豁口","",2.351],
	"field_wind":[P+Vector3(-18.898,2.841,6.393),"站住，听风","",2.449],
	"field_roofs":[P+Vector3(-32.328,H+.675,5.113),"回过头找那辆车","",2.871],
	"field_moss":[P+Vector3(-36.904,H+.023,1.684),"蹭一蹭石头上的绿","",2.174],
	"field_glass":[P+Path.GLASS,"看爸爸擦杯子","",2.173],
	"field_fruit":[P+Path.FRUIT,"接过爸爸手里的橘子","",2.024],
	"field_bough":[P+Vector3(-39.374,H+1.259,-2.064),"摸摸树干上那道疤","",2.457]}
const LINES={
	"field_gap":["远然|石头墙到这儿就不垒了。刚容得下两个人。","父亲|走不走？","远然|还往上走啊？","父亲|有个地方，想带你去认认。你先走，等我把壶盖拧上。"],
	"field_wind":["远然|风一吹，裤腿儿紧贴着膝盖。","父亲|然然！","远然|我答应了三四声，他还在叫。","父亲|……你听得见我啊。","远然|我俩一人转了半圈，换了个位置。","父亲|哎。","远然|我还没张嘴呢。"],
	"field_roofs":["远然|三轮儿呢？","父亲|底下。几个小白点儿。","远然|都在跑。","父亲|哦，那是羊。","远然|有一个不跑。","父亲|它也跑了。"],
	"field_moss":["远然|鞋底下滑了一下。灰绿灰绿的，贴着地皮长。","远然|我蹲下，想抠点儿，给我妹看看。","父亲|你看我裤子上有没？","远然|两个膝盖上，一边一个。回去拿肥皂打都打不下来。"],
	"field_glass":["远然|我爸先跪下去。起来的时候，两手在裤腿儿上拍了拍。","远然|一个苹果。一瓶罐头，盖儿拧下来，底朝天放着。","远然|他把食指跟中指伸进小玻璃杯，使劲儿转两圈。","父亲|平儿来啦。","远然|他说得很轻。我也赶紧报了名。","远然|……我叫远然。"],
	"field_bough":["远然|树杈打底下斜着伸上来，靠着它，正好坐稳。","父亲|小时候耍赖皮，一屁股坐这儿，就不走了。","远然|我没来过呀。","父亲|你还管得着我小时候？","远然|我往外挪了挪。","远然|……挤得下。"],
	"field_fruit":["父亲|给。你来。","远然|橘子上搁着我爸一个黑手印儿。","父亲|底下给连上，回头皮儿一兜，装兜里好拿。","!field_peel"],
	"field_orange":["父亲|她剥得好。往窗台上一放，第二天就晒出朵花。","远然|谁呀？","父亲|我奶奶。","远然|她也叫你远万平？","父亲|她在这边儿，喊一声平儿，我隔两道沟都听得见。","远然|我走到树那头，跟他隔了一棵树。",["学着叫一声，平儿。","喊爸爸，说兜里还有一个。","field_small","field_again"]],
	"field_small":["!field_soft","远然|平儿。","父亲|哎。","远然|答应得可快了。","父亲|她最后那个儿，比你拖得长一点儿。","远然|平——儿。","父亲|哎。","远然|我跑远了一点儿。","父亲|哎！"],
	"field_again":["!field_whole","远然|爸爸。","远然|我这个橘子，捂热了。","父亲|好。","远然|他伸出两只手来接。我也学着，两只手端过去。","父亲|一百块钱找您九十九。","远然|又开上小卖部了。","父亲|今儿赊账，明儿还你。"]}
var game=preload("res://scripts/play/petals.gd").new()
var approaching=false
var crossing=false
var summit=false

func enter():
	approaching=false
	crossing=false
	summit=false

func offer(g,ids):
	for key in TARGETS:
		if key=="field_fruit" and not g.read.has("field_name"):ids.append(key)
		elif not g.read.has(key):ids.append(key)
	if g.field.land.up.step>.1:ids.erase("field_dad")

func recall(g,id):
	callback(g,id)
	var r=g.read
	match id:
		"field_fruit":
			if r.get("field_petals",0)>0:g.timeline=["!field_peel"]
			elif r.has("field_glass"):g.timeline[0]="父亲|远然，过来，给太奶奶剥个橘子。"
		"field_glass":
			if r.has("field_name"):g.timeline=g.timeline.slice(0,4)+["远然|这回我跟他一起说。","远然|平儿跟然然来啦。"]
		"field_dad":
			if r.has("field_bough"):g.timeline+=["父亲|过来坐呀。","远然|他也往外挪了挪。"]
		"lastdesk":
			var i=g.timeline.find("!under_desk")
			if i<0:return
			var reply=[]
			if r.get("field_name")=="call":
				reply=["远然|抽屉里好些名字。连我爸的也有。","远然|我练过他签名。他知道，在「远万平」底下补了俩字。","远然|平儿。"]
			elif r.get("field_name")=="pocket":
				reply=["远然|从厂子那边过来，我爸往我兜里塞了个橘子。","父亲|咱俩的账清了。","远然|车都骑出去一段了，又回头问我，利息要不要。"]
			if reply:g.timeline=g.timeline.slice(0,i)+reply+g.timeline.slice(i)

func after(r):
	if r.has("field_name"):r["field_shared"]=true
	if r.get("field_name")=="call":
		return ["陈小满|你刚叫我？","远然|我爸有个小名儿。","陈小满|叫什么？","远然|我趴她耳朵边小声说了一遍。","陈小满|……我得告诉你一个我的，要不你多吃亏。","远然|什么？","陈小满|等会儿，车一过桥，你把耳朵凑过来。"]
	if r.get("field_name")=="pocket":
		return ["陈小满|你兜里鼓鼓囊囊的什么？","远然|我奶奶硬塞给我一个苹果。","陈小满|给我。","远然|她两手一捧。","陈小满|这是我店里最好的了。您看着给吧。"]
	return []

func callback(g,id):
	if g.phase!="homebus" or g.read.get("field_name")!="call":return
	match id:
		"husk_grate","husk_dial","husk_seeds","homebus":
			if not g.read.has("field_whisper") and g.read.has("field_shared"):
				g.timeline.push_front("!field_told")
				g.timeline=["陈小满|低下来点。","远然|……小板凳？","陈小满|小时候我妈在灶屋里一喊拿小板凳来，我就往里跑。","远然|你拿去啊？","陈小满|我空着手去，站好，让她坐我膝盖上。"]+g.timeline

func event(g,id):
	match id:
		"peel":
			game.begin(g)
			return true
		"soft":g.read["field_name"]="call"
		"whole":g.read["field_name"]="pocket"
		"told":g.read["field_whisper"]=true
	return false

func tick(g):
	if g.focusing or g.ui.game or g.ui.caption!="":return
	var pos=g.player.position-P
	if not approaching and pos.x< -6.191 and absf(pos.z-2.88)<1.883 and pos.x> -10.977:
		approaching=true
		g.ui.tip("父亲    从这俩树中间走。回来的时候，找咱这堆灰。",4.6)
	if not crossing and pos.x< -15.76:
		crossing=true
		g.ui.tip("远然    灰堆叫石头墙挡住了。还看得见烟。",4.36)
	if not summit and pos.x< -31.87:
		summit=true
		g.ui.tip("远然    石头半截儿埋在土里。上头铺着我爸的手绢。",4.1)
