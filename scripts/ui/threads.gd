extends RefCounted
# A named moment is a real saved starting point. One moment may belong to several people.
const Book=preload("res://scripts/chapters/timetable.gd")
const THREAD=[
	["赵小满","不顺路","newmate duty palace dub snack return village apricot goodbye raincheck"],
	["周远","我替自己答到","blink proof slip podium player roll walkout lastdesk"],
	["爸爸","下班的铃","slip girl window roll father firelight exhibit dorm lastdesk"],
	["王杰","合影少了谁","bus breakfast nightline dorm stand camera goodbye lastdesk"],
	["李佳","没署名","duty rank monday exhibit camera blackrag"],
	["田昊","不熄的灯","breakfast dorm bags blackrag"],
	["小时候","过了桥","stop blink player roll snowcut village apricot lastdesk"]]

# Defaults only hint at the loose end, and never assert a choice that wasn't made.
const QUESTION={
	"stop":"车窗上跑的那个人，后面还跟着谁？",
	"bus":"今晚，老楼最迟几点关门？",
	"newmate":"她头一张画里，车后座怎么空着？",
	"blink":"闭眼的人里头，怎么会有人看见我？",
	"duty":"后黑板有篇征文，讲台上压着两张表。",
	"soda":"红的压了线。算谁赢？",
	"proof":"答卷的背面，也要填上自己的姓名。",
	"breakfast":"老师端着一碗粥，找不到地方坐。",
	"rank":"分数条折得那么窄，一路上谁打开过？",
	"slip":"车间在倒班。这通电话，先说什么好？",
	"ride":"我们骑过了两家理发店，还没到。",
	"palace":"纸够大，画谁都行。",
	"racks":"总得有个人先说骑不动了。",
	"dub":"她只记得一半的曲子，剩下的我来。",
	"snack":"车票的背面只够写一句话。",
	"girl":"速写本翻到哪一页了？",
	"podium":"轮到你站在讲台上。你会怎么写？",
	"window":"门里面讲的话，传到这儿还剩几句？",
	"player":"谁把小学的早读，录在家长会背面？",
	"roll":"空椅子在过道上，会挡住一个人的路。",
	"return":"铁盒夹层里有她没交的那一面。",
	"father":"书包那么沉，怎么不给我拎？",
	"snowcut":"斜着再折一回，展开是几瓣？",
	"nightline":"传到小卖部，哪句该写在条上？",
	"firelight":"奶奶让我替她扶一会儿门。",
	"monday":"从这排往前数，谁跟谁挨着？",
	"exhibit":"画是她画的。窗玻璃上的线，是我描的。",
	"village":"小满在站上等我。院里的豆子该晒干了。",
	"apricot":"踩到豆荚会响。黄黄替我们多踩了两脚。",
	"hill":"那么多屋顶，能不能一眼认出我家？",
	"dorm":"手电拿稳了，床单后面有条河。",
	"stand":"纸飞机飞得出操场吗？",
	"bags":"领走自己的那份就行了。只拿一份。",
	"swipe":"东楼梯的出门条，每人限写一个名字。",
	"walkout":"一声是老师，两声是我。",
	"camera":"拍照的人也得在里面。",
	"goodbye":"那些书卖完以后，还能剩下几个字？",
	"blackrag":"等考完了，最想做什么？",
	"raincheck":"第四把伞应该在我的书包里。",
	"lastdesk":"替他带一张，还是给自己留一张？"}

static func root_of(key):
	for j in Book.CHAPTERS.size():
		if key in Book.CHAPTERS[j].split(" "):return j
	return -1

static func title(key):
	for link in Book.STOPS[root_of(key)]:
		if link[0]==key:return link[1]
	return Book.PAGES[key].split("  ")[-1]

static func entries(who):
	var choices=[]
	for phase in THREAD[who][2].split(" "):choices.append([phase,title(phase)])
	return choices

# A player's own words, not a progress grade. The second line is the untravelled fork.
static func forks(key,r):
	match key:
		"duty":
			if r.has("pouch_way"):
				var hidden=preload("res://scripts/play/waybill.gd").hidden(r.pouch_way)
				return ["有一段路没印上。","留在底联上。"] if hidden!=-1 else ["学校收走了底联。","抽开那张蓝纸。"]
		"stop":
			if r.has("rail_wait"):return ["我等了她。","先跑到下一站。"] if r.rail_wait else ["我先跑了。","等一等后面那个。"]
		"blink":
			if r.has("rubbed"):return ["我擦掉了检查表。","再读一遍底联。"] if r.rubbed else ["那张底联还在。","把底联也擦掉。"]
		"rank":
			if r.has("opened"):return ["我拆开过。","折好再传下去。"] if r.opened else ["原样传了过去。","有一张折歪了。"]
		"slip":
			if r.has("extension"):return ["先问他吃饭没。","报自己的名次。"] if r.has("asked_lunch") else ["先说了名次。","问他吃了没。"]
		"racks":
			if r.has("snack") or r.has("dub_gate"):return ["拐进小巷了。","直走。"] if r.has("dub_gate") else ["我们没拐弯。","去音像店听歌。"]
		"dub":
			if r.has("duet"):return ["最后八拍是她弹的。","我来替她接一句。"] if r.get("duet_by_her") else ["我接上后半句了。","让她再弹几下。"]
			if r.has("dub_gate"):return ["没碰电子琴。","看看琴键上的字。"]
		"snack":
			if r.has("snack"):return ["画了两条鱼。","写上「等我」。"] if r.has("fish") else ["写了「等我」。","画两条鱼。"]
		"roll":
			if r.has("seat_for"):return ["把椅子挪进第七排。","留在门外。"] if r.seat_for=="row" else ["把椅子留在门外。","搬进第七排。"]
		"exhibit":
			if r.has("north_shift"):return ["留下来帮爸爸。","赶上那趟班车。"]
			if r.has("north_fare"):return ["一起去奶奶家。","替爸爸送货。"]
		"apricot","hill":
			if r.has("north_cut"):return ["留给我们俩。","给班里也看看。"] if r.north_alone else ["给班里看了。","留在我们这儿。"]
		"bags","walkout":
			if r.has("walkout"):return ["两声。我听见了。","一个人下楼。"] if r.has("returned_signal") else ["我一个人下了楼。","叫住她。"]
		"goodbye":
			if r.has("paper_bill"):return ["名字做了书签。","往回翻一页。"] if r.get("paper_torn") else ["没撕掉名字。","先留一条书签。"]
		"snowcut":
			if r.has("eve_paper"):return ["红纸上还留着我动过的剪子印。","把边留厚一点儿。"]
		"nightline":
			if r.has("eve_message"):return ["请人把条子对折。","让王杰打个电话回来。"] if r.eve_message=="note" else ["在电话旁边等他。","把通知都写在条上。"]
		"firelight":
			if r.has("eve_glass"):return ["煤缝里是我的卷子。","问问枕头底下的钱。"]
		"blackrag":
			if r.has("slate_keep"):return ["留下了"+preload("res://scripts/play/slate_face.gd").NAMES[r.slate_keep]+"的字。","把纸按在另一行上。"]
		"raincheck":
			if r.has("raincheck") or r.has("june_window"):return ["在窗边多坐了一会儿。","先去楼道。"] if r.has("june_window") else ["拎桶下楼了。","去她桌边看看。"]
		"lastdesk":
			if r.has("recent_to"):return ["只给自己留一张。","给同学们看看。"] if r.recent_to=="me" else ["王杰看见了。","留在自己这儿。"]
	return []
