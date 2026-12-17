extends RefCounted
# A named moment is a real saved starting point. One moment may belong to several people.
const Book=preload("res://scripts/chapters/timetable.gd")
const Atlas=preload("res://scripts/chapters/atlas_data.gd")
const THREAD=Atlas.THREAD
const QUESTION=Atlas.QUESTION

static func root_of(key):
	for j in Book.CHAPTERS.size():
		if key in Book.CHAPTERS[j].split(" "):return j
	return -1

static func stop_for(key):
	var n=root_of(key)
	if n<0:return ""
	var order=Book.CHAPTERS[n].split(" ")
	var i=order.find(key)
	for j in range(Book.STOPS[n].size()-1,-1,-1):
		var id=Book.STOPS[n][j][0]
		if order.find(id)<=i:return id
	return ""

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
		"breakfast":
			if r.has("paw_mark"):
				return [["爪子按在我这栏。","旁边还有两个空。"],["小满替它拿了稿费。","给它自己签呢？"],["它亲自领走了。","签个同桌的名？"]][r.paw_mark]
			if r.has("breakfast"):return ["铃响前回了班。","去柱子底下看看。"]
		"podium":
			var light=preload("res://scripts/play/mirror_path.gd")
			var n=light.picked(r)
			if n>=0:return ["灯光停在"+light.SIGN[light.LAST][n]+"。","再借她一扇窗。"]
		"sendoff":
			if r.has("coach_case"):
				var rule=preload("res://scripts/play/bag_tiles.gd").new()
				var i=rule.lap(r.coach_case)
				if i>=2:return ["她抱着"+rule.NAMES[i]+"。","还装得下什么？"]
			if r.has("sendoff"):return ["她俩拿绳儿捆上了。","早去几分钟。"]
		"mailbox":
			if r.has("coach_letter"):
				var letter=preload("res://scripts/play/local_stamps.gd")
				var face=letter.STAMPS[r.coach_letter[1][0]]
				return ["第一张票是"+face+"。","信封里还装得下。"]
			if r.has("mailbox"):return ["信滑到底了。","看看代办员的抽屉。"]
		"eaves":
			if r.has("rain_reply"):
				return ["我去车站等她。","把照片寄过去。"] if r.rain_reply=="meet" else ["我答应寄过去。","亲手交给她。"]
		"terminal","send_17":
			match preload("res://scripts/play/two_doors.gd").screen(r):
				"private":return ["她把软盘塞进我袖口。","要是陪她站上去呢？"]
				"windows":return ["一根绳上亮起好多灯。","再陪她走一回早读。"]
				"pair":return ["她在全班面前念了我的名字。","只把这张盘留给我。"]
			if r.has("lab_keys"):return ["门牌上有两个地址。","还没轮到我上去。"]
		"watchdesk":
			var clock=preload("res://scripts/play/pendulum.gd")
			var i=clock.index(r)
			if i!=-1:return [clock.FACE[i]+"开饭。","再拨一回红针。"]
			if r.has("clock_door"):return ["小满拿筷子敲了碗。","还没听过这只钟。"]
		"noontable","reopen":
			var work=preload("res://scripts/play/noon_work.gd")
			var how=work.result(r)
			if how!="guest":return [work.LABEL[how],"再去一趟旧菜站。"]
			var marks=work.marks(r)
			if marks.size():return [marks[0]+"。","想改还有时间。"]
		"duty":
			if r.has("fish_by"):
				var name=preload("res://scripts/play/grid_fish.gd").title(r)
				return ["我俩留了个空。","陪她下一盘。"] if name=="" else ["猫叫"+name+"。","留给它自己签？"]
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
			if r.has("north_shift"):return ["礼拜天再去。" if r.has("north_fare") else "留下来帮爸爸。","当天就动身。"]
			if r.has("north_fare"):return ["当天就动身。","送完货，礼拜天去。"]
		"peachyard":
			if r.has("peach_name"):return ["秋兰同学。","写我妈。"] if r.peach_name=="school" else ["一人写一个字儿。","写同学。"]
			if r.has("peach_mug"):return ["缸子也拿过来了。","两把勺子。"]
		"studio":
			if r.get("photo_for")=="door":return ["端着两碗黄桃。","我给王杰扶凳子。"]
			if r.get("photo_for")=="glass":return ["我帮他撕了四块儿胶带。","一块儿给她妈看。"]
			if r.has("photo_roll"):return ["两个人挤挤。","拍张单人照。"] if r.photo_roll[r.get("photo_pick",0)].pose[0] else ["一个人坐得很端正。","往旁边让一让。"]
		"moonoven":
			if r.get("batch_for")=="me":return ["陈小满，收。","把三个名字都写上。"]
			if r.get("batch_for")=="them":return ["等我。","当面喊一声。"]
			if r.has("batch_knot"):return ["蝴蝶结藏在底下。","系在正面。"] if r.batch_knot=="bottom" else ["隔条街都看得见。","把它翻过去。"]
		"halfstorey":
			if r.get("loft_exit")=="pair":return ["我俩抬了块砖。","跑回去一趟。"]
			if r.get("loft_exit")=="alone":return ["我跑回去拿了。","等她一块儿。"]
		"waterlane":
			if r.get("creek_leaf")=="keep":return ["夹在小人书里。","让它漂到下游。"]
			if r.get("creek_leaf")=="send":return ["送到下游。","把它捞回来。"]
		"beanmorning":
			if r.has("bean_call"):return ["我喊了声妈。","叫一声秋兰。"] if r.bean_call=="mum" else ["我喊了声秋兰。","叫她妈妈。"]
		"village":
			if r.has("north_shift"):return ["那天先送了货。","二十六号一起走。"]
			if r.has("north_cut"):return ["二十六号就去了。","过三天也能赶上。"]
		"homebus":
			if r.has("husk_to"):return ["小满的画夹。","奶奶的相框。"] if r.husk_to=="her" else ["奶奶的相框。","小满的画夹。"]
		"oldfair":
			if r.has("fair_keep"):return ["捎给妹妹。","留在树底下。"] if r.fair_keep=="sis" else ["等他睡醒。","捎给妹妹。"]
			if r.has("fair_load"):return ["挂平了。","还可以走两趟。"] if r.fair_load=="even" else ["走了两趟。","把它挂平。"]
		"backhill":
			if r.has("field_half"):return ["爸爸先尝。","给妹妹包着。"] if r.field_half=="him" else ["给妹妹包着。","递到爸爸嘴边。"]
		"longstreet":
			if r.has("town_reply"):return ["隔院喊了她。","别好那朵花。"] if r.town_reply=="call" else ["别好那朵花。","隔院喊她一声。"]
		"apricot","hill":
			if r.has("north_cut"):return ["留给我们俩。","给班里也看看。"] if r.north_alone else ["给班里看了。","留在我们这儿。"]
		"bags","walkout":
			if r.has("walkout"):return ["两声。我听见了。","一个人下楼。"] if r.has("returned_signal") else ["我一个人下了楼。","叫住她。"]
		"goodbye":
			if r.has("paper_bill"):return ["名字做了书签。","往回翻一页。"] if r.get("paper_torn") else ["没撕掉名字。","先留一条书签。"]
		"northyard":
			if r.has("yard_hat"):return ["用妹妹的帽子能听见屋里。" if r.yard_hat=="knit" else "雪人头顶的桶漏着水。","去年，我给它戴了什么？"]
			if r.has("yard_word"):return ["第一张是爷爷攥着的上联。","院子里还有一块干净的雪。"]
		"midnight":
			if r.has("feast_luck"):return ["第三锅捞到的五毛钱。","我搁在妹妹枕头底下了。" if r.feast_luck=="hide" else "爷爷还要给我找钱。"]
			if r.has("feast_tin"):return ["糖盘里空了一格。","那张纸还在不在？"]
		"yardmeal":
			if r.has("yard_glow"):return ["妹妹画了一排房顶。","哪天回家，给她写在上头。"] if r.yard_glow[0] else ["她在路尽头添了个灯笼。","那条路，我还认得。"]
			if r.has("yard_shadow"):return ["我记得半盏灯。","爷爷说灯是整的。"]
			if r.has("yard_stew"):return ["绿色的那只碗给奶奶。","从锅底捞起的是什么？"]
		"snowcut":
			if r.has("eve_paper"):return ["红纸上还留着我动过的剪子印。","把边留厚一点儿。"]
		"nightline":
			if r.has("eve_message"):return ["请人把条子对折。","让王杰打个电话回来。"] if r.eve_message=="note" else ["在电话旁边等他。","把通知都写在条上。"]
		"firelight":
			if r.get("yard_rows",0)==3:return ["煤缝里是爸爸的工资条。","我小时候用的是什么？"]
			if r.has("eve_glass"):return ["煤缝里是我的卷子。","问问枕头底下的钱。"]
		"blackrag":
			if r.has("slate_keep"):return ["留下了"+preload("res://scripts/play/slate_face.gd").NAMES[r.slate_keep]+"的字。","把纸按在另一行上。"]
		"raincheck":
			if r.has("raincheck") or r.has("june_window"):return ["在窗边多坐了一会儿。","先去楼道。"] if r.has("june_window") else ["拎桶下楼了。","去她桌边看看。"]
		"lastdesk":
			if r.has("recent_to"):return ["只给自己留一张。","给同学们看看。"] if r.recent_to=="me" else ["王杰看见了。","留在自己这儿。"]
	return []
