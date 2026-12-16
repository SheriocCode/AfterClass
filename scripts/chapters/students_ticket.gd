extends RefCounted
const Game=preload("res://scripts/play/thumb_game.gd")
const Road=Game.Road
const TARGETS={
	"thumbbook":[Game.Book.P+Vector3(.0,.022,.0),"捻开一叠订在一起的车票","桌角，铅笔旁边有一摞装订歪了的旧票。",1.816]}
const LINES={
	"thumbbook":["周远|两根订书钉，歪了两回才订上。每一张背后都有个背红书包的人。",
		"小满的字|我上初二，我妈倒夜班。放学我坐七路，得在食品站那个坡上站起来。",
		"小满的字|站起来才看得见她。有一截栏杆拆了，你帮个忙。","!leaf_begin"]}
const WINDOWS=[
	["小满的字|她们天天把工作褂晾在楼顶。老远看去，一个班的人在上头打招呼。",
		"小满的字|我认得我妈那件。别人都缝工号，她胸口有个歪歪扭扭的小。","周远|底下补了半句，我缝的。"],
	["小满的字|食品站的小窗子，夏天从里往外推，冬天拿报纸糊上。",
		"小满的字|有一扇我妈留着没糊。每天到点，她把胳膊从那儿伸出来，晃一晃白帽子。","小满的字|有一回她没去，是小马阿姨拿着她的帽子。"],
	["小满的字|我妈把车座调得可低了，我踮一下脚就够得着。",
		"小满的字|后来我比她高，她骑我的车，停下都得先找个台阶。","周远|她给车棚里每辆车旁边，都垒了两块砖。"]]
const WAIT=[
	["周远|我把自己画在第一个路口。翻起来，我先回了趟头。","周远|她也回头了。看谁呢？"],
	["周远|我在她妈妈上班的地方等她。","周远|翻到我俩碰头那一张，纸薄得跟没了似的。她把这里擦过好多回。"],
	["周远|车快出画了，我才从右下角冒出个头。","周远|跟了她两步，没纸了。后头还垫着一张硬壳。"]]
# A line from the window scene and two lines on the back of the page.
# Rows are places on the route. Columns are the points Zhou chose to wait.
const NOTES=[
	[["周远|我在两个小人后面，添了第三个。穿着那件不合身的工作褂。","两个一起回头的小孩，","在等下了夜班的人。"],
	 ["周远|我在工作褂上找了块空地方，写下吴秋兰。班主任教我们写家长姓名，得写全。","最后补了一个姓名。","绣着小，写着大名。"],
	 ["周远|硬壳上，我画两根绳子。晾出去两件洗干净的校服。","高三那年同一天洗的。","风大的时候，袖子碰袖子。"]],
	[["周远|我把第一张票揭下来，靠在窗户上。天一透亮，纸上又透出来一只手。","他俩背后还有个人。","拿着顶白帽子。"],
	 ["周远|我把一张票折成个小窗户。风一吹，开了，又自己合上。","窗外站着个女孩子。","每天经过这里两次。"],
	 ["周远|硬壳上多了一扇没糊的气窗。我拿指甲把中间刮薄了些。","七路明天绕行。","还好我认得原来的路。"]],
	[["周远|我给开头的两个人添了一辆自行车。车把朝着她，我在后面扶着。","两个人练过的那辆车。","她说，撒手。"],
	 ["周远|我在车棚下面画了两块砖，蹬上去，正好够得着那扇窗。","给吴姨留的台阶。","我也用了一回。"],
	 ["周远|硬壳翻过去，又能往回骑一趟。我把我家写在了她家后面。","她骑到她家门口，","说，再送你一截。"]]]
var game=Game.new()

func offer(g,candidates):
	if g.phase in ["lastdesk","lastglass"] and not g.read.has("thumbbook"):candidates.append("thumbbook")

func after(g):
	var r=g.read
	var path=game.rules.region()
	var stop=game.rules.stop()
	var lines=WINDOWS[path]+WAIT[stop]
	if r.has("rail_wait"):
		if r.rail_wait:lines.push_front("周远|红书包开了线。车窗上看不清，凑近了才看见是用黄线缝的。")
		else:lines.push_front("周远|从车上看，我一直以为她掉下去了。翻开来一看，正好有个台阶。")
	if r.has("coach_case") and r.coach_case[5]<0:lines.append("周远|第四个我，只有一粒铅笔灰那么大。藏在末尾那个句号里。")
	if r.has("coach_letter") and (r.coach_letter[0]&4):lines.append("周远|我照她那张时刻表，给这一本填了个到站时间。")
	return lines

static func later(r):
	var data=r.rail_story
	return NOTES[Road.district(data[0])][Road.station(data[1])]

func recall(g,id):
	var r=g.read
	if id=="lastdesk" and not r.has("rail_story"):
		var front=g.scenario.anchor(g.timeline,"old_pane")
		if front>=0:g.timeline.insert(front,"周远|桌角上压着摞旧车票。最上头一张，画着半截栏杆。")
	if id!="lastglass" or not r.has("rail_story"):return
	var n=g.scenario.anchor(g.timeline,"anyone")
	if n!=-1:g.timeline.insert(n,later(r)[0])
