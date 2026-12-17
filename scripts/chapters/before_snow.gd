extends RefCounted
# A parallel way through the parents' meeting. Keep the same decision at the
# classroom door, but the girl gets to ask for it in her own voice.
const House=preload("res://scripts/world/porter_room.gd")
const P=House.P
var land=House.new()
var hands=preload("res://scripts/play/spare_mitten.gd").new()
var wool=preload("res://scripts/play/knitting.gd").new()
var pose=[]
const TARGETS={
	"gatehouse":[P+Vector3(1.416,1.292,2.824),"和小满一起上楼","窗边能晾手套，背靠背的木椅上有毛线。想上楼时推开红箱子旁边的门。",2.055],
	"porter_pegs":[P+House.LINE-Vector3.UP*.106,"给手套配对","",2.253],
	"porter_yarn":[P+House.CHAIR,"帮她缠毛线","",2.183],
	"porter_girl":[P+House.GIRL+Vector3.UP*1.422,"和小满待一会儿","",1.951],
	"porter_log":[P+Vector3(3.506,.856,.055),"翻开送东西的登记簿","",2.076],
	"porter_cubby":[P+Vector3(3.84,1.453,.23),"找三班的信格","",2.341],
	"porter_gift":[P+Vector3(3.48,.88,-.518),"掰开报纸角","",2.064],
	"porter_phone":[P+Vector3(3.519,.993,.94),"替师傅接个电话","",2.192],
	"porter_steps":[P+Vector3(-.08,1.79,-3.),"往楼上看","",2.348],
	"porter_pump":[P+Vector3(-3.875,.926,-2.42),"提提打气筒","",1.939],
	"porter_boot":[P+Vector3(-2.44,.128,-2.24),"蹲下看这几双鞋","",2.184],
	"porter_stove":[P+Vector3(2.951,1.03,-1.95),"把手搁在炉边","",2.103],
	"porter_clock":[P+Vector3(-2.646,2.10,2.85),"看墙上几点了","",2.486],
	"porter_satchel":[P+Vector3(-1.466,.6,2.447),"坐在旧书包旁边","",1.966],
	"porter_box":[P+Vector3(.343,1.377,2.738),"往红箱子里投张回执","",2.064],
	"porter_card":[P+Vector3(-3.91,1.803,1.983),"把日历撩起来","",2.208]}
const LINES={
	"porter_stay":["!meeting"],
	"porter_down":["!porter_day","门房师傅|门口蹭蹭脚啊。","陈小满|我给你留了半边暖气。","远然|这上头全挂满了。","陈小满|底下。伸脚。"],
	"porter_girl":["远然|你妈来了没？","陈小满|来了。坐得挺直。我刚下楼，看见她把我椅子又往前挪了挪。","陈小满|一会儿回家，又该说我趴得近了。",
		"远然|她坐的是你那把矮的，上礼拜拿出去修过。","陈小满|那完了。","远然|怎么？","陈小满|垫椅子腿的那本，封面上写着我妈的名字。","远然|……","陈小满|她小时候的算术。用铅笔写的。我涂了好几道算不对的，叫她回家改。"],
	"porter_pegs":["陈小满|下午体育课，又捡了一兜。师傅让咱一副一副夹起来。","!porter_match",
		"陈小满|红的这只，小时候我妈给我织的。扔在家里好多年了。","远然|那怎么又上这儿来了？",
		"陈小满|她嫌秤砣凉，今早揣着走了。她戴不了，使两根手指头勾着。",
		["挂在门把手旁边。她下楼能看见。","先放你书包那儿吧。散会了给她。","porter_nail","porter_bag"]],
	"porter_nail":["!porter_nail","!porter_hook","陈小满|给我。挂低点，她眼睛光看脚底下。","远然|底下是刚扫的雪。","陈小满|是，她去接我，也是这么看。先找我那双鞋。","!porter_up"],
	"porter_bag":["!porter_bag","!porter_mug","远然|她把红手套摊开，抱住了一只搪瓷缸。","陈小满|等下端上去。她一紧张就口干。","远然|满满一缸？","陈小满|水只有一半。我给她留了半缸哈气。","!porter_up"],
	"porter_yarn":["远然|师傅，这两把椅子有人坐吗？","门房师傅|你看呢？我老伴儿借了，拆毛衣。",
		"陈小满|我怕它散。来，你把这头捏住。","!porter_wind","门房师傅|剪了那截短的，赏你俩。","陈小满|这么长，做什么好？",
		["穿过我的袖筒，拴手套。","给半截铅笔缠个笔套。","porter_sleeve","porter_pencil"]],
	"porter_sleeve":["!porter_sleeve","陈小满|胳膊张开。再张开点儿。","远然|她把线比到我手心里，右边多出来半尺。","陈小满|留着。明年胳膊还要长。"],
	"porter_pencil":["!porter_pencil","陈小满|你那个还能拿起来？","远然|能啊，你看。","远然|我把整只拳头都翻给她看。","陈小满|我帮你想想。先别再削了。"],
	"porter_log":["!porter_log","远然|六行。高二三班，远万平，烤红薯。","陈小满|你爸这个远字，写得像拉着个爬犁。","门房师傅|还有一个，高二三班，刚才光顾着摘手套，上去了。你知道叫什么，给填上吧。",
		"远然|我刚写了个陈，她把笔拿走了。","陈小满|你也当我妈姓陈。","远然|她把纸往上一折，隔着下一张写了三个字。","!porter_sign",
		"陈小满|吴秋兰。秋天的秋，兰花的兰。","远然|我以前老听人喊她小满妈。","陈小满|我姥姥叫她兰兰。","!porter_up"],
	"porter_cubby":["!porter_cubby","远然|三班的信格塞得满满的。有一封，收信人只写了外号。","门房师傅|我认得。高考完了，年年冬天给我寄一双棉鞋垫。","远然|师傅，您也叫毛猴？","门房师傅|你把那个也字给我去喽。","!porter_up"],
	"porter_gift":["!porter_gift","门房师傅|这个你可别拿走。你爸留给我的。","远然|我爸能舍得挑个这么大的？",
		"门房师傅|说是你小时候，老在我这屋蹭炉子。问我要火钩子挖灰。","远然|那会儿他带我送过两年煤。","门房师傅|你光捡里头那点儿亮的。兜里装半斤，重得提不上裤子。","!porter_up"],
	"porter_phone":["!porter_phone","远然|喂？县中。","电话那头|能喊一下高二三班的……","远然|哪个同学？","电话那头|喊我妈。","远然|……","电话那头|我在小学门口呢。告诉她我进文具店写作业了，多晚都行。",
		"远然|小满撕了张纸，在上头写了文具店。","陈小满|喂？你书包重不重？","电话那头|……我没拿书包。","陈小满|那写什么作业呢？","电话那头|我想多看会儿漫画嘛。","!porter_up"],
	"porter_steps":["!porter_steps","远然|二楼那扇窗子上，有人拿一根指头学我俩画画。","陈小满|你看出来了没？","远然|椭圆，俩耳朵。","陈小满|他在擦一个圆窟窿，好往下找他儿子呢。","!porter_up"],
	"porter_pump":["远然|脚踩的那片铁，左一块右一块，焊了好几回。","门房师傅|上回坏了，还是个来接孩子的给弄好的。","远然|焊得这么难看。","门房师傅|你们爷俩说的一样。"],
	"porter_boot":["远然|这双是我妈也有的那种黑棉鞋。里头塞着一张卷起来的卷子。","陈小满|我也拿那个烘鞋。刚发回来的，油墨还香。","远然|要是考得好呢？","陈小满|那也得等鞋干了再拿回去。"],
	"porter_stove":["门房师傅|手别离太近。","远然|他把茶缸子给我挪开一小块地方。","陈小满|我烤手背，你烤手心。","远然|我们两个掌心对着手背，刚好把那块地方占完了。"],
	"porter_clock":["远然|六点不到。","陈小满|你光看秒针，不嫌慢啊？","远然|走六十下，楼上的人就少一句批评我的话。","陈小满|那我帮你数。这下算我的。"],
	"porter_satchel":["远然|这书包看着跟我小学那个一样。锁扣没了，拿根红鞋带拴着。",
		"门房师傅|坐吧。坐一半，给她留一半。","陈小满|师傅，我站会儿就行。","远然|她拿书包往我这头推了一点，又推了一点，终于坐下了。"],
	"porter_card":["远然|明天，星期六。","陈小满|你把它放回去，明天的事明天看。","远然|日历底下，一个铅笔写的「还」。","门房师傅|你俩要是想起来我该还什么，记得跟我说一声。"],
	"porter_box":["远然|请把你最想跟家长说的话写在背面。","陈小满|你要写什么？我转过去。","远然|她转过去了。对着窗玻璃，睁着眼。",
		["听我把一句话说完。","进我屋之前，先敲敲门。","porter_sentence","porter_knocks"]],
	"porter_sentence":["!wish1","陈小满|句号点上没？","远然|没。我留了一点地儿。"],
	"porter_knocks":["!wish2","远然|小满往玻璃上轻轻敲了两下。","陈小满|让我进来吧，外面冷。"],
	"gatehouse":["远然|楼上的椅子响了。","陈小满|等一下。要是我妈问，画本里那几张，你看没看过……",
		["嗯。你说，我听着。","我知道。打死我也不往外说。","porter_listen","porter_quiet"]],
	"porter_listen":["!porter_hear","陈小满|你就照实说。第一张窗户，剩下两张是你。","远然|第三张上头，有我给你写的……","陈小满|先说前两张。剩下的，留给我说。","远然|好。","!porter_back","父亲|小然！过来一下。"],
	"porter_quiet":["!porter_hush","陈小满|你又知道什么了？","远然|她拿鞋尖把草垫子翘起来的一角踩平。","陈小满|算了。上楼吧。","!porter_back","父亲|小然！过来一下。"]}

func offer(g,ids):
	if g.phase!="gatehouse":return
	for id in TARGETS:
		if id=="gatehouse":continue
		if id=="porter_log" or not g.read.has(id):ids.append(id)

func event(g,id):
	match id:
		"day":
			g.pending="gatehouse"
			g.transition("porter_day")
			return true
		"back":
			g.transition("porter_back")
			return true
		"hear","hush":
			g.heard=id=="hear"
			g.read.porter_asked=id
		"match":
			hands.begin(g)
			return true
		"wind":
			wool.begin(g)
			return true
		"sleeve","pencil":g.read.porter_thread=id
		"bag","nail":
			g.read.porter_spare=id
			land.arrange(g.read)
		"log","phone","cubby","gift","steps","mug","hook":
			pose=[g.player.transform,g.eye.transform,g.eye.fov]
			land.clip(g,id)
			if id=="phone":g.snd.fx("key",-17.,.74)
		"up":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.focusing=false
			pose.clear()
		"sign":
			g.read.porter_signed=true
			g.snd.fx("paper",-19.,.878)
			land.arrange(g.read)
	return false

func recall(g,id):
	var r=g.read
	var spare=r.get("porter_spare","")
	var yarn=r.get("porter_thread","")
	match id:
		"gatehouse":
			if r.has("porter_phone"):g.timeline.push_front("陈小满|刚刚那个电话，我找着人了。你猜怎么着？她说书包搁她自行车筐里呢。")
			if spare=="bag":g.timeline.push_front("远然|搪瓷缸让她裹了一圈又一圈。开门的时候，一滴水都没洒。")
			elif spare=="nail":g.timeline.push_front("远然|上楼之前，她又去把手套捋平了一次。")
		"porter_log":
			if r.has("porter_signed"):g.timeline=["!porter_log","远然|手套，吴秋兰。最后一笔，小满的兰字收得比别的字都轻。","!porter_up"]
		"porter_pegs":
			if r.get("porter_pairs",[]):g.timeline=g.timeline.slice(g.timeline.find("!porter_match"))
		"porter_yarn":
			if r.get("porter_loops",0):g.timeline=["陈小满|你别动，我看看哪头是活的。"]+g.timeline.slice(g.timeline.find("!porter_wind"))
		"return":
			var at=g.scenario.anchor(g.timeline,"keep_book")
			if spare=="bag":g.timeline.insert(at,"小满妈妈|我不渴。你先别忙着给我倒水。")
		"tin":
			if r.get("porter_asked","")=="hear":
				g.timeline[4]="陈小满|刚才在底下，我还说剩下那张留给我。真轮到我说，牙齿都在打颤。"
			elif r.get("porter_asked","")=="hush":
				g.timeline[4]="陈小满|我在传达室想跟你说，别瞒着我妈。你都没等我说完。"
		"father":
			if yarn=="sleeve":g.timeline.insert(g.timeline.find("!remember_call"),"远然|我今儿也穿了根。右边有点儿长。")
			if spare=="nail":g.timeline.push_front("远然|出校门的时候，门把手旁边空了。我往前看了好几眼。")
		"monday":
			if yarn=="pencil":g.timeline.insert(g.timeline.find("!afterword"),"远然|我对着窗户往笔管里瞧。里边儿是红的，毛线还在。")
			elif yarn=="sleeve":g.timeline.insert(g.timeline.find("!afterword"),"远然|我刚一抬手，右边的手套哒一下，直掉到前桌的凳子上。")
		"stitching":
			if yarn and not r.has("noon_stitch"):g.timeline.push_front("陈小满|你还记不记得那两把椅子？今儿可得你伸着手了。")
		"shift_book":
			if r.has("porter_signed"):
				g.timeline+=["远然|我认得了。兰兰。","吴秋兰|啊？","远然|……阿姨好。","陈小满|完了，你可别抬头。我妈笑起来得捂一会儿。"]
		"her_hands":
			if spare=="bag":g.timeline.push_front("陈小满|我妈那天一口也没喝。半夜我起来找水，杯底下的红手套，叫她补得严严实实的。")
			elif spare=="nail":g.timeline.push_front("陈小满|我妈那杆秤，到了夏天还长一只红手套呢。")
		"lastglass":
			var k=g.timeline.find("!answer_group")
			if k>=0 and r.has("porter_signed"):g.timeline.insert(k,"远然|后来我也去学校给人送过东西。笔一落到纸上，就去找那本子上的第七排。")

static func valid(r):
	for key in TARGETS:
		if r.has(key) and (not r[key] is bool or not r[key]):return false
	var n=r.get("porter_loops",0)
	if not n is int or n<0 or n>12:return false
	if r.has("porter_thread") and (n!=12 or r.porter_thread not in ["sleeve","pencil"]):return false
	var pairs=r.get("porter_pairs",[])
	if not pairs is Array or pairs.size()>3:return false
	for k in pairs:
		if not k is int or k<0 or k>2 or pairs.count(k)!=1:return false
	if r.has("porter_spare") and (pairs.size()!=3 or r.porter_spare not in ["nail","bag"]):return false
	if r.has("porter_asked") and r.porter_asked not in ["hear","hush"]:return false
	return not r.has("porter_signed") or (r.porter_signed is bool and r.porter_signed)
