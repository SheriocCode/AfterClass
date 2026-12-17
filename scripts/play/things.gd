extends RefCounted
# Small things arrive on a particular day, and can be handled without
# breaking a conversation, crossing a chapter boundary or advancing a task.
# Model name : name, the near and far side, closest earlier scene.
const OBJECT={
	"Ride":["学生票","售票员拿指甲掐了一个月牙。","在倒带里划一句，刚好能抄在这儿。","stop"],
	"Daily":["通校证","相片翘了角。","门房大爷还认得我那只书包。","bags"],
	"Meal":["饭卡","星期三有鸡腿。","背后粘的胶布，是上学期贴的。","breakfast"],
	"Stub":["半支铅笔","圆珠笔用完的壳子，接在后头。","胶布绕了两圈，正好卡住拇指。","monday"],
	"Pen":["蓝钢笔","袖口上都是它洇的。","往桌角磕两下，还能写。","newmate"],
	"Rubber":["刻了字的橡皮","美术课上，我花一节课刻了个字。","哈口气，往本子上一摁。是个「借」。","blink"],
	"Chalk":["粉笔头","三种颜色，拿根皮筋扎住。","白的最长，黄的只有半根。","duty"],
	"Cap":["蓝瓶盖","蹭去粉笔灰，星星还能看出来。","抠开软垫，底下有个三。","soda"],
	"Change":["硬币","在手里攥得有点儿烫。","姥爷拿锉刀刻上去的。","slip"],
	"Note":["折成四折的纸","对折的地方有一条白印。","刚才想好的头一句，又忘了。","slip"],
	"Tape":["听力磁带","纸签下头透出「英语听力」。","靠窗的那节带子，颜色要浅些。","player"],
	"Key":["红绳钥匙","门楣上垂下来一截毛边。","奶奶眼花了，特地挑的红绳。","apricot"],
	"Sugar":["高粱饴","包糖的那层糯米纸也能吃。","别在手心里捂太久。","dorm"],
	"Film":["胶卷","二十四张，王杰说能照二十五张。","最后一张，留给照相的人。","camera"],
	"Plane":["志愿表折的飞机","左边压重了，总朝那边拐。","展开，第二志愿还是空的。","stand"],
	"Shuttle":["旧羽毛球","断了一根毛。","田昊在底下画了根小辫儿。","stand"]}
const FEVER=["player","satchel","answer","roll","receipt","rewind","four","five","home"]
const DAYS=[
	["stop alight","Ride Change Pen"],
	["bus notice","Ride Pen Change"],
	["newmate looseleaf blink","Rubber Pen Daily"],
	["duty erase","Chalk Pen Rubber Daily"],
	["soda caps","Change Chalk Pen"],
	["terminal send_17","Rubber Daily Pen"],
	["proof rank findname","Rubber Pen Meal"],
	["breakfast","Meal Change Pen"],
	["slip extension","Note Change Pen"],
	["ride palace paper study racks downhill uphill","Ride Change Pen Rubber"],
	["dub dub_gate","Note Tape Ride Change"],
	["snack","Ride Change Pen"],
	["girl book drawer orange podium door","Sugar Pen Daily"],
	["gatehouse","Pen Note Daily"],
	["window four five home","Daily Pen Sugar"],
	["player satchel answer roll receipt rewind","Tape Daily"],
	["return tin peel exit","Sugar Daily Tape"],
	["father saddle gate","Sugar Daily"],
	["monday","Rubber Pen Daily"],
	["northyard snowcut nightline firelight yardmeal midnight","Sugar Note Stub"],
	["exhibit stapler","Stub Rubber Pen"],
	["noontable","Rubber Pen Sugar"],
	["watchdesk","Rubber Pen Sugar"],
	["reopen","Ride Film Note"],
	["village","Ride Sugar Change"],
	["apricot hill homebus","Key Sugar Ride"],
	["longstreet","Ride Pen Sugar"],
	["beanmorning","Sugar Rubber"],
	["waterlane","Sugar Rubber"],
	["oldfair","Sugar Rubber"],
	["backhill","Sugar Rubber"],
	["studio","Pen Daily Ride"],
	["peachyard","Sugar Pen Daily Ride"],
	["dorm","Sugar Pen Daily"],
	["moonoven halfstorey","Pen Daily"],
	["stand","Shuttle Plane Daily"],
	["bags swipe walkout","Daily Pen Note"],
	["camera goodbye","Film Pen Daily"],
	["blackrag raincheck","Chalk Pen Stub Film"],
	["eaves","Pen Film Daily"],
	["sendoff mailbox","Pen Change Film"],
	["lastdesk lastglass","Ride Pen Film"]]

# Scope, item, anchor, landmark, gesture, nearby sound and incident.
# Two different items may lead to the same place, but never compete for R.
const USES={
	"cover":["terminal send_17","Pen","lab_print","针式打印机","在纸条上点两颗点","pencil",[
		"远然|我从纸边上撕下来一截，照她的窗户点了两个点。","陈小满|你把它扣起来，圆成一个圈。",
		"远然|两颗点刚好挨在一起。","陈小满|给我，放软盘套里。"]],
	"sit":["sendoff mailbox","Pen","coach_seat","长椅留字","回一句，到了打给我","pencil",[
		"远然|第三块板的区号后头有道缝。我在缝里写，到了打给我，响两声我给你拨回来。",
		"远然|笔尖拐到木节上，一使劲，最末一个字又洇出两个点。"]],
	"names":["eaves","Pen","rain_sign","签两个名字","在同一行签两个名字","pencil",[
		"远然|我写完远然，后面就剩半格了。","陈小满|两个人借，得写两个人的。笔给我一下。",
		"远然|她把远字的走之底拖过那条红竖线，在上头端端正正坐了个陈小满。","陈小满|这回咱俩都能还。"]],
	"tag":["watchdesk","Pen","clock_tag","领表单","给她的名字画个记号","pencil",[
		"远然|两条蓝杠，一条长，一条短。","陈小满|画根辫子吧，省得我爸又把我的领表单跟我爷爷的混一块儿。","远然|我给她扎了两根。","陈小满|行，都领回去。"]],
	"wedge":["noontable","Rubber","latch","北窗的插销","垫住松动的窗扇","green_bead",[
		"远然|我把橡皮往底下一塞。","陈小满|好了？","远然|好了。","陈小满|……再拿出来一下。",
		"远然|窗子又响了。","陈小满|嗯，还是你垫上吧。等会儿我妈回来了，你再给她演一回。"]],
	"market_note":["reopen","Note","sign_today","牌子背后","把路上抄的字别进去","paper",[
		"远然|我把纸摊开，背面朝外，别进黑板缝里。","远然|上面有两个电话号码。当年我给厂里打一个，她给我拨一个。"]],
	"moon":["stop alight","Ride","seatglass","车窗边","把票贴在玻璃上","paper",[
		"远然|票角的豁口正好缺一小块。我拿它套住窗外的月亮。","远然|一拐弯，没套住。",
		"小孩|师傅，往回开一点点儿。","司机|又怎么啦？","小孩|有个人把月亮掉路上了。"]],
	"last":["bus notice","Pen","bus","站牌底下","在背面补上末班时间","pencil",[
		"远然|有人在站牌背面用圆珠笔写了个「七点十」。","远然|我把十改成了三十。","远然|墨往下滴，又落在十上面。"]],
	"borrow":["newmate looseleaf blink","Rubber","seat","窗边课桌","在课桌上盖个「借」","tick",[
		"远然|哈一口气，往桌上一按。","陈小满|借什么？","远然|这张桌子。借我两年。",
		"陈小满|不行，少算了。暑假你又不在。","远然|那借到什么时候？","陈小满|等我想要的时候跟你说。"]],
	"route":["duty erase","Pen","walkform","讲台上的表","和小满画放学路线","pencil",[
		"陈小满|借你笔用用。这个要交两张。","远然|从学校到家，路上经过哪儿也得给他写？","陈小满|你写你的。他们收底下那张。","!route_form"]],
	"five":["duty erase","Chalk","duty","后黑板","在值日栏多添一笔","pencil",[
		"远然|值日时间，四点五十到五点。","陈小满|你给那个零添了根小尾巴。","远然|五点零六。",
		"陈小满|行，谁问就说是我写的。","远然|为什么？","陈小满|我写的零，收笔就是这样。"]],
	"milk":["soda caps","Change","soda","汽水箱旁","换一把玻璃弹子","tin",[
		"小卖部阿姨|甭给了。你小时候压在我这儿的，还有七个呢。","远然|哪个小时候？","小卖部阿姨|你爸戴着蓝袖套，天天骑车来接你。","远然|后来呢？","小卖部阿姨|后来就只见他来。"]],
	"circle":["proof rank findname","Cap","rank","座次表前","在纸上比个圆","tin",[
		"远然|瓶盖扣上去，刚好遮住我名字后面的两个数字。","李佳|给我也挡一下。","远然|只有这一个。","李佳|你摁好。",
		"远然|她拿粉笔沿着瓶盖描了个圈，退一步，又在旁边画了一个。","值周生|这俩零谁给添的？"]],
	"second":["proof rank findname","Rubber","findname","第三排","把桌上的名次蹭掉","pencil",[
		"远然|木头上洇出来的一个三十七。","远然|我擦了半天，手腕上又多了一个。","值周生|这边擦完了吧？","远然|嗯。","值周生|那来擦我这个。"]],
	"wed":["breakfast","Meal","lostlist","调价单旁","压一压翘起来的那张纸","slide",[
		"李佳|你干吗？","远然|这张纸底下被风掀起来了，我给你压着。","李佳|等一下。","李佳|你拿反了。",
		"远然|她把名单调了个头。调价单底下还夹着张退款名单。姓名朝里，卡号朝外。","李佳|这回行了。"]],
	"meter":["slip extension","Change","extension","绿电话边","压住听筒下的簧片","tick",[
		"远然|一个硬币刚好压得住。","电话那头|……您拨的用户正在通话中。","远然|我还没拨号。","父亲|小然啊，别按了。我这头能听见。"]],
	"chain":["ride","Ride","ride","自行车旁","拿车票蹭一蹭链条","paper",[
		"陈小满|别蹭！","远然|晚了。","陈小满|你看这两个黑印子。","远然|车票还能用吗？","陈小满|能用。添两笔，像俩趴着睡觉的人。"]],
	"study":["paper study","Pen","study","画室里","借她一支蓝钢笔","tick",[
		"陈小满|钢笔也行。万一画错了，不能擦。","远然|那就画准点儿。","陈小满|我是说，你别动。鼻子长到眼睛上，我可不改。"]],
	"lyrics":["dub dub_gate","Note","dub_leaf","歌纸底下","把折痕夹在最喜欢的那句","paper",[
		"远然|我挑了一行最长的。","陈小满|你听过？","远然|没。","陈小满|那是编曲和伴奏的名字。","远然|她忍了一整首歌，到换面才笑。"]],
	"warm":["girl book drawer orange podium door","Sugar","orange","靠后的暖气片","把糖搁在暖气上","paper",[
		"远然|高粱饴冻得比橘子还硬。","陈小满|你放那儿温着。等会儿给我一半。","远然|你不怕粘牙？","陈小满|粘上了就没法回答问题。"]],
	"inside":["window","Daily","window","第三排窗外","把通校证递进窗缝","slide",[
		"远然|有只手拽住绳子。","远然|我没敢松。","陈小满|小声点儿。下面夹张纸。","远然|我收回来。通校证的背面多了两个铅笔点。"]],
	"quiet":["return tin peel exit","Tape","tin","窗边铁盒","把磁带搁到铁盒里试试","tin",[
		"远然|正好放平。","远然|我把盒盖合到一半。","陈小满|咱俩说话那一面，你别拿它录英语。"]],
	"ridehome":["father","Sugar","father","校门旁","把剩的糖递给爸爸","paper",[
		"父亲|这么硬。谁给你的？","远然|我妈。","父亲|她怎么就记得你？","远然|爸用戴着手套的两只手撕了半天，我给他把口撕开了。"]],
	"lend":["monday","Rubber","monday","换过的课桌","在桌角试试橡皮","pencil",[
		"远然|哈一口气，拿橡皮往桌角上一按。","远然|我把一块橡皮横过来，刚好盖住。","李佳|你自己的东西又忘拿了。","远然|先搁她这儿吧。"]],
	"packet":["snowcut nightline firelight","Note","eve_envelope","炕头","留张条给姑姑","paper",[
		"远然|我在纸上画了张嘴，旁边写了「那种夹心薄饼，别再买了」。","奶奶|后面呢。","远然|后面写什么？",
		"奶奶|你把后面也画上，你姑好照着买。","远然|我在背面画了一张火车票。"]],
	"sleeps":["snowcut nightline firelight","Sugar","eve_dinner","饺子跟前","掰一半给妹妹","paper",[
		"妹妹|我不吃，我等那只硬币馅儿的。","远然|你都打瞌睡了。","妹妹|给我包住了。等我醒了还得是这个样儿。"]],
	"edge":["exhibit stapler","Stub","exhibit","作品展后墙","用铅笔比一比纸的宽","pencil",[
		"远然|一支，两支，三支，差一小截。","陈小满|哪有拿这么短的笔量的。","远然|我还差半个月的笔。","陈小满|我有笔管。"]],
	"returnfare":["village apricot","Ride","noon_bus","河边车站","在票角记下回去的时间","pencil",[
		"远然|五点四十。","陈小满|你再写个三十。","远然|也没这班车啊。","陈小满|我到车站一掏兜，咱俩还有十分钟。"]],
	"bells":["apricot hill homebus","Key","screen_door","奶奶家纱门","用钥匙碰一下门环","key",[
		"远然|小时候奶奶午睡，我只敢碰这么一下。","陈小满|轻成这样，听不见吧？",
		"奶奶|进来呀！","远然|陈小满在院里愣了一会儿，冲着纱门喊了一声奶奶。","奶奶|哎！"]],
	"kitepatch":["oldfair","Sugar","fair_kite","断线的风筝","用糖纸糊好裂口","paper",[
		"远然|还透风。","妹妹|我出一张。","远然|你早说你也有糖。","妹妹|我专门留着，等你问我要纸。","远然|两张糖纸一红一绿。抬头看，太阳有两个颜色。"]],
	"fieldprint":["backhill","Rubber","field_bag","写名字的白布条","拿橡皮擦掉一个点","pencil",[
		"远然|铅笔写的，能擦。","父亲|擦哪个？","远然|第四个点。今天只交三袋，有一袋明年还得来。","父亲|这儿空了个坑。我补个明年。"]],
	"receipt_back":["longstreet","Pen","town_board","诊所小黑板","在票背上照着她的小字写", "pencil",[
		"陈小满|有事去家里找。","远然|家在哪儿？","陈小满|最边上种南瓜那家。","远然|我拿出车票让她画。她把刚刚写好的「找」字描了两遍。","陈小满|我写字还是这么往右歪。"]],
	"job":["studio","Pen","photo_form","柜台上的收片单","在职业那一格填上去","pencil",[
		"王杰|哪有职业这格？看清楚。","远然|……职别。被摄者的。","王杰|你非得写个啥？",
		"远然|我在头一格写了个薯字。","王杰|有了，薯假工。","远然|他没肯把底下那张还给我。"]],
	"coin":["dorm","Sugar","theatre","三〇六窗边","给下一个进来的人买张票","paper",[
		"田昊|看了也得付一颗，睡着了也得付一颗。","远然|我想请下一个。","王杰|你先看看谁来了。",
		"宿管阿姨|我就站着看一会儿。一会儿就走。"]],
	"laces":["moonoven","Pen","batch_team","墙上，十六号","给画上的鞋穿根带儿","pencil",[
		"远然|画上有一只鞋开了。","婶子|他爸左脚老开带子。孩子给画得可像。","!batch_blue","陈小满|你给他系上吧。","远然|我照着自己的鞋，给他添了个死结。","婶子|哎，他爸得蹬着脚后跟脱了。","陈小满|婶儿，可千万别替我俩解开。","!batch_back"]],
	"shorter":["halfstorey","Pen","loft_strip","窗沿边上的个头","也给自己画一道横","pencil",[
		"陈小满|头发得压平。","远然|你手怎么这么凉。","陈小满|不许动。","远然|她把我画得比她矮了一点儿。","陈小满|我五岁那年，你多大？","远然|我生日小。还差四个月。","陈小满|那就对了。","远然|她给这两道横起了名字，我四岁半，她五岁。"]],
	"bird":["stand","Shuttle","racquet","球拍旁边","补一根羽毛","tin",[
		"田昊|我妈说少哪儿补哪儿。","远然|这羽毛哪儿来的？","田昊|后厨。你试试。","远然|打过去，球在网边拐了个弯，从底下钻回来了。"]],
	"stairs":["bags swipe walkout","Note","latepaper","倒计时牌下","把纸条塞进板缝","paper",[
		"远然|我先下楼，灯给你留着。没敢写名字。","远然|风从板后穿过去，我伸手去捉。",
		"远然|捉出来一大把。每张都写着这一句。","远然|背面是我的字，从九十九，往下减。"]],
	"aim":["stand","Plane","invite","栏杆边上","把飞机朝铁道比过去","slide",[
		"陈小满|机头歪了。","远然|冲着风。","陈小满|哦。我还以为是冲着火车站。",
		"远然|要不，你给掰过来？","陈小满|不掰。等你进站了，就能知道往哪边拐了。"]],
	"steam":["bags swipe walkout","Daily","kettle","热水壶旁","对着壶嘴熏一下照片","tick",[
		"远然|边角一翘，后头还压着一张相片。","陈小满|哎，把那张还我。","远然|她把我们俩的报名照倒过来一拼。","陈小满|你看，背景上那个白点儿接上了。"]],
	"take":["camera goodbye","Film","camera","合影台前","多给王杰留一格","slide",[
		"远然|卷到二十四，别往前拧了。","王杰|干吗？","远然|照相的该上去了。","王杰|……那我站哪儿？","陈小满|你往我俩中间挤挤。"]],
	"leave":["blackrag raincheck","Chalk","june_rear","后黑板","把粉笔放回槽里","tick",[
		"远然|整整齐齐地躺着，三支。","李佳|最后一个走的人关窗。","陈小满|我刚问过了，今天可以晚走一会儿。"]],
	"desk":["lastdesk lastglass","Pen","lastdesk","窗边课桌","拿笔帽量一道划痕","tin",[
		"远然|比笔帽长一点儿。","远然|这道口子刮破过我的袖口。现在摸着，连木刺都没了。"]],
	"mark":["west","Pen","card","阅览室台灯下","把铅笔印描深","pencil",[
		"远然|纸面凹进去一点儿。笔尖沿着那一圈跑，自己写出一行字。","上一个人|要是迟到了，就说在这儿帮我搬书。","远然|我把句号也给他描上。"]],
	"silk":["west","Tape","request","点歌单","拿带子的空白边量一量","slide",[
		"远然|一张点歌单的长短，刚好录完一句。","广播员|你要给人留句话？","远然|我想听听前头那个人。","广播员|没说话。他就等那一声下课。"]]}
const ECHO={
	"moon":["远然|我手腕一转，月亮又回到那个豁口里了。"],
	"borrow":["远然|我借过这张桌子。","远然|我这学期不用。","陈小满的字|我这学期还不用。"],
	"five":["陈小满|多长？","远然|六分钟。","陈小满|这次算你写的。"],
	"coin":["田昊|上次电影散场，阿姨把那颗糖塞我枕头下了。"],
	"take":["远然|全班的合照，洗出来四十九张。王杰自己多洗了一张。"]}

static func day(g):
	return "west" if g.west.active else g.phase

static func key(id):
	return "pouch_"+id

static func carry(g):
	var mark=day(g)
	var list=[]
	if mark=="west":list=["Pen","Tape","Chalk","Daily"]
	else:
		for entry in DAYS:
			if mark in entry[0].split(" "):
				list.assign(Array(entry[1].split(" ")))
				break
		if g.read.has("cap") and mark not in ["stop","alight","bus","notice"] and list.size()<5:list.append("Cap")
		if g.read.has("red_loop") and mark=="village":list.push_front("Key")
	if list.is_empty():list=["Pen","Daily"]
	return list

static func action(id,d):
	var words=USES[id][6].duplicate()
	match id:
		"lend":
			if d.has(key("borrow")):words=["远然|借字底下多了一行。","陈小满的字|我这学期还不用。","远然|我把橡皮夹进笔盒。这下不急着还了。"]
			else:words[1]="远然|我把那个借字盖在桌角。李佳正往擦黑板的水桶里倒水。"
		"ridehome":
			if d.has(key("warm")):words=["远然|那颗糖我掰成了两半。陈小满拿走一半，还嫌小。","父亲|这么一丁点！","远然|爸，你怎么还掂啊？","父亲|有一半就行。今儿你妈说糖罐都空了。"]
		"bells":
			if d.has("north_secret"):words.insert(2,"陈小满|哦，电话里那一声。")
		"leave":
			if d.has(key("five")):words+=ECHO.five
		"coin":
			if d.has("ferry_port"):
				words=["远然|这块给查寝的阿姨。","田昊|往哪儿搁？","远然|她还得来收表。夹在门口那夹子上。","田昊|咱屋头一回往表上添个好东西。"]
		"desk":
			if d.has(key("borrow")):
				words=ECHO.borrow.duplicate()
				words.append("远然|到今天，她也没跟我要。" if d.has(key("lend")) else "远然|这行字，我今天才看见。")
			elif d.has(key("lend")):words.push_front("远然|换座那天盖的。没怎么褪。")
		"mark":
			if d.has(key("borrow")):words.append("远然|这个借字，跟我的橡皮上是一样的。")
	return words

static func echo(g,id):
	preload("res://scripts/play/waybill.gd").voice(g,id)
	var d=g.read
	if id=="lastglass" and d.has(key("moon")):g.timeline.insert(1,ECHO.moon[0])
	if id=="walkout" and d.has(key("stairs")):g.timeline.push_front("远然|从那一把纸里我只拿了一张。下楼才看清，是个零。")
	if id=="monday" and d.has(key("circle")):g.timeline.insert(1,"李佳|那俩零我没擦。连在一块儿像副眼镜。")
	if id=="eve_sweet" and d.has(key("packet")):g.timeline.append("奶奶|你那火车怎么只有一个轱辘。")
	if id=="summer_window" and d.has(key("packet")):g.timeline.append("远然|玻璃角上，那张火车票翻了个面。背后用钢笔添了个返程。")
	if id=="eve_dinner" and d.has(key("sleeps")):g.timeline.append("远然|妹妹迷迷糊糊伸出一只手，讨她那半颗糖。")
	if id=="camera" and d.has(key("job")):g.timeline=["王杰|你看我三脚架瘸的那条腿。","远然|脚底下垫的纸条上，还能认得出我们俩写的那三个字。薯假工。"]+g.timeline
	if id=="stand" and d.has(key("coin")):g.timeline=ECHO.coin+g.timeline
	if id=="lastdesk" and d.has(key("take")):g.timeline.insert(1,ECHO.take[0])
	if id=="lastdesk" and d.has(key("last")):g.timeline.insert(1,"远然|我在窗边看见大爷拿着一块布，使劲擦我写的那个三。")
	if id=="monday" and d.has(key("inside")):g.timeline.insert(2,"远然|桌角那两个坑，跟通校证上的铅笔点正好对齐。")
