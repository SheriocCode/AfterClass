extends RefCounted
# Cross-references for the timeline. Names and coordinates may change.
# The ordering of PLACES is also the saved route code, so append only.
# The route stamps a different day on the very same roll of tape.
static func summer(reading):
	return "07.29" if reading.has("north_shift") else "07.26"

static func when(label,reading):
	if label=="七月到家":return "2001.07."+str((29 if reading.has("north_shift") else 26)+int(reading.get("photo_for")=="glass"))
	return "2001."+summer(reading) if label=="2001.07" else label

const PLACE=[
	["stop alight bus notice","2006.06    19:30","七路  /  县中站"],
	["newmate looseleaf","2000.09.01","高二三班   窗边"],
	["blink","2000.09.22    15:10","高二三班   眼操第二节"],
	["duty erase","2000.10.13","放学后   值日"],
	["soda caps","2000.10.13    17:06","操场   长亭"],
	["terminal send_17","2000.10.30    14:15","微机室   两人一台"],
	["proof rank findname","2000.11.10    07:10","早读   月考"],
	["breakfast","2000.11.10    07:37","早饭   一食堂"],
	["slip extension","2000.11.10","高二年级组"],
	["ride downhill palace paper study racks uphill snack","2000.11.11","星期六   画室"],
	["dub dub_gate","2000.11.11","后街口   音像店"],
	["girl book drawer orange podium door","2000.12.15","家长会前   三班"],
	["window four five home","2000.12.15","走廊   第三间"],
	["player satchel answer","2000.12    00:37","夜间早读   长亭"],
	["roll receipt rewind","2000.12    00:37","第七排   家长席"],
	["gatehouse","2000.12.15","县中   传达室"],
	["return tin peel exit","2000.12.15","散会   三班门口"],
	["father saddle gate","2000.12.15","初雪   校门外"],
	["monday","2000.12.18","星期一   换座"],
	["northyard snowcut nightline firelight yardmeal midnight","2001.01.23","除夕   北巷十二号"],
	["exhibit stapler","2001.04.13","春季作品展"],
	["noontable","2001.05.01","旧菜站   第五只碗"],
	["watchdesk","2001.05.01    11:40","对街   陈记钟表"],
	["reopen","2006.06","旧菜站   北窗"],
	["village apricot hill","2001.07","北巷   一起回村"],
	["oldfair","小时候    过会","河湾    山门里"],
	["longstreet","2001.07","镇上   一条街"],
	["beanmorning","小满八岁    暑假","第一锅   04:30"],
	["waterlane","小时候    夏天","鹅巷   踩过水"],
	["backhill","小时候    十月","后山   爸爸的外套"],
	["homebus","2001.07","北巷   赶车前"],
	["studio","2001.07","县城   向阳照相馆"],
	["peachyard","七月到家","后巷   小满家"],
	["dorm","2001.09.21","三〇六   下雨的晚上"],
	["moonoven","2001.09.30","镇上   搭一炉"],
	["halfstorey","2002.01.01","老厂   二楼半"],
	["stand","2002.04","西看台   体育课"],
	["bags swipe walkout","2002.05.31    21:47","晚自习   东楼梯"],
	["camera goodbye","2002.06","毕业照   东门"],
	["blackrag raincheck","2002.06.28","最后一次值日   三班"],
	["eaves","2002.06.28","共一把伞   东门雨棚"],
	["sendoff","2002.07.10    05:40","县汽车站   寄存处"],
	["mailbox","2002.07.01    16:15","县汽车站   邮政代办所"],
	["lastdesk lastglass","2006.06","放学以后   三班"]]

# Keep the existing place order. Older route slips store the index.
# Each pin owns its path to the gate, label, position tag and photo seat.
const PLACES=[
	["县中站","stop bus",Vector2(778,526),Vector2(10,63),"听见刹车声就得跑。",
		{"post":["县中站挪到马路对面了。","我还是在这边等了一会儿。"],
		"margin":["moon","有人要司机停下捡月亮。","下车铃在黄杆上。"],"me":Vector2(14,-29),"paste":Vector2(66,-2),"lane":[Vector2(736,499),Vector2(699,475)]}],
	["后街","ride palace racks dub snack studio peachyard",Vector2(446,605),Vector2(-12,51),"下坡。两家理发店挨着。",
		{"post":["她说第二家理发店门口见。","我从上头数，她从下头数。"],
		"margin":["lyrics","小满憋了整整一首歌。","小满说她记得前半段。"],"me":Vector2(21,-23),"paste":Vector2(50,-70),"lane":[Vector2(563,563),Vector2(598,509),Vector2(626,471)]}],
	["东门","gatehouse father camera goodbye eaves",Vector2(692,419),Vector2(59,9),"从这儿出去才算放学。",
		{"post":["他总站在门边，隔着栏杆，","把车后座上的垫子拍一拍。"],
		"margin":["take","王杰也挤进来了。","有人没往镜头这边看。"],"me":Vector2(-45,-6),"paste":Vector2(54,-58),"lane":[]}],
	["三班","newmate blink duty proof rank monday",Vector2(440,310),Vector2(-19,-29),"靠窗第三排。",
		{"post":["窗边那排我画宽了一点儿。","两张凳子总得并得下。"],
		"margin":["borrow","窗边那张桌子是借的。","窗台上多搁了一把椅子。"],"me":Vector2(28,30),"paste":Vector2(66,-18),"lane":[Vector2(490,327),Vector2(582,332),Vector2(620,408)]}],
	["年级组","slip girl podium window return",Vector2(560,235),Vector2(-4,-31),"走廊那头就是办公室。",
		{"post":["年级组的门朝哪儿开，忘了。","往家打电话的分机号还记得。"],
		"margin":["meter","没拨号，爸爸就接了。","车间的分机写在纸上。"],"me":Vector2(19,24),"paste":Vector2(90,-42),"lane":[Vector2(620,254),Vector2(610,350),Vector2(639,408)]}],
	["大操场","soda player roll stand",Vector2(170,402),Vector2(61,9),"绕五圈，就够一节早读。",
		{"post":["操场很小。","罚跑的时候不是这个样子。"],
		"margin":["aim","小满给我指了火车站。","看台底下总能捡到球。"],"me":Vector2(4,30),"paste":Vector2(58,66),"lane":[Vector2(243,490),Vector2(345,499),Vector2(383,410),Vector2(556,388),Vector2(594,416)]}],
	["宿舍","dorm",Vector2(145,207),Vector2(-7,-27),"一楼三盏灯，三楼一盏灯。",
		{"post":["宿舍楼一到熄灯就变矮。","四楼的人开始小声说话。"],
		"margin":["coin","她只看了半场。","他们在等一束手电光。"],"me":Vector2(27,9),"paste":Vector2(71,-9),"lane":[Vector2(239,190),Vector2(276,244),Vector2(342,316),Vector2(372,388),Vector2(557,385),Vector2(594,416)]}],
	["一食堂","breakfast",Vector2(337,194),Vector2(-9,-24),"门口常年停着辆三轮。",
		{"post":["食堂开饭前总有几分钟，","不管哪排窗户都能看见人。"],
		"margin":["wed","只让人看见卡号。","有人端着一碗粥站着。"],"me":Vector2(25,15),"paste":Vector2(63,24),"lane":[Vector2(339,265),Vector2(373,388),Vector2(557,385),Vector2(594,416)]}],
	["教学楼","exhibit bags swipe walkout blackrag raincheck lastdesk",Vector2(487,435),Vector2(2,47),"往上两层，往前四年。",
		{"post":["楼梯间少画了一级。","长个儿以后，一步能跨两级。"],
		"margin":["stairs","我带走的那张写着零。","有人会替你留着灯。"],"me":Vector2(-45,1),"paste":Vector2(-94,42),"lane":[Vector2(529,444),Vector2(589,416)]}],
	["河湾村","northyard snowcut nightline firelight yardmeal midnight village apricot hill oldfair longstreet beanmorning waterlane backhill homebus moonoven",Vector2(878,177),Vector2(-12,-35),"末班车往回开，还得再换一趟。",
		{"post":["奶奶说北巷得往左边拐。","我把纸转过来，让她指给我看。"],
		"margin":["bells","她进门叫了一声奶奶。","小满在河对面等车。"],"me":Vector2(-39,-6),"paste":Vector2(14,134),"lane":[Vector2(816,221),Vector2(807,259),Vector2(790,314),Vector2(766,333),Vector2(717,366)]}],
	["西楼","",Vector2(153,305),Vector2(-24,-32),"雨天，窗户上有字。",
		{"post":["西楼没画屋顶。","一到下雨，我们就往那儿跑。"],
		"margin":["silk","前一个人只等下课铃。","广播站里还亮着灯。"],"me":Vector2(-6,37),"paste":Vector2(66,26),"lane":[Vector2(241,299),Vector2(343,316),Vector2(373,388),Vector2(557,385),Vector2(594,416)]}],
	["旧菜站","noontable watchdesk reopen",Vector2(634,578),Vector2(-9,56),"有人从里面推开了北窗。",
		{"post":["北窗底下放了五把凳子。","我数过，正好有一把晃。"],
		"margin":["wedge","那块橡皮卡在窗框里。","挂钟快走到十二点了。"],"me":Vector2(29,-26),"paste":Vector2(-59,-35),"lane":[Vector2(625,538),Vector2(651,516),Vector2(684,447)]}],
	["微机室","terminal send_17",Vector2(293,303),Vector2(-7,-39),"两张凳子，一副方向键。",
		{"post":["十七号机的空格键有点歪。","左边一下，右边一下。"],
		"margin":["cover","圆起来，两个点就挨上了。","十七号的鼠标底下压着张纸。"],"me":Vector2(-22,25),"paste":Vector2(49,29),"lane":[Vector2(308,315),Vector2(344,317),Vector2(373,388),Vector2(557,385),Vector2(594,416)]}],
	["家属院","halfstorey",Vector2(887,365),Vector2(8,56),"她姥姥住三楼。她住二楼半。",
		{"post":["我从一楼一直数到三楼。","她住的地方还差半层。"],
		"margin":["shorter","四岁半，五岁。","墙上还有画一道横的地方。"],"me":Vector2(-22,-9),"paste":Vector2(-94,-93),"lane":[Vector2(843,364),Vector2(755,370),Vector2(694,410)]}],
	["汽车站","sendoff mailbox",Vector2(900,609),Vector2(11,43),"谁先到，谁在二号站台等。",
		{"post":["车走以后，站牌底下空了。","我往后退了两步，又看见人了。"],
		"margin":["sit","我留了两个点。","长椅上有人等一通电话。"],"me":Vector2(-28,0),"paste":Vector2(-157,-98),"lane":[Vector2(888,568),Vector2(779,526),Vector2(736,499),Vector2(699,475)]}]]

const THREAD=[
	["陈小满","不顺路","newmate duty terminal palace dub snack gatehouse return noontable village apricot longstreet beanmorning homebus studio peachyard moonoven halfstorey goodbye raincheck eaves sendoff mailbox reopen"],
	["远然","我替自己答到","blink proof slip podium player roll walkout lastdesk"],
	["爸爸","下班的铃","slip girl window roll father northyard firelight yardmeal midnight exhibit backhill dorm lastdesk"],
	["王杰","合影少了谁","bus breakfast nightline studio dorm stand camera goodbye lastdesk",{"studio":"oneinch"}],
	["李佳","没署名","duty terminal breakfast rank monday exhibit camera blackrag",{"breakfast":"paw","duty":"byline"}],
	["田昊","不熄的灯","breakfast dorm bags blackrag"],
	["小时候","过了桥","stop blink terminal player roll northyard snowcut yardmeal midnight watchdesk village apricot oldfair longstreet beanmorning waterlane backhill homebus lastdesk"],
	["小满妈妈","领她下班","snack podium window gatehouse return noontable watchdesk longstreet beanmorning studio peachyard moonoven halfstorey goodbye sendoff reopen",{"noontable":"beads","studio":"inframe","peachyard":"deskmates"}],
	["食堂的猫","我的理想","duty breakfast rank snack lastdesk",{"duty":"byline","breakfast":"paw"}]]

# In a long thread only, write a short label on the line. The full words
# can still be read at the top, next to the exact time and chapter.
# A leaf may cover years of school. Mark the fold by its stable story ID,
# so moving a stop never binds an old bookmark to a different memory.
const FOLDS={
	"河湾村":[["northyard","除夕","snow"],["village","暑假","village"],["longstreet","过桥","lane"],["homebus","回校","evening"]],
	"换座":[["monday","下雪那年","snow"],["exhibit","春天到暑假","village"],["longstreet","镇上和后山","lane"],["dorm","高三了","evening"]],
	"陈小满":[["newmate","新同桌","school"],["snack","等到散会","night"],["village","跟我回村","village"],["moonoven","等她放学","evening"],["eaves","出县城","road"]],
	"远然":[["blink","上课铃","school"],["player","夜路","night"]],
	"爸爸":[["slip","家长会","school"],["father","推车回家","snow"],["exhibit","留了半个","village"]],
	"王杰":[["bus","从第一声起","road"],["stand","合影","school"]],
	"李佳":[["duty","值日表","school"],["monday","新同桌","school"]],
	"小时候":[["stop","车窗外","road"],["northyard","除夕","snow"],["watchdesk","河湾","village"],["longstreet","过条街","lane"]],
	"小满妈妈":[["snack","等她下班","night"],["noontable","饭点","lane"],["moonoven","多等五分钟","evening"]]}
const MOODS=["road","school","campus","school","lane","school","night","snow","road","night"]

# [first, one past last, caption, horizon]
static func sheets(owner,list,theme):
	var result=[]
	var parts=FOLDS.get(owner,[])
	if parts.is_empty():return [[0,list.size(),"",theme]]
	var starts={}
	for item in parts:starts[item[0]]=item
	for i in list.size():
		var key=list[i][0]
		if not starts.has(key):continue
		if not result.is_empty():result[-1][1]=i
		result.append([i,list.size(),starts[key][1],starts[key][2]])
	return result

const SHORT={
	"firelight":"门口的火","nightline":"除夕电话","watchdesk":"修表铺","proof":"早读","window":"楼道",
	"gatehouse":"传达室","dub":"音像店","noontable":"第五只碗","village":"一起回村","oldfair":"过会","longstreet":"镇上","beanmorning":"四点半","waterlane":"鹅巷","backhill":"后山","homebus":"赶车前","studio":"照相馆","peachyard":"小满家","dorm":"纸影戏","moonoven":"搭一炉","halfstorey":"二楼半",
	"stand":"纸飞机","goodbye":"旧书摊","northyard":"雪院","snowcut":"剪窗花","yardmeal":"旺火","midnight":"守岁","terminal":"十七号机",
	"palace":"画室","reopen":"北窗","breakfast":"食堂","lastdesk":"空教室",
	"mailbox":"六角邮票","sendoff":"第一班车","player":"旧磁带","apricot":"北巷","raincheck":"等雨停","bags":"熄灯前"}

# A character may remember the same place for another reason.
const ANGLE={
	"王杰":{"studio":"灯泡一换，谁得去蓝布前坐着？"},
	"小满妈妈":{
		"studio":"每年只多洗一张。拿来干什么呢？",
		"peachyard":"一起趴在桌上写作业，谁替谁签字？",
		"moonoven":"那天，谁的表拨快了五分钟？",
		"halfstorey":"先问问，你姥姥想睡哪间？",
		"snack":"谁的报名表上有个小手印？",
		"podium":"停电那天，是谁给楼梯照的亮？",
		"gatehouse":"从什么时候起，大家都叫她小满妈？",
		"window":"家长走到窗前，先往哪儿看？",
		"return":"袖口少的那颗扣子，丢在哪里？",
		"noontable":"她给四个孩子盛饭。多出来的那只碗呢？",
		"watchdesk":"下了工，能不能正赶上开饭？",
		"beanmorning":"她也有每天接她放学的同学吗？",
		"goodbye":"搬画夹这件事，她要自己去。",
		"sendoff":"铝饭盒里装的是谁的证书？",
		"reopen":"吴秋兰的账底下，谁还欠着一顿饭？"},
	"食堂的猫":{
		"duty":"上面要写作者。它连个名字都没有。",
		"breakfast":"三号窗口，今天有人给它发稿费。",
		"rank":"叫到三十七名的时候，你还记得我的名字吗？",
		"snack":"这儿还多一条鱼，留给谁呢？",
		"lastdesk":"旧教室的后墙根。那只箱子里还有声音吗？"}}


# Defaults only hint at the loose end, and never assert a choice that wasn't made.
const QUESTION={
	"stop":"车窗上跑的那个人，后面还跟着谁？",
	"bus":"今晚，老楼最迟几点关门？",
	"newmate":"她头一张画里，车后座怎么空着？",
	"blink":"闭眼的人里头，怎么会有人看见我？",
	"duty":"后黑板有篇征文，讲台上压着两张表。",
	"soda":"红的压了线。算谁赢？",
	"terminal":"两个人，怎么只给一副方向键？","send_17":"给全班看哪一页？",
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
	"gatehouse":"三副手套，晾了七只。剩下的一只呢？",
	"roll":"空椅子在过道上，会挡住一个人的路。",
	"return":"铁盒夹层里有她没交的那一面。",
	"father":"书包那么沉，怎么不给我拎？",
	"northyard":"哪儿的雪还没叫人踩过？",
	"yardmeal":"爷爷说他就爱吃那个带眼儿的。",
	"midnight":"糖纸在灯底下是另外一种颜色。",
	"snowcut":"斜着再折一回，展开是几瓣？",
	"nightline":"传到小卖部，哪句该写在条上？",
	"firelight":"奶奶让我替她扶一会儿门。",
	"monday":"从这排往前数，谁跟谁挨着？",
	"exhibit":"画是她画的。窗玻璃上的线，是我描的。",
	"village":"小满在站上等我。院里的豆子该晒干了。",
	"apricot":"踩到豆荚会响。黄黄替我们多踩了两脚。",
	"hill":"那么多屋顶，能不能一眼认出我家？",
	"oldfair":"桥底下，躲在石头后头的人都去了哪儿？",
	"longstreet":"一条街有多长？一声能从这头喊到那头吗？",
	"beanmorning":"小满八岁那年，谁头一个起来？",
	"waterlane":"小溪再往下流，到哪儿了？",
	"backhill":"那年我爸几岁？我那时还没车帮高。",
	"homebus":"她把书包拿开。第二排有两个挨着的座儿。",
	"studio":"都是十七岁。你跟谁挤到了一张相片里？",
	"peachyard":"两把勺子，七块黄桃。她妈妈的那只搪瓷缸在哪儿？",
	"dorm":"手电拿稳了，床单后面有条河。",
	"moonoven":"你把蝴蝶结系在哪一面？",
	"halfstorey":"搬家那天，姥姥还给我留了一只梨。",
	"stand":"纸飞机飞得出操场吗？",
	"bags":"领走自己的那份就行了。只拿一份。",
	"swipe":"东楼梯的出门条，每人限写一个名字。",
	"walkout":"一声是老师，两声是我。",
	"camera":"拍照的人也得在里面。",
	"goodbye":"那些书卖完以后，还能剩下几个字？",
	"blackrag":"等考完了，最想做什么？",
	"raincheck":"第四把伞应该在我的书包里。",
	"eaves":"照片交到她手上，还是寄给她？",
	"sendoff":"行李箱差一点儿合不上。留哪件在车上抱着？",
	"mailbox":"要不要再夹一样东西进去？",
	"watchdesk":"两只钟，要不要在同一刻响？",
	"noontable":"四个孩子，架子上怎么多出一只碗？",
	"reopen":"有个人，给我签了好几年的到。",
	"lastdesk":"替他带一张，还是给自己留一张？"}
