extends RefCounted
# The album is derived from one book only. There is no global gallery
# state or extra save field. Each note describes a gesture already made.
const Shops=preload("res://scripts/play/shops.gd")
const Patch=preload("res://scripts/play/field_play.gd")
const Treat=preload("res://scripts/play/night_table.gd")
const N=7

static func spread(out,key,title,sub,bits,id,remark):
	if bits.is_empty():return
	for i in range(0,bits.size(),N):
		out.append({"key":key,"title":title+("  续" if i else ""),"sub":sub,"rows":bits.slice(i,i+N),"sketch":id,"aside":remark})

static func returned(r,id):
	return id in r.get("lane_visits",[])

static func make(r):
	var out=[]
	var lines=[]
	if r.has("yard_word"):lines.append(("阖家欢乐" if r.yard_word=="family" else "出入平安")+"。念到第四个字，刷子上的糨糊凉了。")
	if r.has("yard_hat"):lines.append("第二天一早，妹妹光着头去看雪人。" if r.yard_hat=="knit" else "水桶扣在雪人头上，响了一宿。")
	if r.has("yard_hits"):lines.append("隔着一堵矮墙，她还在拍打身上的雪。")
	if r.get("yard_rows",0)==3:lines.append("爸爸往煤块底下塞了张折过的纸。")
	if r.has("lane_reply"):
		if r.lane_reply=="give":lines.append("奶奶冲着听筒包了一回饺子。")
		elif r.get("lane_beats",[]).is_empty():lines.append("我没敲。姑姑隔着几百里把饭盒敲响了。")
		else:lines.append("糖盘响了"+["","一","两","三","四"][r.lane_beats.size()]+"下。姑姑拿饭盒照着敲了一遍。")
	if r.get("yard_bowls",[]).size()==3:lines.append("大烩菜盛好了。三只碗，看着一样沉。")
	if r.has("yard_shadow"):lines.append("爷爷脑袋挡住了半盏灯。")
	spread(out,"snow","屋里屋外","除夕",lines,"halfmoon" if r.has("yard_shadow") else "snowcap","照着这道影子往上比，我那时候有这么高。")
	lines=[]
	if r.has("yard_glow"):
		var story=["她画了三间房。","要我补上一行放假的日子。","从那以后，我寄回去的信都有两个日期。","一个是今天，一个是说好回家的那一天。"] if r.yard_glow[0] else ["我妹在我画的那条线上挂了个灯笼。","我说，这条路画得也太弯了。","她说，画直了你就进别人家了。"]
		spread(out,"ember","一人一笔","除夕",story,"ember","那一截亮在眼皮里，闭上眼还能看一回。")
	if r.has("feast_glass"):lines.append("小妹站在窗玻璃后面，把我爸认出来了。")
	if r.has("feast_drink"):lines.append("我爸说，咱俩小时候。")
	if r.has("feast_stool"):lines.append("我奶奶爱吃白菜，扣碗底下热着一口。")
	var tin=r.get("feast_tin",{})
	for who in ["me","mei","aunt"]:
		if tin.has(who):
			var name=Treat.NAMES[tin[who]]
			lines.append({"me":"我挑了"+name+"。","mei":"递给我妹一块"+name+"。","aunt":"留给姑姑的那一格，原来装着"+name+"。"}[who])
	if r.has("feast_paper"):lines.append("隔着糖纸看，玻璃上都结了一层糖。")
	if r.has("feast_luck"):
		lines.append("我给了爷爷一份压岁钱。他问我留哪一个。" if r.feast_luck=="return" else "往我妹的枕头底下塞了五毛钱。")
	elif r.get("feast_taps",[]):lines.append("盘子上推歪了几个，留着下回再试。")
	if r.has("feast_lunch"):lines.append("给姑，饭盒捎回来。你也。" if r.feast_lunch=="note" else "姑让我替她看看，饺子让爷爷掏了馅儿没有。")
	if r.has("feast_news"):lines.append("全家人等到最后一个节目放完。")
	spread(out,"stay","第三锅","守岁",lines,"steel" if r.has("feast_luck") else "eight","奶奶，你明天叫我。我要头一个起来。")
	lines=[]
	if r.get("north_shift",false):lines.append("爸爸在送货单背面画了一座窄桥。")
	elif returned(r,"village"):lines.append("她捏着车票，一上车先找两个人的座。")
	if r.get("north_fish",0)>0:lines.append("竹筛子里有"+str(r.north_fish)+"条鱼。把手张开，又少了。")
	if r.has("north_pods"):lines.append("镰豆铺了一地，黄黄听脚步就知道是我。")
	if r.has("north_bow"):lines.append("水管朝天一捏，袖子上沾了一截彩虹。")
	if r.has("north_hand"):lines.append("爬坡歇了三次。有一回是我装的。")
	if r.get("north_cut","")!="":lines.append("这一段留给自己看。" if r.get("north_alone",false) else "送去学校的带子上有三秒咱们村。")
	if r.get("north_muted",false):lines.append("那一声笑，我帮她擦了。")
	spread(out,"bridge","过了桥","暑假",lines,"water" if r.has("north_bow") else "shoal","竹筛子晾在桥头，谁来都能拿。")
	lines=[]
	if r.has("mill_straw"):lines.append("那床露着棉花的被子，缝了朵歪歪扭扭的小红花。")
	if r.has("mill_fed"):lines.append("小鸡听见小满叫，倒比我叫它还灵。")
	if r.has("mill_halter"):lines.append("一条马尾巴。她头回看电影也只看见这么宽。")
	if r.has("mill_tag"):lines.append("楼下搬到五楼去了。面还在竿上晾着。")
	if r.has("mill_share"):
		lines.append("短的给了我妹。她煮给我的。" if r.mill_share=="kid" else "她说数到三就松手。二和三隔了好久。")
	elif r.get("mill_sets",0)>0:lines.append("竿上挂了"+("一" if r.mill_sets==1 else "两")+"绺。摇把还等着我。")
	if r.has("mill_seen"):
		lines.append("小虾就比逗号大一点儿。")
		lines.append("我用勺子把儿，在她腕子上给她比了个镯子。" if r.mill_seen=="hold" else "我替她俩挡太阳。我妹替我抽了下摆的线头。")
	if r.has("mill_squash"):lines.append("南瓜下头压着个写了我爸名字的铅笔盒。")
	if r.has("mill_flour"):lines.append("小指头，她给我接长了一截。")
	if r.has("mill_bar"):lines.append("她比我少数了一圈。")
	if r.has("mill_towel"):lines.append("三块毛巾，不知道哪一块是干的。")
	if r.has("mill_cup"):lines.append("小满把缺口放在自己这头。")
	spread(out,"nextdoor","敲错了门","隔壁",lines,"comma" if r.has("mill_seen") else "handmill","我站在这头喊，她在那头应。")
	lines=[]
	if r.has("tile_speed"):lines.append(["它慢下来，我俩都往跟前凑。","小满对着电扇，拖了个好长的音。","二挡。她姥姥家也是这个调。"][r.tile_speed])
	if r.has("tile_clock"):lines.append("每一张挂历都在十七底下歪歪地圈了一笔。")
	if r.has("tile_elbow"):lines.append("我在下头举着白纸，等爸爸往下磕灰。")
	if r.has("tile_first"):
		lines.append("鸡蛋打急了，蓝边碗里头密密麻麻全是孔。" if r.get("tile_foam",false) else "筷子轻一点儿，搅匀了，蒸出个小岛。")
		lines.append({"middle":"我舀了岛尖儿给她。","rim":"拿醋把碗边儿浇了一圈，第一勺给小满。","sister":"第一勺给扒着门帘的妹妹。"}[r.tile_first])
	if r.has("tile_coin"):lines.append("缸里有枚白的。原来想攒钱坐车找爸爸。" if r.tile_coin=="white" else "我妹说，再等等，明年准能多捞五毛。")
	if r.has("tile_seeds"):lines.append("南瓜籽背面粘了人家的电话号码。三八。")
	if r.has("tile_hat"):lines.append("帽檐底下写了个平字。一个村里俩万平。")
	if r.has("tile_tv"):lines.append("换二十七回台，能把刚才那集再找回来。")
	if r.has("tile_jar"):lines.append("奶奶在瓶子上给我妈留了两个字，拿走。")
	if r.has("tile_bed"):lines.append("她趴着睡过。脸上能印下语文两个字。")
	if r.has("tile_noodles"):lines.append("妹妹怕我晕车，一路上都舍不得咬响。")
	var room="airholes" if r.has("tile_first") else ("change" if r.has("tile_coin") else "summerair")
	spread(out,"kitchen","珠帘后头","北屋",lines,room,{"change":"只要不说话，两扇窗户一会儿就回来。","airholes":"我小时候用的也是这只碗。","summerair":"转过来，唱一句。转回去，我接着唱。"}[room])
	if r.has("pipe_kept"):
		var pipe=preload("res://scripts/play/cold_pipe.gd")
		for shot in pipe.Reply.shots(r):
			var pick=pipe.Story.THINGS.find(shot.pipe_kept)
			var comments=["灶上的旧炉筒，卸下来四截。","我爸给我留了一截直的。","",pipe.SAID[pick],pipe.TALK[pick][-1].get_slice("|",1)]
			comments.append("我一声也没敲。" if shot.pipe_taps.is_empty() else "咚。那头照我的样子，又来了一遍。" if r.has("husk_pipe") else "小满说，拐弯那截留给她。")
			if shot.has("pipe_later"):comments.append(pipe.Reply.WHERE[shot.pipe_kept][3])
			spread(out,"tube","一小圈天",pipe.TITLES[pick],comments,"coldtube","开春。还没上学。")
			out[-1]["photo"]=shot.pipe_kept
	lines=[]
	if r.has("patch_glory"):lines.append("小满在楼道里，画过妈妈的四扇门。")
	if r.has("patch_crate"):lines.append("黄黄的窝里，也藏了个鸡蛋。")
	if r.has("patch_curl"):lines.append(["顶花带刺的那头，她说给她。","黄瓜挂在小满手指头上。她给我打了个铃。","奶奶叫她把整版报纸拿去种。"][r.patch_curl])
	if r.has("patch_red"):lines.append(["报纸裹着青西红柿。日子留在外头。","衣裳沾了点红，她还给安了个把儿。","我们俩分了一个西红柿，一半粉一半黄。"][r.patch_red])
	if r.has("patch_sound"):lines.append("开头的三声，是三棵菜。")
	if r.has("patch_taps"):lines.append(["土电话接通了，我没出声。","桃罐头里响了一声。我知道了。","敲两下。出来玩。","她的名字比我的长一拍。"][r.patch_taps])
	if r.has("patch_note"):lines.append("两股线绑在栏杆上。其实只有一根。" if r.has("patch_knot") else ("她在「然」字底下又点了四个点。" if r.patch_note=="post" else "两股线都在手里。过桥的时候记着试一试。"))
	spread(out,"patch","隔着豆角架","菜园",lines,"cans" if r.has("patch_note") else "cuke","我站这一头，你往后，往后。")
	lines=[]
	if r.has("patch_warm"):
		var nest=[["手指头捏了半天，捏到一粒。","手心里的两粒米都让它吃了。","喂完两粒，又往口袋里掏。"][r.patch_rice-1]]
		if r.patch_light:nest.append("它睁着一只眼。我手一转，它也转。")
		nest.append("白白踢了一下。还没睡醒。" if r.patch_warm=="paw" else "红的这朵有五个瓣，另一瓣叫白白咬了。")
		nest.append("早上奶奶拿筷子一划。大半边给我。")
		if r.has("mill_straw"):nest.append("磨坊里的草也有股棉花味。")
		if r.has("tile_first"):nest.append({"rim":"这一勺，我往小孔里滴了醋。","middle":"小满把碗中间的小岛吃了。","sister":"我拿了两把小勺。还是不够。"}[r.tile_first])
		spread(out,"stable","被角掀开一点","五岁",nest,"warmegg","人睡着了，脚还能跑。")
	if r.has("grove_latch"):lines.append("卡住的时候，踢右下角。我只教了一遍。")
	if r.has("grove_catch"):lines.append("下回还得接。衣裳卷起来，搁在树杈上。")
	elif r.has("grove_yield"):
		var n=r.grove_yield.count(true)
		lines.append(["五颗都捡回来了。","一颗兜住的，四颗捡的。","兜住两颗，剩下的在草里。","衣服里三颗，草里两颗。","四颗。还有一颗在草里。","她用肘弯儿救了第五颗。"][n])
	if r.has("grove_share"):lines.append("那颗有眼儿的，拿高一的线系着。" if r.grove_share=="sis" else "掰了一大一小。她两边都尝了。")
	if r.has("grove_game"):
		lines.append({"blue":"我在院里喊她。","red":"她在门里喊我吃饭。","far":"我俩都没进门。好，再玩半天。","both":"院门一关，两个人都在里头。"}[r.grove_game])
	elif r.has("grove_round"):lines.append("那一盘还留在石台上。")
	if r.has("grove_chair"):lines.append("摊主有事不在。摸一下，一颗杏核。")
	if r.has("grove_jug"):lines.append("树底下还放着半缸子水。")
	if r.has("grove_water"):lines.append("九十八，九十九，九十九。" if r.grove_water==7 else "水落下去。树底下黑了一小圈。")
	if r.has("grove_bell"):lines.append("蓝棚里，陈小满宣布放暑假。")
	var image="ninety" if r.has("grove_water") else ("shirt" if r.has("grove_coat") else "apricotgate")
	var words="等她推门了，我才喊一百。" if r.get("grove_water")==7 else ("小满在旁边给自己画了个车棚。" if r.has("grove_game") else "原来还能往山里走。")
	spread(out,"grove","杏树背后","上坡",lines,image,words)
	lines=[]
	if r.has("fair_load"):lines.append("柱叔捏着两根手指头。我勾了一下。" if r.fair_load=="even" else "柱叔回来了。我手里还有半个苹果。")
	if r.has("fair_keep"):lines.append("把手给妹妹。她分给我一小块太阳。" if r.fair_keep=="sis" else "有人在树杈上睡着了。给他留着。")
	if r.has("field_shoe"):lines.append("爸爸还问我，鹅穿不穿那么小的鞋。")
	if r.get("field_loam",0)&Patch.MARBLE:lines.append("翻了一垄土，刨出一颗玻璃球。")
	if r.has("field_sour"):lines.append("醋溜溜的汁，奶奶说沾白毛巾上洗不出来。")
	if r.has("field_paper"):lines.append("妈妈没去地里。蘸土豆的面面，她炒的。")
	if r.has("field_half"):lines.append("烫的那一口，吹了吹给爸爸了。" if r.field_half=="him" else "包给妹妹的半个土豆，捂在衣裳里。")
	spread(out,"hill","小时候的路","过会　后山",lines,"glints" if r.has("fair_keep") else "split","桥下有人喊奶奶，好几个人回头。")
	lines=[]
	if r.has("field_gap"):lines.append("石头墙空出一截，挨着两棵杨树。")
	if r.has("field_wind"):lines.append("顺风喊，听得见。顶风喊，白费力。")
	if r.has("field_glass"):lines.append("一只小玻璃杯。爸爸伸进去两根指头。")
	if r.has("field_bough"):lines.append("他说小时候耍赖不肯走，原来是他自己。")
	if r.has("field_petals"):
		if r.field_petals<255:lines.append("皮还连着。回去我还接着剥。")
		else:lines.append("橘子皮摊在手绢上，开了朵花。")
	if r.get("field_name")=="call":lines.append("我刚开口，树那头就答应了一声。")
	elif r.get("field_name")=="pocket":lines.append("小卖部赊给我九十九块。明儿还。")
	if r.has("field_whisper"):lines.append("小满也告诉我一个。答应她，不写下来。")
	spread(out,"ridge","两道弯","树下",lines,"petals","平儿。　哎。" if r.get("field_name")=="call" else "爸爸小时候也走过这两道弯。")
	lines=[]
	if r.has("town_vat"):lines.append("豆腐上头，印着秋衣一样的格子。")
	if r.get("town_music","")!="":lines.append({"two":"最后几滴豆浆，她托着我的手接住了。","sleeve":"袖口有股豆浆味。","clear":"那只碗还在晃，手上倒是一点儿没洒。"}[r.town_music])
	if r.has("town_cake"):lines.append("月饼上印着"+Shops.MOTIF[r.town_cake]+"，还有"+Shops.MOTIF[Shops.PAIR[r.town_cake]]+"。")
	if r.get("town_reply","")!="":lines.append("隔院喊小满。隔壁蒜铺也有人答应。" if r.town_reply=="call" else "小满把那一瓣掀开，我看见了针脚。")
	if r.has("town_steps"):lines.append(preload("res://scripts/play/pennants.gd").KEEP[r.town_steps])
	if r.has("town_breeze"):lines.append(preload("res://scripts/play/slipstream.gd").KEEP[r.town_breeze])
	spread(out,"street","一条街","镇上",lines,"tassel" if r.has("town_steps") else "soap","星期三休息。粉笔写的，一直没擦。")
	lines=[]
	if r.has("south_times"):lines.append("早六点一锅，下午三点一锅。小孩的脚印白花花的。")
	if r.has("south_wall"):lines.append("小满给“能吃苦”添了两个字。那年她妈走了两个月。")
	if r.has("south_bench"):lines.append("二楼的阿姨让她上屋里去哭，关上门哭。")
	if r.has("south_rabbit"):lines.append("蹲到案板那头，左眼也找着了。")
	if r.has("town_hop"):
		var tile=r.town_hop
		lines.append(preload("res://scripts/play/chalk_houses.gd").LABELS[tile]+"号。"+("左脚" if r.town_lead=="left" else "右脚")+"先跳。"+("她要的半间也画上了。" if r.has("south_pocket") else "瓦片底下一朵蓝花。"))
	elif r.has("town_stone"):lines.append("鞋印还留在粉笔格子上。")
	if r.get("town_baskets",[]):
		lines.append(("二楼" if r.town_baskets[0]==2 else "三楼")+"拿到了小兔子。"+("另外一扇窗还开着。" if r.town_baskets.size()==1 else "一包红糖，一个布石榴。"))
	if r.has("town_delivery"):lines.append("我下楼买。篮子还没我俩的拳头大。" if r.town_delivery=="ahead" else "我画了卷帘门。她画了一辆四个轮子的车。")
	spread(out,"mill","三点出锅","门洞",lines,"hoist" if r.has("town_baskets") else "houses","粉笔头揣兜里，洗了三遍还有一块白。")
	lines=[]
	if r.has("bean_lesson"):lines.append("妈妈起床那一面，得画昨天的钟。")
	if r.has("bean_cloth"):lines.append("光面儿的归我，挂在她名下。")
	if r.has("bean_heat"):lines.append("白的云挤到一块儿，中间空出点黄水。")
	if r.has("bean_share"):lines.append("我吃了一整张。街对面一眼就看见了。" if r.bean_share=="nibble" else "一边一个碗，我和妈从两头吃。")
	if r.has("bean_towel"):lines.append("禾火秋。兰字能拐三个弯。")
	if r.has("bean_song"):
		lines.append("我吹了%d声。她没吹上最高的那个。" %r.bean_song.size() if r.bean_song.any(func(hit):return hit[0]==4) else "她学着我的样子，连换气都一样。")
	if r.has("bean_call"):lines.append("我一喊，仨人都回了头。" if r.bean_call=="mum" else "她还以为是同学来找她。")
	spread(out,"dawn","四点半","八岁",lines,"sill" if r.has("bean_song") else ("curd" if r.has("bean_share") else "wake"),"王姨骑上半程，我妈骑下半程。" if r.get("bean_call")=="name" else "醒过来，先找毛巾。")
	lines=[]
	if r.has("creek_way"):
		lines.append({"cloth":"躲在床单后头，看见几双小脚。","food":"它们还够不着槽沿儿。","wait":"第三只慢，得等它过去。","hurry":"跑到桥底下，右脚就光了。"}[r.creek_way])
	elif r.has("town_sandal"):lines.append("诊所的长凳腿上，系了只绿鞋。")
	if r.has("creek_brick"):lines.append("那块砖上好多小短棍。我奶奶也绕着走。")
	if r.has("creek_touch"):lines.append("两道也没用。特长，捞鱼。" if r.creek_touch=="sleeve" else "松手，等它游过来。特长，放鱼。")
	if r.has("creek_pump"):lines.append("河水从哪儿来的？奶奶也在想。")
	if r.has("creek_cross"):lines.append("蹦了最后一下，没湿。" if r.creek_cross=="dry" else "两边裤腿都湿了。")
	if r.has("creek_leaf"):
		lines.append("下头是河湾桥。河湾桥下面呢？" if r.creek_leaf=="send" else "缺了那两页。小满说她能画上。")
	elif r.has("creek_slats"):lines.append("黄的还绊在石头中间。")
	if r.has("creek_trees"):lines.append("我听见两声。没看见鸟。")
	spread(out,"creek","水从哪里来","过水",lines,"willow" if r.has("creek_slats") else "ducklings","低头，热气就留在树外头了。")
	lines=[]
	if r.has("creek_dog"):lines.append("头一声它抬了头。再叫就不动了。" if r.creek_dog=="call" else "脚蹲麻了。它还睡着。")
	if r.has("creek_bell"):lines.append("铃铛是挂在树上的。")
	for event in (["sold","borrow"] if r.get("creek_first")=="sold" else ["borrow","sold"]):
		if event=="sold" and r.has("creek_sold"):lines.append("奶奶拿扫帚跟了我两条巷子。")
		if event=="borrow" and r.has("creek_borrow"):lines.append("奶奶敲了两回五婶家的门。")
	if r.has("creek_first") and r.has("husk_wave"):lines.append("墙根儿底下还有两小排。" if r.creek_first=="sold" else "她俩穿了一夏天的鞋。")
	spread(out,"white","你走那天","门口",lines,"whitepaw","左耳朵立着。右耳朵呢？")
	lines=[]
	if r.has("husk_evening") or r.get("husk_dark",false):lines.append("她把院门一关。咱俩就这么错过了一趟车。")
	if r.has("shade_bean"):lines.append("她妈妈用炒大豆教她算数。算不了一会儿就吃光了。")
	if r.has("shade_tile"):lines.append("挂历翻到明年七月，有个一模一样的指甲印。")
	if r.has("husk_guard"):
		var first="第一对是"+"一二三四五"[r.husk_pip-1]+"。" if r.has("husk_pip") else ""
		lines.append(first+{"she":"灯在小满手里。我一点来换她。","me":"灯在我手里。她说后半夜还有话跟我说。","both":"谁也不睡。把椅子往近挪了挪。"}[r.husk_guard])
	elif r.has("husk_hands"):lines.append("她用一只碟子把牌压住了。回来接着打。")
	if r.has("husk_watch"):
		var clock=preload("res://scripts/play/keep_watch.gd").watch_time(r.husk_time)
		lines.append(clock+"    "+{"flowers":"眨了下眼，墙边那几朵转过来了。","roof":"就这三秒，月亮挪过一根电线。","chair":"说好看花，镜头却对准了她。","sleep":"眼睛一闭一睁，脸上一道扇子印。"}[r.husk_watch])
	if r.has("husk_word"):lines.append("她说明年去她姥姥家，跟我借两节电池。" if r.husk_word=="next" else "明天，睛。后来她给我在手背上又写了一遍。")
	spread(out,"cool","借来的一夜","门里",lines,"daybreak" if r.has("husk_watch") else "cards","门一推，还是五点十七。" if r.has("husk_evening") else "门没开，客车就还没来。")
	lines=[]
	for stop in r.get("husk_stories",[]):
		lines.append({"oldfair":"手里的红提篮一沉，低头一看，胳膊已经伸进来了。","longstreet":"小满叫我伸根手指，给那包月饼重新捆一道线。","backhill":"衬里缝的扣子。那行针脚是我爸的。"}[stop])
	if r.get("husk_stories",[]).size()==3:lines.append("只给她留下根小拇指。")
	spread(out,"seat","过了桥先坐坐","行李",lines,"parcel","我讲到哪儿，她就把哪一样往腿上挪。")
	lines=[]
	if r.has("husk_grate"):lines.append("炉圈上那半个馍，还替姑姑留着。")
	if r.has("husk_ledge"):lines.append("从这块石头到那块，小时候得用两步。")
	if r.has("husk_pipe"):lines.append("透过拐弯的炉筒子，瞅见一只眼睛。")
	if r.has("husk_dial"):lines.append("小满拨了十回零。她妈妈还没下楼。")
	if r.has("husk_crate"):lines.append("一筐杏。两张挨着的车票。")
	if r.has("husk_to"):lines.append("铅笔蹭下的那张，进了小满的画夹。" if r.husk_to=="her" else "相框里有一张比我年纪大的拓印。")
	if r.has("husk_wave"):lines.append({"me":"我在第二排，自己推开了一扇窗。","both":"这扇窗涩。两个人推就开了。","shut":"玻璃起了雾。她给奶奶擦了一个小圆圈。"}[r.husk_wave])
	spread(out,"bus","第二排靠窗","回程",lines,"latch","车开了才想起来，我忘了跟谁摆手？")
	lines=[]
	if r.has("photo_negative"):lines.append("白头发的我，也戴这一副眼镜。")
	if r.has("photo_sack"):lines.append("奶奶说装两个。她用手量。")
	if r.has("photo_wall"):lines.append("报到那天，谁喊了声一寸两块。")
	if r.has("pouch_job"):lines.append("替王杰找了个薯假工。")
	if r.has("photo_roll"):
		var items=r.photo_roll
		var washed=items.filter(func(item):return item.dry).size()
		lines.append("一共照了%s张。"%["零","一","两","三"][items.size()]+("先把底片搁下了。" if washed==0 else "洗了%s张。"%["零","一","两","三"][washed]))
	if r.get("photo_for")=="door":lines.append("她说我敲。她又没教我怎么敲。")
	elif r.get("photo_for")=="glass":lines.append("我扶着凳子。王杰说，往左一点儿。" if r.has("photo_pasted") else "王杰喊我，叫我扶稳了。")
	elif r.has("photo_keep"):lines.append("那一张先晾着。夹子上还有块儿蓝漆。")
	elif r.has("photo_pose"):lines.append("灯挪好了。得叫它再坐一会儿。")
	if r.has("photo_pasted") and r.photo_for=="door":lines.append("他喊了一声『我下班』，像他爸喊的一样。")
	if lines.is_empty() and returned(r,"studio"):lines.append("机包扣好了。王师傅还给我留着灯。")
	spread(out,"prints","一寸两块","向阳照相馆",lines,"oneinch","王杰说，他该下班了。")
	lines=[]
	if r.has("peach_from") or returned(r,"peachyard"):
		lines.append("她骑车捎我。那年夏天就那一次。" if r.get("photo_for")=="glass" else "后巷六号。进门靠里，那块砖翘。")
	if r.has("peach_wash"):lines.append("袖子贴在脸上。我们一人一块。")
	if r.has("peach_mug"):lines.append("杯把儿上的线，先前拴在她床头。")
	if r.has("peach_name"):
		lines.append("秋兰同学。" if r.peach_name=="school" else "『我』是小满写的，『妈』是我写的。")
		lines.append("她说每年添一张。十七岁这页给我俩了。" if r.has("peach_photo") and r.photo_roll[r.photo_given].pose[0] else ("十七岁的寸照，缺了一边眉毛。" if r.has("peach_photo") else "一颗衬衫扣子，替我占着今年。"))
	if r.has("peach_served"):
		lines.append({"apron":"红心儿那块，叫她妈喂给了她。","cup":"舀进去的那一块，她妈没再推回来。","her":"她说蓝边那只碗底儿厚。","me":"她拿一颗西红柿咬了三口。"}[r.peach_served])
	elif r.has("peach_portions"):lines.append("勺子还在，先去拿个杯子。")
	if r.has("peach_jar"):
		lines.append({"yard":"晾衣绳带进寝室了。","bus":"天花板上也有一趟末班车。","whale":"把灯关掉，还有一截尾巴。"}.get(r.get("jar_seen",""),"上学得带个手电。她没告诉我为什么。"))
	if r.has("peach_out"):lines.append("门得留一条缝，看见人拐弯再关。")
	spread(out,"vine","两把勺子","七月  ·  小满家",lines,"yellowfruit","窗台上还有一只杯子。")
	lines=[]
	if returned(r,"dorm") or r.has("jar_downstairs"):lines.append("通校生也能上三楼。王杰说我带点儿糖就行。")
	if r.has("bottle") or r.has("bedfoot"):lines.append("暖壶撂在床脚。跳了一下，这回没烫着谁。" if r.has("bedfoot") else "壶塞紧，别让它跳出来。")
	if r.has("jar_mask"):
		lines.append("把瓶子倒过来闻。还有一股桃味。" if r.has("peach_jar") else "田昊腾了个瓶子给我。")
		var told=r.get("jar_told",0)
		if told & 1:lines.append("表弟在院里喊妈，灶房里两个人应。")
		if told & 2:lines.append("王杰开车，整条街都在水底下。")
		if told & 4:lines.append("鲸露在窗户外头，尾巴还在屋里。")
	if r.has("ferry_port"):
		lines.append("纸船停在桥底下，等雨小点儿。" if r.ferry_port=="bridge" else "还没到路口，他爸就出来接他。")
		lines.append("关灯之前只有一条鱼。关了灯，有三条。" if r.ferry_hidden else "宿管阿姨给了块糖。她也交票钱了。")
	if r.has("jar_downstairs"):lines.append("楼下有人喊，六楼都有人答应。")
	spread(out,"lamp","上铺离天近","三〇六",lines,"ripples" if r.has("jar_mask") else "ferry","睡不着的时候，听室友翻身。")
	lines=[]
	if r.has("batch_dough"):lines.append("她拿拳头往面上一摁，印子慢慢地平了。")
	if r.has("batch_phone"):lines.append("饭盒里夹了张没抠干净的条。气门芯。")
	if r.has("batch_pump"):lines.append("铁家伙叹一口气，月饼上就有花了。")
	if r.has("batch_gold"):
		var result=preload("res://scripts/play/two_tins.gd").result(r.batch_gold)
		lines.append({"light":"浅的多，给姥姥多搁了两块。","both":"深的给她跟她爸，另一盘留给了她妈。","dark":"都糊了边。她说明早起来给妈妈热牛奶。"}[result])
	if r.has("batch_knot"):lines.append("底下那只蝴蝶藏得很好。" if r.batch_knot=="bottom" else "她说这个结，隔着街也能看见。")
	if r.has("batch_piece"):lines.append({"hers":"那一块核桃仁自己跑到她手心里。","mine":"我还给她的时候，她眯起眼睛笑了。","paper":"把纸叠四叠，中间还有一颗核桃仁。"}[r.batch_piece])
	if r.has("batch_for"):lines.append("她让我走出去好远，喊她一声。" if r.batch_for=="me" else "三个人的名字，中间添两个字，等我。")
	if lines.is_empty() and returned(r,"moonoven"):lines.append("八月十四，街上还亮着一家的灯。")
	spread(out,"package","搭一炉","镇上",lines,"bowtie" if r.has("batch_knot") else ("walnut" if r.has("batch_piece") else "hotiron"),"还有五分钟。我把表往回拨了一点。")
	lines=[]
	if r.has("loft_ate"):lines.append(["我把梨把上的叶子送给她了。","她说最黑的甜。我们俩都没松嘴。","这只磕过。小满让我去拿有豁口的杯子。"][r.loft_ate])
	if r.has("loft_bed"):lines.append("她用土豆刻了个章，给妈妈准了一小时假。")
	if r.has("loft_strip"):lines.append("快九岁，快十八岁。笔尖离她的头还差一点儿。")
	if r.has("loft_page"):lines.append("她帮我把四个角磕齐。没缺的那本，留给了我。")
	if r.has("loft_spoon"):lines.append("这勺子刚开始硌得慌，走到一楼，手心都热了。" if r.get("loft_rhythm",[]).size()>=32 else "一声，就够她听见了。")
	if r.has("loft_exit"):lines.append("一块砖两个人抬。抬到二楼半，歇了一刻钟。" if r.loft_exit=="pair" else "三楼窗户外头，小满比手指头还小。")
	spread(out,"loft","二楼半","家属院",lines,"iron","我姥姥住三楼。我住这儿。")
	if not r.get("lane_notes",[]).is_empty():out.append(preload("res://scripts/chapters/word_from_home.gd").leaf(r.lane_notes.back()))
	if out.is_empty():spread(out,"empty","我还记得","扉页",["上车的时候跟我说一声。","空着手来，回来的时候得帮我拿东西。"],"snowcap","有个帽子要带给你妹妹。")
	return out
