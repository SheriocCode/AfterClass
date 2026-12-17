extends RefCounted
# Shared source for the transit map, the title's chapter picker, the
# checkpoint menu and tools/story_index.gd. Existing keys identify save files.
const CONTENTS=[
	["stop","序","最后一班车","六月 · 末班"],
	["newmate","一","新同桌","九月 · 开学"],
	["duty","二","值日生","十月 · 放学后"],
	["proof","三","月考","十一月 · 早读"],
	["ride","四","星期六","十一月 · 画室"],
	["girl","五","家长会那天","十二月 · 窗边"],
	["gatehouse","六","第七排","十二月 · 等散会"],
	["monday","七","换座","星期一 · 早自习"],
	["camera","八","毕业照","六月 · 东门"],
	["lastdesk","终","放学以后","四年后 · 旧教室"]
]

const CHAPTERS=[
	"stop alight bus notice",
	"newmate looseleaf blink",
	"duty erase soda caps terminal send_17",
	"proof breakfast rank findname slip extension",
	"ride downhill palace paper study racks uphill dub dub_gate snack",
	"girl book drawer orange podium door window four five home",
	"gatehouse player satchel answer roll receipt rewind return tin peel exit father saddle gate",
	"monday northyard snowcut nightline firelight yardmeal midnight exhibit stapler noontable watchdesk village apricot hill oldfair longstreet beanmorning waterlane backhill homebus studio peachyard dorm moonoven halfstorey stand bags swipe walkout",
	"camera goodbye blackrag raincheck eaves sendoff mailbox",
	"lastdesk lastglass reopen"
]
const INSERT=[
	["末班","等车到站，还是靠窗坐坐？","小时候车窗上住过一个人。","车窗 · 下车铃"],
	["开学","她擦掉了我爸旁边的人，","橡皮屑留在袖口。","书包钩 · 眼保健操"],
	["值日","粉笔线画在哪儿，","归我们俩说了算。","汽水 · 十七号机"],
	["早读","第一题还没写完，","卷子已经发到第四十页了。","答卷 · 电话"],
	["周六","拐进背巷是下坡。","回家的时候再说。","骑车 · 写生 · 合奏"],
	["午后","我爸开我的家长会。","这个座位他从没坐过。","速写本 · 家长席"],
	["散会","暖气上七只手套。","门外七排空椅子。","传达室 · 旧梦"],
	["换座","去一趟她没去过的地方。","录一段三秒钟的暑假。","剪纸 · 北窗 · 河湾 · 放飞"],
	["毕业","王杰托我再拍一张。","他说校刊缺张空台子的。","取景 · 同学录 · 擦黑板"],
	["四年","谁把一张伍角车票，","塞进一张卖不出去的桌子？","老座位 · 窗"],
	["自由","课间十分钟，可以借给谁？","雨停前有三间屋亮着灯。","西楼雨廊"]]

const TIMES={
	"blink":"九月 · 下午三点十分",
	"bus":"六月 · 县中","soda":"十月 · 放学后","terminal":"十月 · 微机室","breakfast":"十一月 · 07:37","rank":"十一月 · 月考",
	"slip":"十一月 · 年级组","ride":"十一月 · 后街口","racks":"十一月 · 回程","dub":"十一月 · 后街","snack":"傍晚 · 冷面摊",
	"podium":"十二月 · 讲台","window":"十二月 · 楼道","gatehouse":"十二月 · 传达室","roll":"十二月 · 操场","return":"十二月 · 散会",
	"father":"十二月 · 初雪","northyard":"除夕 · 雪院","snowcut":"除夕 · 堂屋","nightline":"除夕 · 电话","firelight":"除夕 · 门边","yardmeal":"除夕 · 旺火","midnight":"除夕 · 守岁","exhibit":"四月 · 作品展","noontable":"五一 · 旧菜站","watchdesk":"五一 · 修表铺","reopen":"六月 · 旧菜站","village":"七月 · 北巷","apricot":"七月 · 奶奶家","hill":"七月 · 庙坡","oldfair":"小时候 · 过会","longstreet":"七月 · 镇上","beanmorning":"小满 · 四点半","waterlane":"小时候 · 鹅巷","backhill":"记得是个秋天","homebus":"七月 · 赶车前","studio":"七月 · 照相馆","peachyard":"七月 · 小满家","dorm":"九月 · 雨夜","moonoven":"八月十四 · 搭一炉","halfstorey":"元旦 · 家属院","stand":"四月 · 西看台","bags":"五月 · 晚自习","swipe":"五月 · 东楼梯","walkout":"五月 · 熄灯后",
	"goodbye":"六月 · 站牌旁","blackrag":"六月 · 雷雨","raincheck":"六月 · 晚自习","eaves":"六月 · 东门","sendoff":"七月 · 清早","mailbox":"七月 · 黄昏"
}

# Stop labels are short enough for the handwritten strip on the ticket.
# The first item of each row is the canonical chapter opening.
const STOPS=[
	[["stop","末班车里"],["bus","站台上的通知"]],
	[["newmate","窗边第三排"],["blink","眼操第二节"]],
	[["duty","黑板报"],["soda","长亭 · 弹瓶盖"],["terminal","微机室 · 十七号机"]],
	[["proof","早读 · 随堂卷"],["breakfast","七点半的食堂"],["rank","座次表"],["slip","拨通分机"]],
	[["ride","骑车下坡"],["palace","画室 · 速写"],["racks","上坡的路"],["dub","音像店 · 合奏"],["snack","冷面摊"]],
	[["girl","她的速写本"],["podium","换你当老师"],["window","旧梦 · 楼道"]],
	[["gatehouse","传达室 · 暖气片"],["player","旧梦 · 磁带"],["roll","旧梦 · 空椅子"],["return","家长会散场"],["father","雪地里推车"]],
	[["monday","周一早读"],["northyard","除夕 · 雪院"],["snowcut","剪窗花"],["yardmeal","院里吃烩菜"],["midnight","圆桌边守岁"],["exhibit","春天那张画"],["noontable","五一 · 第五只碗"],["village","暑假 · 一起回村"],["apricot","北巷十二号"],["oldfair","小时候 · 过会"],["longstreet","镇上 · 一条街"],["beanmorning","小满 · 四点半"],["waterlane","小时候 · 鹅巷"],["backhill","小时候 · 后山"],["homebus","赶车前 · 葵花盘"],["studio","回县城 · 照相馆"],["peachyard","小满家 · 两把勺子"],["dorm","三〇六 · 纸影戏"],["moonoven","中秋 · 搭一炉"],["halfstorey","元旦 · 二楼半"],["stand","体育课 · 纸飞机"],["bags","熄灯前的两声"]],
	[["camera","合影台的相机"],["goodbye","旧书摊 · 道别"],["blackrag","最后一次值日"],["raincheck","等雨停"],["eaves","共一把伞"],["sendoff","第一班车"],["mailbox","六角邮票"]],
	[["lastdesk","空教室 · 拍一张"],["reopen","北窗 · 后来"]]
]

# Persistent entries may be more frequent than the public preview cuts.
const PAGES={
	"blink":"一  眼操第二节",
	"bus":"序  县中站",
	"soda":"二  长亭汽水","terminal":"二  十七号机","send_17":"二  上台演示","proof":"三  早读","player":"六  夜间点名",
	"breakfast":"三  一食堂",
	"newmate":"一  新同桌","duty":"二  值日生","rank":"三  月考","ride":"四  星期六",
	"slip":"三  高二年级组","palace":"四  画室","racks":"四  回程","dub":"四  音像店","snack":"四  冷面摊","girl":"五  家长会那天",
	"podium":"讲台上的远老师", "window":"家长进校", "roll":"六  第七排", "gatehouse":"六  传达室",
	"return":"三班门口", "father":"校门外的雪", "monday":"七  换座",
	"northyard":"七  除夕 · 雪院","snowcut":"七  除夕 · 剪窗花","nightline":"七  电话接力","firelight":"七  门槛","yardmeal":"七  院里的旺火","midnight":"七  守岁",
	"exhibit":"七  春季作品展","noontable":"七  第五只碗","watchdesk":"七  对街的钟",
	"village":"七  河湾村口","apricot":"七  北巷十二号","hill":"七  社庙的石阶","oldfair":"七  过会那天","longstreet":"七  镇上那条街","beanmorning":"七  小满 · 四点半","waterlane":"七  鹅巷 · 小溪","backhill":"七  小时候 · 后山","homebus":"七  赶车前",
	"studio":"七  向阳照相馆","peachyard":"七  小满家","dorm":"七  三〇六寝室","moonoven":"七  搭一炉","halfstorey":"七  二楼半","stand":"七  体育课",
	"bags":"七  晚自习","swipe":"七  东楼梯","walkout":"七  两声敲窗",
	"camera":"八  毕业照","goodbye":"八  散场以后","blackrag":"八  最后一次值日","raincheck":"八  等雨停","eaves":"八  共一把伞","sendoff":"八  第一班车","mailbox":"八  六角邮票","lastdesk":"尾声  放学以后","reopen":"尾声  北窗 · 后来"
}

# Standard order comes entirely from CHAPTERS. A detour rejoins at the
# indicated point. More than one exit is an explicit choice, never a
# last-writer-wins merge. The first destination is the default for use().
const ENDINGS=["lastglass","reopen"]
const RIDING=["downhill","uphill"]
const EXITS={
	"town_alarm":["beanmorning"],"beanmorning":["longstreet"],
	"town_sandal":["waterlane"],"waterlane":["longstreet"],"longstreet":["backhill","waterlane","beanmorning"],
	"feast_out":["yardmeal"],"yard_again":["northyard"],"ray":["blink"],"seatglass":["stop"],
	"downhill":["palace"],"uphill":["snack","dub"],
	"door":["window","gatehouse"],"home":["player"],"gatehouse":["return"],"receipt":["return"],"rewind":["receipt"],
	"noontable":["village","watchdesk"],
	"raincheck":["lastdesk","eaves"],"rain_join":["eaves"],"rain_home":["lastdesk"],
	"eaves":["sendoff","mailbox"],"sendoff":["lastdesk"],
	"take_watch":["watchdesk"],"clock_door":["noontable"],"watchdesk":["noontable"]}

static func routes():
	var order=PackedStringArray()
	for chapter in CHAPTERS:order.append_array(chapter.split(" ",false))
	var edges={}
	for i in order.size()-1:edges[order[i]]=[order[i+1]]
	for origin in EXITS:edges[origin]=EXITS[origin]
	return edges
