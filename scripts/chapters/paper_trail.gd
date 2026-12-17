extends RefCounted
# A folded note leads to a scene, never straight to its consequences.
# Narrative copy, gesture hints and the playtest index share this record.
const SCHOOL=[
	{"name":"铃响以前","notes":[
		{
			"id":"race","entry":"stop","spot":"seatglass","where":"七路车",
			"by":"远然","title":"车窗上跑的小人",
			"voice":["小时候坐车，我总给他挑条好走的路。","到电线杆跟前就不敢眨眼。"],
			"find":"下车前按 F，坐到空座上。",
			"hands":["空格跑起来，再按一次跳。E 能帮跳。","遇到红书包，按住 S 等一等。C 起身。"],
			"when":"rail_marks","echo":"车票翻过来，栏杆还在。",
			"script":"play/rail_race","qa":"window_ride",
			"later":"红书包被挂住时有没有等，决定车窗画上的间距。走过的栏杆保存在票背。"
		},
		{
			"id":"swallow","entry":"blink","spot":"ray","where":"靠窗第三排",
			"by":"陈小满","title":"闭眼找燕子",
			"voice":["表借你，表带别拽啊。","你闭眼的时候，我会替你看李佳。"],
			"find":"交表前，在自己桌上找绿手表。",
			"hands":["按住空格闭眼，松开再看。F 可切换。","鼠标或方向键移光斑。E 请她来。"],
			"when":"sunspot","echo":"练习册上有一小块白。",
			"script":"play/glint","qa":"sunspot",
			"later":"先找燕子才有机会碰到检查表上自己的名字。可擦淡，亦可原样交回。"
		},
		{
			"id":"route","entry":"duty","spot":"walkform","where":"前讲台",
			"by":"李佳","title":"一式两联",
			"voice":["你俩回家到底顺不顺路？","画在这张上。下面那联我得交。"],
			"find":"擦黑板之前，朝路线表按 R。",
			"hands":["左右选地点，E 落笔。空格抽走底纸。","F 翻看，Z 退笔，X 搁下。到站再交。"],
			"when":"pouch_way","echo":"钢笔蹭了我一手蓝。",
			"script":"play/walk_form","qa":"walk_form",
			"later":"抽掉复写纸的路只在自己手里。两联在错题本中可对照，年级组按底联念地名。"
		},
		{
			"id":"cap","entry":"soda","spot":"soda","where":"小卖部",
			"by":"陈小满","title":"压线也算",
			"voice":["瓶子要还给阿姨，盖儿归我。","你先来，我把中间那条线画粗一点。"],
			"find":"先买两瓶桔子汽水，再去长亭。",
			"hands":["A、D 调方向。按住空格，松手弹出。","E 可以帮弹。蓝盖要停在粉笔线上。"],
			"when":"caps","echo":"汽水瓶收走了，桌上留了两个圈。",
			"script":"play/lids","qa":"pavilion",
			"later":"压线、碰到另一枚、自己弹到和请人帮忙分开记。错题本会在相应位置回看瓶盖。"
		},
		{
			"id":"keys","entry":"terminal","spot":"terminal","where":"微机室",
			"by":"陈小满","title":"两把钥匙",
			"voice":["先别管机子要你填什么。","方向键借我一半，咱俩试试能不能回家。"],
			"find":"从黑板数第三排，找十七号机。",
			"hands":["方向键一起走。Z 退，R 重来，F 问路。","E 敲门或接着上学。X 把键盘给她。"],
			"when":"lab_keys","echo":"她存了一遍我俩走的路。",
			"script":"play/home_keys","qa":"computer_class",
			"later":"两个小人同向走，可以只到一家。走过哪段和上台演示的选择会改变投影与后来的取钟单。"
		},
		{
			"id":"address","entry":"send_17","spot":"lab_names","where":"另一台电脑",
			"by":"陈小满","title":"一行住不下",
			"voice":["这个框是给谁留的啊？","我家门牌还没写完，光标就不动了。"],
			"find":"上台前去另一台电脑找登记表。",
			"hands":["↓ 换行，→ 拉宽，空格把限制擦掉。","E 留下，X 放下。演示之前可以改。"],
			"when":"lab_space","echo":"上机簿上折了一角。",
			"script":"play/blank_form","qa":"computer_class",
			"later":"另起一行、拉宽或擦掉。选择改变投影表格里的字样，上台前可以改动。"
		}
	]},
	{"name":"交到谁手里","notes":[
		{
			"id":"proof","entry":"proof","spot":"proof","where":"早读",
			"by":"远然","title":"卷子背面",
			"voice":["我记得英语最后一题是阅读。","刚才我低头那会儿，谁又发了一张？"],
			"find":"找靠窗第三排，那摞卷子上压着蓝瓶盖。",
			"hands":["空格抬头、低头。1、2、3 圈选。","A、D 挪瓶盖，H 看提示，E 请人帮写。"],
			"when":"morning","echo":"一摞卷子。只写过一个名字。",
			"script":"chapters/morning","qa":"morning",
			"later":"同一道题能被发下来几遍，记在错题本里。看清纸面就能往下走，无须做出满分。"
		},
		{
			"id":"tray","entry":"breakfast","spot":"griddle","where":"一食堂",
			"by":"陈小满","title":"端碗热的",
			"voice":["我拿发卡给你占了座。","你端的是汤吧？那我把书挪开点儿。"],
			"find":"三个窗口挑一处。桌上有占座的东西。",
			"hands":["WASD 走，按住 Shift 端稳点。","H 换个座儿看。走近桌边按 E 坐下。"],
			"when":"meal_pick","echo":"袖口又该洗了。",
			"script":"chapters/refectory","qa":"trays",
			"later":"选窗口、找哪一桌、汤有没有洒都能改变早餐对话，也可以空手去看成绩。"
		},
		{
			"id":"slip","entry":"rank","spot":"rank","where":"三班课桌",
			"by":"田昊","title":"倒扣着传",
			"voice":["收到我那张了？折角朝下。","我奶奶写的那俩字，我自己认得。"],
			"find":"看完座次表，对着别人的名牌按住 E。",
			"hands":["可以一直按，或按 F 让后排搭把手。","纸到手后 F 翻看，E 传出去。"],
			"when":"covered","echo":"下一双手已经伸过来了。",
			"script":"chapters/face_down","qa":"face_down",
			"later":"三组回执分别记录是否传过、是否翻看。田昊的包裹、王杰的单人照、李佳的母亲各有后话。"
		},
		{
			"id":"phone","entry":"slip","spot":"slip","where":"年级组",
			"by":"远然","title":"分机三位数",
			"voice":["那天我打了两遍腹稿。","厂里有人一喊我爸，全忘了。"],
			"find":"先拿成绩条。右边桌上有绿电话。",
			"hands":["照便签拨分机，可以点，也能按数字。","退格改号。接通后想想第一句说什么。"],
			"when":"extension","echo":"他袖子上还套着蓝袖头。",
			"script":"chapters/report","qa":"staff",
			"later":"名次与分机号相同。先问父亲吃了没，后面会多出暖气上的包子。"
		},
		{
			"id":"chair","entry":"roll","spot":"","where":"第七排",
			"by":"远然","title":"少一只胶皮脚",
			"voice":["我明明把椅子靠墙放了。","每回我一转身，它就挨着我一点。"],
			"find":"先取铅笔。听见椅子响，回头看看。",
			"hands":["走近按 E 搬椅子，找地上的粉笔印。","H 看空处，转开按 F 放回。也能绕开。"],
			"when":"seat_for","echo":"地上原来有两道印子。",
			"script":"chapters/visiting","qa":"visiting",
			"later":"摆到第七排或门口，临时座号与听到的家长不同。绕过也能回去找原带。"
		},
		{
			"id":"paw","entry":"breakfast","spot":"calico","where":"一食堂",
			"by":"李佳","title":"猫的稿费",
			"voice":["后厨扣了一碗鱼，没敢给。","咱校刊头一遭碰上不会签字的。"],
			"find":"三号窗口回头找柱子。木箱上趴着一只猫。",
			"hands":["拖领条，或按 1 2 3。敲两下空格。","F 连敲。Z 换一张，E 收好，X 放回。"],
			"when":"paw_mark","echo":"爪印印上了。",
			"script":"chapters/cat_essay","qa":"cat",
			"later":"谁替猫领稿费，决定冷面摊那一段闲话和尾声后墙根的重逢。端着碗来，汤也会替你留着。"
		}
	]},
	{"name":"绕远那条路","notes":[
		{
			"id":"sketch","entry":"palace","spot":"palace","where":"后街画室",
			"by":"陈小满","title":"你画我，还是车",
			"voice":["老师多给了张纸。","你把我校徽那块儿空开，我自己补。"],
			"find":"看招生栏，拿半张报纸，再去画架前。",
			"hands":["按住左键画，右键退一笔。","空格借条线，E 收画。"],
			"when":"charcoal","echo":"报纸上蹭下一点黑。",
			"script":"play/charcoal","qa":"film",
			"later":"画小满或自行车，按自己的笔迹保存。春天的署名和散场能重新翻到。"
		},
		{
			"id":"bell","entry":"racks","spot":"racks","where":"画室车棚",
			"by":"远然","title":"上坡前拐一下",
			"voice":["我蹬车，她替我攥着那张报纸。","前头在放歌，要不要把车停一会儿？"],
			"find":"找到绿车。进弯之前按 F 拐进后街。",
			"hands":["W 蹬车，S 刹车，A、D 转把。E 自动骑。","空格响铃。再按 F 可换回原路。"],
			"when":"bell_twice","echo":"铃响了两下。",
			"script":"chapters/saturday","qa":"duet",
			"later":"是否拐进音像店决定能否碰到琴和电视。两声铃另在回程和错题本被记起。"
		},
		{
			"id":"duet","entry":"dub","spot":"dub","where":"后街音像",
			"by":"陈小满","title":"一人半首",
			"voice":["耳机右边坏了，咱俩听左边。","漏了几拍，你听出来没有？"],
			"find":"在店里找电子琴，起身后还能再弹。",
			"hands":["1 至 8 弹八拍，空格歇一拍，退格改。","R 重听，Tab 换她，E 合奏、留下，C 走。"],
			"when":"duet","echo":"我后来能光听见左边。",
			"script":"play/duet","qa":"duet",
			"later":"可自己补八拍、交给她或起身。保留的版本能在错题本重听，人物页会记得谁接了下半段。"
		},
		{
			"id":"screen","entry":"dub","spot":"dub_film","where":"电视柜",
			"by":"远然","title":"试机画面",
			"voice":["小满在电视里指着我身后。","我想看看，店门真的关严了没有。"],
			"find":"推门离开之前，去看看电视。",
			"hands":["空格回头看门，再按一次看屏幕。","E 随时离开，离开前听听动静。"],
			"when":"trial_row","echo":"门外头比屏幕里亮一点。",
			"script":"play/trial","qa":"duet",
			"later":"回头和盯着试机带会看到不同的店门。见过那一排才会在错题本留下记录。"
		},
		{
			"id":"window","entry":"girl","spot":"girl","where":"家长进校前",
			"by":"陈小满","title":"给车安个后座",
			"voice":["我替你留了个座儿。","车把那边你来画，趁窗户还没干。"],
			"find":"帮她收好红本子，去暖气片上剥橘子。",
			"hands":["左键在窗上画，右键擦。","按 E 离开。过一阵还能回来看。"],
			"when":"orange","echo":"热橘子有点苦。",
			"script":"play/mist","qa":"route",
			"later":"玻璃上的笔迹保存在 marks 图层。家长会散场后回到教室，手画的线还在。"
		}
	]},
	{"name":"窗底下的光","notes":[
		{
			"id":"flower","entry":"snowcut","spot":"snowcut","where":"除夕的堂屋",
			"by":"远然","title":"一剪八瓣",
			"voice":["奶奶拿糖纸给我比了一个样。","展开的时候先遮着灯看。"],
			"find":"找方桌，上面放着红纸和剪子。",
			"hands":["左键剪，右键补，Z 撤，空格展开。","方向键换刀口，F 试样，E 贴上，X 搁下。"],
			"when":"eve_paper","echo":"我剪的，奶奶扶的。",
			"script":"play/shears","qa":"eve",
			"later":"刀口保存在窗上，夏天带小满进院还能辨认。可以贴整张红纸或搁下。"
		},
		{
			"id":"seats","entry":"noontable","spot":"sit_four","where":"北窗小饭桌",
			"by":"陈小满","title":"四个小的",
			"voice":["大冬小冬得挨着坐，他俩就一本书。","你看，北窗底下多亮堂。"],
			"find":"挂牌前，去屋里两张矮桌旁看看。",
			"hands":["方向键选凳子，空格搬起或放下。","F 照名次排，Z 退一步，E 留下，X 先走。"],
			"when":"noon_seats","echo":"水泥地上拖出两条白道。",
			"script":"play/market_table","qa":"noon",
			"later":"安排四人的阅读和座位。给窗边让位且答应搭班会教画，没让开就去搬桌子。"
		},
		{
			"id":"sew","entry":"noontable","spot":"stitching","where":"缝纫机",
			"by":"陈小满","title":"我扶布，你踩",
			"voice":["小时候我只够得着底下这块踏板。","脚一快，我妈就敲我脑袋。"],
			"find":"挂牌之前，找靠墙的脚踏缝纫机。",
			"hands":["按住空格踩，左右扶布。F 让她搭手。","Z 拆线，E 留下，X 先歇会儿。"],
			"when":"noon_stitch","echo":"有一截针脚跟旁边不太一样。",
			"script":"play/treadle","qa":"noon",
			"later":"针脚按原样缝进布兜，能否装下画纸和谁拿走粉笔一起决定去寄画或留下睡午觉。"
		},
		{
			"id":"beads","entry":"noontable","spot":"counting","where":"旧菜站",
			"by":"陈小满","title":"算盘拨给谁看",
			"voice":["妈以前下了班，算盘都锁起来。","现在这档红的归我管了。"],
			"find":"门口挂牌以前找算盘，试试红珠子。",
			"hands":["方向键拨下珠，空格拨上珠。也能点。","上珠算五。F 归零，E 留数，X 搁下。"],
			"when":"noon_count","echo":"手指头记住了珠子响几声。",
			"script":"play/market_table","qa":"noon",
			"later":"算盘上的人数影响要留几双筷子的说法，长大后回菜站再看一遍。"
		},
		{
			"id":"tick","entry":"watchdesk","spot":"watchdesk","where":"对街修表铺",
			"by":"陈小满","title":"一刻钟归谁",
			"voice":["隔着马路，我妈拿筷子敲锅沿。","听听这两只钟，哪个跑得急？"],
			"find":"工作台上，两只摆挨在一起。",
			"hands":["↑ ↓ 调右边的摆，空格再听，F 她来。","E 定饭点，左右拨红针，再按 E。X 先走。"],
			"when":"watch_time","echo":"取钟单上有一小截红线。",
			"script":"play/alarm_hand","qa":"clock_street",
			"later":"可留原样或早晚一刻。取钟单、吃饭那天和四年后再次拨动红针会提起时间归谁。"
		},
		{
			"id":"light","entry":"podium","spot":"lantern","where":"家长会前",
			"by":"陈小满","title":"谁来接",
			"voice":["你把第一排那个开关推上去。","我上小学那会儿，回家得过三道门。"],
			"find":"站到讲台前面，转身找第一排那台投影仪。",
			"hands":["点镜片或按数字转。H 帮一手，Z 退。","F 抽掉表、掀放缺角，E 选定，X 收起。"],
			"when":"glass_path","echo":"光还在那扇窗上。",
			"script":"chapters/small_light","qa":"lamps",
			"later":"三张透明片。最后一束光可以停在账房、门房或车棚。家长会、五一和毕业四年后各有回话。"
		}
	]},
	{"name":"鱼和电影票","notes":[
		{
			"id":"shoal","entry":"village","spot":"shoal","where":"小铁桥",
			"by":"陈小满","title":"漏勺捞鱼",
			"voice":["你小时候抓鱼真用这个？","往右挪挪。你看，影子底下又一条。"],
			"find":"从村口往桥右边走，找水里的竹筛。",
			"hands":["鼠标或 WASD 移。按住空格，水静再提。","E 一起托，F 起身。空着手也行。"],
			"when":"north_fish","echo":"筛子里的水先跑了。",
			"script":"play/shoal","qa":"river",
			"later":"见过鱼，纸影戏里会认出它尾巴上的缺口。拍回去的录像带也有相应内容。"
		},
		{
			"id":"pods","entry":"apricot","spot":"shells","where":"十二号院",
			"by":"远然","title":"黄黄，过来",
			"voice":["脚底下咔吧响一声，奶奶就回头。","我们仨谁也别动，看她先冲谁笑。"],
			"find":"进院低头看，墙边铺了一地镰豆。",
			"hands":["WASD 走到豆荚上，空格踩一脚。","E 喊黄黄，F 歇一会儿。"],
			"when":"north_paws","echo":"有人比我先踩响了一脚。",
			"script":"play/shells","qa":"river",
			"later":"脚踩与狗爪的响声可以接成一拍。村里的录像带保留镰豆声。"
		},
		{
			"id":"water","entry":"apricot","spot":"sunshower","where":"院子里的菜地",
			"by":"远然","title":"屋后有座桥",
			"voice":["等我把管子捏扁，背朝太阳站。","你往高处瞧，我小时候天天架这个。"],
			"find":"院里找伸到地头的水管。",
			"hands":["按住空格或左键。鼠标或 WASD 换方向。","三垄地都试试，E 两人一起，F 关水。"],
			"when":"north_water","echo":"泥里有一双新脚印。",
			"script":"play/sunshower","qa":"river",
			"later":"每一垄单独记住，回头能看到湿地。浇出虹后还可能再提到小满的袖口。"
		},
		{
			"id":"tape","entry":"hill","spot":"hill","where":"社庙石阶",
			"by":"陈小满","title":"留三秒给我",
			"voice":["我喊一二三的时候，你别急着关。","我还没想好让不让他们听见。"],
			"find":"在村里按 F 举起机子，去坡顶长凳选片。",
			"hands":["空格录三秒。挑片时左右换，上下切原声。","E 交给班里，F 留给咱俩。"],
			"when":"north_cut","echo":"这一段我俩都看过了。",
			"script":"play/three_seconds","qa":"river",
			"later":"保留第一段和最近补拍的一段，可另选村里的镜头。留下或上交、静音与否改变谁能听到画外音。"
		},
		{
			"id":"ferry","entry":"dorm","spot":"theatre","where":"三〇六",
			"by":"田昊","title":"宿舍今晚有场电影",
			"voice":["不用票。你把那条鱼演好就行。","听见走廊里有人，你看着办。"],
			"find":"熄灯前，走到当银幕的白床单旁。",
			"hands":["WASD 或鼠标游，空格摆尾。E 搭手。","灯照过来时，按住 F 能遮住。C 起身。"],
			"when":"ferry_port","echo":"票根是拿演算纸撕的。",
			"script":"play/ferry","qa":"dorm",
			"later":"送纸船回家或过桥，还有一次遮不遮灯的机会。散场的留念和宿管的反应不同。"
		},
		{
			"id":"byline","entry":"duty","spot":"duty","where":"后黑板",
			"by":"陈小满","title":"猫的理想",
			"voice":["红笔我拿了。蓝的给你。","你想让它叫什么，敢不敢跟我下一盘？"],
			"find":"后黑板有张征文。选「蓝笔归我」。",
			"hands":["点空边或连两点。方向选，空格画。","H 想想，Z 悔棋，F 换先手，X 留白。"],
			"when":"fish_by","echo":"给它留了一格。",
			"script":"chapters/cat_essay","qa":"cat",
			"later":"两个人轮流围格子，赢的人起名。平手就把两个名字连起来。可以留给猫自己签。会带到月考、冷面摊和尾声。"
		}
	]},
	{"name":"散场以前","notes":[
		{
			"id":"plane","entry":"stand","spot":"folding","where":"西看台",
			"by":"陈小满","title":"第一志愿填哪儿",
			"voice":["背面是空的。你先折一道。","别这么使劲儿，飞出去还得找得着。"],
			"find":"还拍子之前，去桌边抽张填错的表。",
			"hands":["A、D 压翼或转弯。空格放飞、抬高，S 压。","E 跟她飞或自己来，F 先收起来。"],
			"when":"flight","echo":"这条折痕一直压到最后一栏。",
			"script":"play/paper_flight","qa":"updraft",
			"later":"起飞前能单独问她的打算。落点、是否并肩以及飞过的航线分别留在错题本和散场的话里。"
		},
		{
			"id":"tap","entry":"walkout","spot":"tapglass","where":"三班后窗",
			"by":"陈小满","title":"你等一下",
			"voice":["你收拾粉笔盒怎么这么快啊。","下回我敲两下，你再走行吗？"],
			"find":"去东楼梯前，在黄号码布旁找玻璃。",
			"hands":["空格或左键，照她的节奏敲两下。","E 跟她来，C 松手。也能直接下楼。"],
			"when":"returned_signal","echo":"隔着玻璃，话得说慢点。",
			"script":"chapters/night_study","qa":"evening",
			"later":"应声后两人多留一会儿。错过回应也能下楼，散场后对那两声有不同的记法。"
		},
		{
			"id":"shot","entry":"camera","spot":"camera","where":"合影台",
			"by":"王杰","title":"再给空台子来一张",
			"voice":["这张校刊要。","等会儿，最左边那个还没走呢。"],
			"find":"去校门口找三脚架上的相机。",
			"hands":["鼠标或 WASD 取景，滚轮推拉。","也能按上下键调远近。空格拍下。"],
			"when":"class_print","echo":"底片边上有个黑点。",
			"script":"chapters/graduation","qa":"route",
			"later":"校门口的真实取景存入同学录。四年后重新经过最后一张桌子时还可看见。"
		},
		{
			"id":"scale","entry":"goodbye","spot":"books","where":"校门口旧书摊",
			"by":"远然","title":"论斤卖",
			"voice":["二百道选择题，卖六毛钱。","我还得看看最后那个圈是谁画的。"],
			"find":"告别之前，先去看看收书的秤。",
			"hands":["左右换本，空格翻开，E 上秤或拿回。","按住 F 可撕姓名。回车结账，C 放下。"],
			"when":"paper_bill","echo":"那几本有多重，后来才知道。",
			"script":"play/scale","qa":"resale",
			"later":"不同书本可分别留或卖。听力题的圈、撕掉的姓名栏、成年时抽屉里的名单会跟着变。"
		},
		{
			"id":"chalk","entry":"blackrag","spot":"blackrag","where":"最后一次值日",
			"by":"李佳","title":"留一行",
			"voice":["主任叫我把墙上跟考试有关的全擦了。","你看这几句，能给我剩一句吗？"],
			"find":"找湿抹布，再去黑板前看那四行。",
			"hands":["左键拖着擦三行。退格撤，R 重来。","E 请小满搭手，剩一行再按 E。"],
			"when":"slate_keep","echo":"身后有粉笔灰落下来。",
			"script":"play/duster","qa":"slate",
			"later":"四行的正反面和窗边回话各不相同。做过北窗的事会多出碗的回忆。"
		}
	]},
	{"name":"一封平信","notes":[
		{
			"id":"rain","entry":"eaves","spot":"eaves","where":"东门口",
			"by":"陈小满","title":"共一把伞",
			"voice":["到收发室，咱俩换手。","他们把仨盆摆出来接水了。听听？"],
			"find":"楼门口，长凳边上靠着把红伞。",
			"hands":["按住 W 走，A D 偏伞。E 让她带路。","雨棚下按 S 停。点盆或按 1 2 3 回四声。"],
			"when":"rain_reply","echo":"她听清了。",
			"script":"play/under_one_roof","qa":"umbrella",
			"later":"路上的偏伞、是否在雨棚停留和回声收进借伞本。在东门答应送站或寄信，七月会走进不同的一天，两个约定都能从下面的纸条试读。"
		},
		{
			"id":"case","entry":"sendoff","spot":"pack_bag","where":"县汽车站",
			"by":"陈小满","title":"第一班车",
			"voice":["你别转身，听我数完。","看看我在车上，还能看你多远。"],
			"find":"行李台上，敞着一只旧帆布箱。",
			"hands":["拖进箱里，右键转。1 至 6 拿，方向键挪。","H 帮一步，F 合装。装满后左右换，E 合箱。"],
			"when":"coach_case","echo":"总算扣上了两边的铜搭扣。",
			"script":"play/case_game","qa":"first_coach",
			"later":"留给小满抱着的物件决定两人聊起哪件家事，四年后也会在信里或县城里再遇到。X 放回原样，直接到车门也能送别。"
		},
		{
			"id":"post","entry":"mailbox","spot":"weigh","where":"邮政代办所",
			"by":"远然","title":"六角邮票",
			"voice":["寄两张相片得花六毛。","要是还想给你看点儿别的呢？"],
			"find":"四点半开箱。代办所的绿秤还空着。",
			"hands":["点纸或按 1 至 3 夹进信，4 至 7 贴票。","点已贴的票可揭下，F 补齐。E 收好。"],
			"when":"coach_letter","echo":"红印蹭到手上了。",
			"script":"play/post_game","qa":"first_coach",
			"later":"夹寄物改变重量和回信的内容，贴上的首枚邮票换来不同的批注。X 放回原样，直接去柜台右手的邮筒可只寄照片。"
		},
		{
			"id":"leaves","entry":"lastdesk","spot":"thumbbook","where":"窗边第三排",
			"by":"陈小满","title":"借你一格",
			"voice":["拆走的那截栏杆，你画上吧。","你家的小人，到哪儿啦？"],
			"find":"桌角压着一叠订在一起的旧车票。",
			"hands":["按住左键画路，或用上下键改高度。","E 接好，挑一处等她。翻到末页按 E 留下。"],
			"when":"rail_story","echo":"七路开到这页，就停一下。",
			"script":"play/thumb_game","qa":"ticket_book",
			"later":"线的高度和停下的地方，让小满讲起妈妈上夜班的不同片段。尾声桌上能再翻一回，空格停住，上下挑页，P 洗印。"
		},
		{
			"id":"again","entry":"lastdesk","spot":"","where":"四年后的教室",
			"by":"王杰","title":"同一个地方",
			"voice":["同学录里空了一页，你再照一张。","洗出来留一张给我看啊。"],
			"find":"先别去碰那张桌子。F 举起相机。",
			"hands":["WASD 走，右键或 R 换年份，E 拍。","左右选给谁，E 确认。F 放下机子。"],
			"when":"recent_frame","echo":"快门响了，教室里还是那么静。",
			"script":"chapters/afterimage","qa":"afterimage",
			"later":"过去与今天可以在同一机位比较。前景和照片归谁会改变后话，成片在散场能翻看或洗出来。"
		}
	]},
	{"name":"等散会","notes":[
		{
			"id":"mittens","entry":"gatehouse","spot":"porter_pegs","where":"暖气上面",
			"by":"陈小满","title":"怎么多了一只",
			"voice":["那几个班刚才都来找过。","有一只，我知道是谁的。"],
			"find":"冲窗户走，找一根晾手套的绳。",
			"hands":["左右挑，E 拿，F 翻看掌心的白线。","空格请她搭手。X 放回，再按先走开。"],
			"when":"porter_spare","echo":"绳子上只剩下一排木夹子。",
			"script":"play/spare_mitten","qa":"waiting",
			"later":"认齐三副，剩下的给小满捂杯子或挂到门上，散会和旧菜站各有一句。配好的留着。"
		},
		{
			"id":"hank","entry":"gatehouse","spot":"porter_yarn","where":"两把椅子",
			"by":"门房师傅","title":"谁的胳膊长",
			"voice":["胳膊可别往一处合啊。","散会了分你们一截。"],
			"find":"挂历下面，两把背靠背的椅子。",
			"hands":["按住 E 或拖着鼠标绕圈，A / D 挑线。","F 一起缠，X 搁下，随时能续。"],
			"when":"porter_thread","echo":"手上还粘着点儿红绒毛。",
			"script":"play/knitting","qa":"waiting",
			"later":"把余线拴在手套上或交给小满接续短笔，雪地里和周一早读的动作会不同。"
		}
	]},
	{"name":"二楼半","notes":[
		{
			"id":"frozen","entry":"halfstorey","spot":"loft_pear","where":"三楼窗根",
			"by":"陈小满","title":"最黑的那个",
			"voice":["你看它长得不好，","我姥姥都舍不得头一个吃。"],
			"find":"三〇二还没搬空。窗台上有三只。",
			"hands":["按 1、2、3 或点梨，划过裂纹，空格也行。","F 一起剥。X 放回盆里，待会儿还吃这个。"],
			"when":"loft_ate","echo":"这回两个人都咬到了核。",
			"script":"play/thaw","qa":"loft",
			"later":"有片叶子的、最黑的、磕过的，各有一句答话。出门前看一眼小满的手。"
		},
		{
			"id":"iron","entry":"halfstorey","spot":"loft_spoon","where":"三楼扶手",
			"by":"陈小满","title":"姥姥来接我",
			"voice":["走得越慢，她给我开的门就越早。","三楼到一楼，数数有几根。"],
			"find":"从床尾出门，低头看楼梯扶手。",
			"hands":["E 拿勺。贴着栏杆走，C 慢下来。","F 暂时收起。B 选铝勺，按 R 听。"],
			"when":"loft_rhythm","echo":"在二楼半停了一小会儿。",
			"script":"audio/banister","qa":"loft",
			"later":"只记最近七十二下。上下楼的音序相反，B、回忆页和跑上楼取砖的路上能再听见。"
		},
		{
			"id":"little","entry":"halfstorey","spot":"loft_book","where":"转角的小课桌",
			"by":"远然","title":"借一天",
			"voice":["我借来上册。她借来下册。","当间那一本，我俩得自己补。"],
			"find":"下半层楼，抽屉刚好装在窗户下面。",
			"hands":["纸片拖到右边。1、2 落笔，E 翻页。","↑ 往回翻，X 先合上。封底按 E 带走。"],
			"when":"loft_page","echo":"小满在扉页写了一个日期。",
			"script":"play/borrow","qa":"loft",
			"later":"三个位置都能改。收进书包后能从 B 重读。看毕业时远然怎么问下册的事，末班车上还有两行。"
		}
	]},
	{"name":"搭一炉","notes":[
		{
			"id":"hotiron","entry":"moonoven","spot":"batch_turn","where":"月饼铺后墙",
			"by":"陈小满","title":"留一盘软的",
			"voice":["我跟我爸都爱吃糊边。","我妈嫌硬。那一盘，能不能早一点儿拉出来？"],
			"find":"进了铺子，直走到亮着两根红管的炉子跟前。",
			"hands":["按住空格才走火。上下选盘，左拉右推，R 转盘。","E 出炉，F 让小满看着。按 X 离开会停火。"],
			"when":"batch_gold","echo":"她把一块留到第二天。",
			"script":"play/two_tins","qa":"baking",
			"later":"烤深烤浅，家里人各有吃法。两盘彼此独立，出炉的颜色会留在回忆册里。"
		},
		{
			"id":"bowtie","entry":"moonoven","spot":"batch_wrapping","where":"东边案板",
			"by":"陈小满","title":"拴在底下",
			"voice":["那年出去四十多斤。","最后这一包，谁也没拆，又给人拎回来了。"],
			"find":"案板在烤炉右手边。找盘起来的红线。",
			"hands":["方向键或鼠标把对边包起来，绕两圈线。","F 帮忙，绕完 F 翻面。E 系紧。X 松手。"],
			"when":"batch_knot","echo":"后来谁第一个发现了它？",
			"script":"play/red_twine","qa":"baking",
			"later":"藏在底下，或把蝴蝶结留在封面。跟姑父说写谁的名字，到了元旦再找她的东西。"
		},
		{
			"id":"walnut","entry":"moonoven","spot":"batch_crumb","where":"铺子门外",
			"by":"远然","title":"最后一颗核桃仁",
			"voice":["这块是刚才那一炉的。","用纸隔着，烫。"],
			"find":"出门朝左走两步，热水壶旁边有张油纸。",
			"hands":["按住空格或鼠标掰。偏向左边，递给她。","偏向右边，留给我。向下，还搁在纸上。"],
			"when":"batch_piece","echo":"上车的时候，手里还捏着那张纸。",
			"script":"play/one_kernel","qa":"baking",
			"later":"掰开月饼，糖丝断开的时候看是谁接到了那颗仁。还留在纸上，就能跟着三个人的名字一起上车。"
		}
	]}
]

const FAMILY=[
	{"name":"除夕回家","notes":[
		{
			"id":"couplet","entry":"northyard","spot":"yard_gate","where":"院门",
			"by":"爷爷","title":"歪没歪",
			"voice":["你往后站站，帮我瞅瞅。","嗨，问你纸呢，谁问你门框了。"],
			"find":"找门边的锅和一把磨秃了的竹刷。",
			"hands":["空格蘸糨糊，再按住刷。左右挑横批。","E 按实。够不着就按 F，请奶奶来。"],
			"when":"yard_word","echo":"夏天门楣上还剩下几个字。",
			"script":"play/winter_hands","qa":"snowcheck",
			"later":"挑出的横批留在院门上，一直带到第二年暑假。"
		},
		{
			"id":"snowcap","entry":"northyard","spot":"yard_man","where":"石板边",
			"by":"妹妹","title":"帽子借一宿",
			"voice":["你把底下那个滚大一点。","得比我高，我要抬头跟它说话。"],
			"find":"出堂屋看看院子里的两团雪。",
			"hands":["按住空格滚，也能按 F 喊妹妹帮忙。","左右挑帽子，E 给它戴好。"],
			"when":"yard_hat","echo":"它要戴着过个年。",
			"script":"play/winter_hands","qa":"snowcheck",
			"later":"选水桶或妹妹的针织帽，守岁和重看窗花时有人惦记。"
		},
		{
			"id":"throw","entry":"northyard","spot":"yard_play","where":"东墙根",
			"by":"妹妹","title":"看这边",
			"voice":["刚才的不算，你在低头系鞋。","等你系上了，我就扔。"],
			"find":"跟着妹妹的声音，找东边的雪堆。",
			"hands":["点帽子，或左右瞄准、空格扔。","她扔回来时点两侧躲，F 喊停。"],
			"when":"yard_hits","echo":"她说我那颗里头有草。",
			"script":"play/snow_fight","qa":"snowcheck",
			"later":"扔、等、换边躲。两人各沾了多少雪都能记下来，提早喊停也能回院里。"
		},
		{
			"id":"tower","entry":"northyard","spot":"yard_coal","where":"靠院墙",
			"by":"父亲","title":"搭旺火",
			"voice":["给我挑块带尖儿的。","你看还少哪儿，往我手心里比划。"],
			"find":"蹲到旺火底下，伸手够一块。",
			"hands":["移到正中时点一下，或敲空格。","F 搭把手，E 轻轻松手。"],
			"when":"yard_rows","echo":"最上头那一块有个尖儿。",
			"script":"play/winter_hands","qa":"snowcheck",
			"later":"每层煤都能接着摆。中途回屋时会听到爸爸替你收尾。"
		},
		{
			"id":"scoop","entry":"yardmeal","spot":"yard_stew","where":"西窗",
			"by":"奶奶","title":"往锅底下舀",
			"voice":["你姑要白菜。他爹要土豆。","你舀你的，我等锅底那一勺。"],
			"find":"天黑再出来，看西窗下的锅。",
			"hands":["点一下选菜，或左右挑、E 下勺。","再按 E 盛进碗里。F 请奶奶来。"],
			"when":"yard_bowls","echo":"土豆比豆腐更往下沉。",
			"script":"play/winter_hands","qa":"snowcheck",
			"later":"三只碗分别留着你从锅里舀的东西，中途离开还能接着盛。"
		},
		{
			"id":"halfmoon","entry":"yardmeal","spot":"yard_shadow","where":"门洞下",
			"by":"爷爷","title":"半个灯笼",
			"voice":["你把两条胳膊都搭上来。","我背你走到亮的地方就放下。"],
			"find":"夜里走到门口，抬头看挂灯的地方。",
			"hands":["对着灯笼按 E。","稍等一等，让爷爷挪一下帽子。"],
			"when":"yard_shadow","echo":"这回看全了。",
			"script":"chapters/snow_day","qa":"snowcheck",
			"later":"还原从爷爷背上看年夜的视线。上后山时，父亲也会记起那盏灯。"
		}
	]},
	{"name":"菜地那头","notes":[
		{
			"id":"cuke","entry":"apricot","spot":"patch_vine","where":"黄瓜架",
			"by":"远然","title":"想挑一根带刺的",
			"voice":["蹲下来看，贴着墙还有一根。","弯成这样，带回去准挂车把上。"],
			"find":"院里沿着牵牛花往河边走。进小门向左。",
			"hands":["左右挑一根。轻点摸摸刺。","来回搓着摘，也能按住 E。"],
			"when":"patch_curl","echo":"有一根长得特别像车把。",
			"script":"play/pick","qa":"garden",
			"later":"三根里挑一根放进柳条篮。摘下的那根会从架上消失。"
		},
		{
			"id":"tomato","entry":"apricot","spot":"patch_tomatoes","where":"西红柿架",
			"by":"陈小满","title":"手心里熟的",
			"voice":["你在这儿帮我把叶子拨开。","哎，红的底下还压着个绿的。"],
			"find":"牵牛花底下过小门，找中间那垄。",
			"hands":["轻点拨开叶子，往下拉。","也能左右换果子，按住 E 摘。"],
			"when":"patch_red","echo":"小满说我得先去洗手。",
			"script":"play/pick","qa":"garden",
			"later":"摘哪一个，篮里的颜色也跟着变。再翻篮底，小满会想起拿什么包它。"
		},
		{
			"id":"cabbage","entry":"apricot","spot":"patch_cabbage","where":"菜畦",
			"by":"奶奶","title":"听谁的肚子响",
			"voice":["挑个实心的。别净挑大的。","拿手背试试，你就知道了。"],
			"find":"到小菜园，转身找挨着篱笆的卷心菜。",
			"hands":["点一下听声，再往上提。","方向键换一棵。E 轻敲，按住摘。"],
			"when":"patch_leaf","echo":"我俩合起来拿了一路。",
			"script":"play/pick","qa":"garden",
			"later":"能听见三种敲击声。逐个试过，小满会拿另一件东西试那几声。"
		},
		{
			"id":"cans","entry":"apricot","spot":"patch_tins","where":"地头",
			"by":"陈小满","title":"罐头盒里听见的",
			"voice":["你要喊我，使劲儿敲两下。","我在河这边等着。"],
			"find":"从院里穿过小门，看篱笆上的两个罐头。",
			"hands":["往右拖或按住 → 抻紧线。E 敲几声。","回车听回话。选好记号还可以回小桥。"],
			"when":"patch_note","echo":"那两股线原来是一块手绢。",
			"script":"play/peach_line","qa":"receivers",
			"later":"敲的次数、交地址或约着系线都会留下来。选了线，还可以去桥上把结打好。"
		},
		{
			"id":"seedface","entry":"homebus","spot":"husk_seeds","where":"奶奶家",
			"by":"陈小满","title":"这里留给我画",
			"voice":["你按着点边，别让纸动。","铅笔横着蹭两下，看看像谁。"],
			"find":"赶车前回一趟院子，向炉子边的小桌低头。",
			"hands":["拖动，或按住 E 再按方向键。Z 撤一笔。","F 看拓印。E 给她，X 改一改。"],
			"when":"husk_to","echo":"手上粘了一圈铅笔灰。",
			"script":"play/seed_face","qa":"sundown",
			"later":"每一粒瓜子的位置都会留下来。选了画夹或相框，窗台、尾声和相片背面的字会跟着变。"
		},
		{
			"id":"latch","entry":"homebus","spot":"homebus","where":"第二排",
			"by":"陈小满","title":"你坐里头",
			"voice":["刚才站在院门口，望见这儿了没？","现在你从这头往那头看看。"],
			"find":"想动身再过桥。黄字的中巴回县城。",
			"hands":["向左拖或按住 E 推窗，F 两个人推。","X 隔窗挥手。多看一会儿也行。"],
			"when":"husk_wave","echo":"她一直站在那儿。",
			"script":"play/second_row","qa":"sundown",
			"later":"车走以后，视线从站牌和树叶后转出来。到了毕业送车那天，还能记起这扇窗。"
		}
	]},
	{"name":"逛完再走","notes":[
		{
			"id":"bowl","entry":"longstreet","spot":"town_bowl","where":"豆腐坊",
			"by":"陈小满","title":"一滴，两滴",
			"voice":["我敲，你端着。","别洒到袖子上，一会儿粘住了。"],
			"find":"镇上找冒白气的铺面，门里摆着青花碗。",
			"hands":["挪鼠标或按 A、D，让碗接住。","F 和她一起端，X 先走开。"],
			"when":"town_music","echo":"最后一声从对门回过来。",
			"script":"play/shops","qa":"town",
			"later":"接住、洒在袖口、交给两个人端会分别记下。先去过诊所还能听出是谁在回话。"
		},
		{
			"id":"woodcut","entry":"longstreet","spot":"town_mould","where":"月饼铺",
			"by":"婶子","title":"拿倒了",
			"voice":["正着敲，反着看。","哟，你那一个还没烤就叫人咬了？"],
			"find":"长街中间找案板上带把的木模。",
			"hands":["左右挑花，F 转一下，E 压下去。","空格敲，E 轮到小满。Z 可以换花。"],
			"when":"town_cake","echo":"包上红纸就不知道是谁的了。",
			"script":"play/shops","qa":"town",
			"later":"选花样、调朝向，两人轮着磕模。赶车和多年以后，自己做的月饼还有下文。"
		},
		{
			"id":"pin","entry":"longstreet","spot":"town_cactus","where":"小诊所",
			"by":"陈小满","title":"第三朵有别针",
			"voice":["我妈来的那天，我在写大字。","一竖写到底，写到桌子上了。"],
			"find":"先进小院。别急着进屋，先数数仙人掌。",
			"hands":["E 弯腰看那朵花。","你可以隔院喊她，也可以替她别好。"],
			"when":"town_reply","echo":"我记得那朵花的颜色。",
			"script":"chapters/town_day","qa":"town",
			"later":"老大夫、豆腐坊和陈小满小时候等妈妈的这间院子连在一起。你怎么叫她会带到毕业。"
		},
		{
			"id":"tassel","entry":"longstreet","spot":"town_flags","where":"锦旗底下",
			"by":"陈小满","title":"星期三休息",
			"voice":["最低的那面，金穗子叫我编成麻花了。","你蹲下来，认得出我妈吗？"],
			"find":"进诊所，绕到长凳后面，蹲到红锦旗下。",
			"hands":["左右敲凳腿，听鞋底，一轻一重。","E 喊声妈，F 藏好。X 先站起来。"],
			"when":"town_steps","echo":"两个人分了一双胶靴。",
			"script":"play/pennants","qa":"flags",
			"later":"从小满小时候的视角等三个人进来。喊错了也有人答应。回到这天选踩砖或跳水，老家门口和毕业那场雨还记得。"
		},
		{
			"id":"soap","entry":"longstreet","spot":"longstreet","where":"三轮车",
			"by":"陈小满","title":"借一阵风",
			"voice":["我拿下头这个，绿的。","举到车篷外头，自己就能吹起来。"],
			"find":"逛完街再到车边，跟姑父说往回走。",
			"hands":["按住 E 或左键，往两边挪，试试风。","F 递一个给小满，X 先到桥那头。"],
			"when":"town_breeze","echo":"黄黄等在了桥那头。",
			"script":"play/slipstream","qa":"tailboard",
			"later":"自己举着，递一只给小满，或只坐车。回到村里看桥，返校后她还会借那两个圈。"
		},
		{
			"id":"parcel","entry":"homebus","spot":"husk_bench","where":"班车前的长凳",
			"by":"陈小满","title":"还落下什么了",
			"voice":["你慢慢讲。","车门一响，我就跑过去占两个座。"],
			"find":"从河这边过桥，往右看，站牌下头有张凳子。",
			"hands":["左右挑行李，空格转，E 再去一趟，X 放回。","摸红提篮、找三轮或取外套，都回到桥头。"],
			"when":"husk_stories","echo":"她还在等我讲下一件。",
			"script":"play/pick_luggage","qa":"parcels",
			"later":"可以回过会、镇上、后山。原路折回来，已完成的事和一半的游戏仍在这趟里。三件行李都拿起来过，她会问远然再借根小拇指。"
		}
	]},
	{"name":"桥下与坡上","notes":[
		{
			"id":"balance","entry":"oldfair","spot":"fair_pole","where":"桥洞里",
			"by":"奶奶","title":"一根扁担挑两头",
			"voice":["罐头重，你给柱叔往里挪挪。","他要是朝你比划，你就仔细看着。"],
			"find":"从石头中间往桥洞里走，看右边的扁担。",
			"hands":["左右挪绳，上下换一头。也能直接拖。","E 松手。F 分两趟。X 先搁回去。"],
			"when":"fair_load","echo":"比了个二，到底是啥意思？",
			"script":"play/sun_basket","qa":"fair",
			"later":"两个位置都能挂平。还可以分两趟挑。到了镇上和旧教室，各有人记得柱叔打的手势。"
		},
		{
			"id":"glints","entry":"oldfair","spot":"fair_light","where":"山门里",
			"by":"妹妹","title":"脚挪一下",
			"voice":["哥哥，你踩着我的太阳了。","你这么使劲跺，踩碎了怎么办？"],
			"find":"过山门往右转。铁盒盖在树根底下。",
			"hands":["方向键或鼠标挪动，E 或点一下接光。","F 先收下，空着手按 F 让妹妹来。"],
			"when":"fair_keep","echo":"指头缝里，也有亮光。",
			"script":"play/sun_basket","qa":"fair",
			"later":"接一到三粒，把光捎给妹妹，或留在树下。分别在回程车上、豆腐坊里接到下一句。"
		},
		{
			"id":"marble","entry":"backhill","spot":"field_furrow","where":"后山",
			"by":"妹妹","title":"这垄归我",
			"voice":["你往远了刨，别刨着我。","这儿我记着，去年埋了个东西。"],
			"find":"在三轮旁边顺着土豆秧往下看。",
			"hands":["左键划过土堆。也能用方向键挑、E 翻。","F 歇会儿，待会儿还能接着刨。"],
			"when":"field_loam","echo":"手在裤缝两边蹭都蹭不干净。",
			"script":"play/field_play","qa":"hilltop",
			"later":"十二处能动手翻。找到玻璃球后回到桥边，还有人替你捡了一回。"
		},
		{
			"id":"split","entry":"backhill","spot":"field_coals","where":"灰堆",
			"by":"父亲","title":"大的给谁",
			"voice":["烫了换只手呀，倒两下。","拿这半张纸给你妹包一个。"],
			"find":"地头有烟，顺着烟走到火堆边。",
			"hands":["看热气翻面，F 能让爸爸接手。","按住空格掰开，或连按 E。"],
			"when":"field_half","echo":"指头尖上还是黑的。",
			"script":"play/field_play","qa":"hilltop",
			"later":"给爸爸尝第一口，或给妹妹包起来。后面有人记得那口土豆。"
		},
		{
			"id":"petals","entry":"backhill","spot":"field_fruit","where":"石墙外",
			"by":"父亲","title":"底下连着",
			"voice":["先洗洗手，再给你一个。","别管我。你看脚底下，苔滑。"],
			"find":"沿地头两棵杨树间的小路上山，过两道弯。",
			"hands":["按住左键往下拖，或 E 剥。左右换一片。","F 让爸爸帮忙。X 先收手，回来接着剥。"],
			"when":"field_name","echo":"树后头有人答应了一声。",
			"script":"play/petals","qa":"petals",
			"later":"皮儿留在橘子底下，开成八瓣花。树的一边是爸爸，另一边可以换种叫法。回到桥上，小满也有一句悄悄话。"
		},
		{
			"id":"ninety","entry":"apricot","spot":"grove_cup","via":"grove_latch","where":"蓝棚后头",
			"by":"陈小满","title":"九十九",
			"voice":["那棵最小的。","树底下还摆着一只搪瓷缸。"],
			"find":"穿过院后的铁门上坡，蓝棚尽头有棵矮树。",
			"hands":["拖缸子，或左右挪。F 对准，空格去浇树。","可以坐着听一会儿。X 把缸子留在这儿。"],
			"when":"grove_water","echo":"这回我也等住了。",
			"script":"play/waiting_water","qa":"cup",
			"later":"接一滴就能浇。坐到小满讲完，再去镇上听八岁那年豆腐坊的布兜滴水。"
		}
	]},
	{"name":"院里院外","notes":[
		{
			"id":"airholes","entry":"apricot","spot":"tile_bowl","where":"灶台",
			"by":"奶奶","title":"半碗蒸一碗",
			"voice":["饭桌底下还有个小板凳。","把你妹妹也叫过来。"],
			"find":"过院门往右，掀帘进北屋。灶台在右手边。",
			"hands":["拖着筷子转，按住 E 慢打，方向键快打。","F 帮着盖锅。左右挑第一勺，E 舀。"],
			"when":"tile_first","echo":"醋搁在碗边儿，往孔里钻。",
			"script":"play/custard","qa":"blue",
			"later":"快打多孔，慢打光滑。第一勺给小满吃碗边或中间，送行时她讲妈妈的做法。留给妹妹，几年后她把小勺递回来。"
		},
		{
			"id":"change","entry":"apricot","spot":"tile_crock","where":"西间",
			"by":"陈小满","title":"水底两扇窗",
			"voice":["我把眉毛抬起来，它还在底下。","这回我闭上眼，你替我吹。"],
			"find":"从珠帘进门拐到左边。草帽下面有两口缸。",
			"hands":["方向键或鼠标找一枚钢镚儿，按住 E 吹。","也能按住左键，F 一起吹，X 起身。"],
			"when":"tile_coin","echo":"刚吹散，两扇窗户又合上了。",
			"script":"play/custard","qa":"blue",
			"later":"缸底有六枚钱。黄色牵出兄妹的小算盘，白色牵出父亲欠下的一趟车。豆腐作坊还有一口黑缸。"
		},
		{
			"id":"summerair","entry":"apricot","spot":"tile_fan","where":"挂历旁边",
			"by":"陈小满","title":"等它转过来",
			"voice":["咱俩一人站一边儿。","你听，我唱的是不是比刚才抖？"],
			"find":"掀开北屋的帘子，往挂历左边找。",
			"hands":["对准电扇，按 E 换挡，再按一次开大。","第三次关上，听听它停在谁跟前。"],
			"when":"tile_speed","echo":"奶奶用手绢挡着，以为我俩怕凉。",
			"script":"world/blue_room","qa":"blue",
			"later":"两档风力和关机都有各自的声音、惯性和对话。让电扇开着，再去看桌上粘了籽的报纸。"
		},
		{
			"id":"shirt","entry":"apricot","spot":"grove_coat","via":"grove_latch","where":"门外第一棵",
			"by":"陈小满","title":"校服借我一下",
			"voice":["你先看看领子上的线。","别把人家的名字也拆了。"],
			"find":"从后院两架豆角中间开铁门。左手有件校服。",
			"hands":["左右挪下摆。空格摇一下，F 请她带着。","X 放回枝杈。没兜住的，咱俩再到草里捡。"],
			"when":"grove_share","echo":"最后一个让鸟啄走了一口。",
			"script":"play/catch_apricots","qa":"apricots",
			"later":"接到哪一颗都记着。给妹妹留个记号或跟小满尝一半，客车旁有人等着把筐捎给远万平。下午没兜完，赶车前还能来。"
		},
		{
			"id":"rollhome","entry":"apricot","spot":"grove_slab","via":"grove_latch","where":"杏树下的石台",
			"by":"远然","title":"一人三下",
			"voice":["我妹说，谁赢了归谁。","小满说，都回来了才算。"],
			"find":"后院穿过铁门，第二棵杏树下有块平石头。",
			"hands":["指落点，或左右瞄、上下调力气。空格弹。","F 请她帮瞄，R 悔一步。X 留到下回。"],
			"when":"grove_game","echo":"房子旁边，她还画了个放车的地方。",
			"script":"play/apricot_stones","qa":"stones",
			"later":"蓝红两颗各弹三回，绕过瓶盖进院子。回程看两颗杏核最后停在哪儿。J 翻相册，可以重看头一盘。"
		},
		{
			"id":"coldtube","entry":"apricot","spot":"tile_elbow","where":"北屋炉子上头",
			"by":"远然","title":"一小圈天",
			"voice":["给我留截直的。","拐弯的看不见。"],
			"find":"过门帘往右。锅盖再往上，那根炉筒子。",
			"hands":["移动鼠标或方向键。F 放低，空格敲一敲。","Tab 换个方向。E 记下来，X 放下。"],
			"when":"pipe_kept","echo":"从前看得见的，装得进一个小圆圈。",
			"script":"play/cold_pipe","qa":"spring",
			"later":"把筒口对准谁，爸爸就跟你聊谁。回程在棚里能听小满敲回去。也能不出声，只把这一眼留着。"
		}
	]},
	{"name":"借来的夜里","notes":[
		{
			"id":"cards","entry":"homebus","via":"shade_deck","spot":"shade_cards","where":"东墙的躺椅",
			"by":"陈小满","title":"大王点灯",
			"voice":["你要是抽着了，就给我扇到一点。","我妈一点才回来。"],
			"find":"赶车前，进院门左转找躺椅。天黑去桌边。",
			"hands":["点牌，或左右选、E 抽。留灯笼的守夜。","X 压牌，回来续。F 两人一起守。"],
			"when":"husk_guard","echo":"头一班岗算是有人了。",
			"script":"play/card_pairs","qa":"july_watch",
			"later":"灯笼可以来回跑两趟。牌压在碟子底下，推门回到下午也能续局。先打牌再往竹床那头走，她记得该谁先守夜。"
		},
		{
			"id":"daybreak","entry":"homebus","via":"shade_deck","spot":"shade_cot","where":"靠墙的凉床",
			"by":"远然","title":"向日葵几时转头",
			"voice":["要是咱俩错过了这趟车呢？","她先把灯编出来了。"],
			"find":"进院门左拐，先找躺椅。天黑，沿墙走到竹床。",
			"hands":["左右换镜头，按住空格扇风，E 拍三秒。","R 重拍，F 打盹。推开院门就又是下午。"],
			"when":"husk_watch","echo":"收表的时候才五点十七。",
			"script":"play/keep_watch","qa":"july_watch",
			"later":"花、月亮、灯下的小满，或是睡得什么都没看见。多出来的三秒留在自己本子里。送行时可能想起手背上的错字，也可能是两节电池。"
		},
		{
			"id":"ripples","entry":"dorm","spot":"jar_light","where":"三〇六的镜子下面",
			"by":"田昊","title":"抬头，别把水洒了",
			"voice":["那年我睡上铺，离天近。","我睡不着，就拿手电往上照。"],
			"find":"寝室里放脸盆的桌上。没有罐头瓶也能借。",
			"hands":["鼠标、方向或 Tab 挪动，空格晃水。","E 停住。F 一起照，X 放下。"],
			"when":"jar_seen","echo":"瓶底有一截儿天花板。",
			"script":"play/jar_light","qa":"waves",
			"later":"晾衣绳、末班车和鲸各藏着一段夜话。能回头照。毕业时小满问起最后留下的那一处。"
		}
	]},
	{"name":"对街的门洞","notes":[
		{
			"id":"houses","entry":"longstreet","spot":"south_chalk","where":"宿舍后院",
			"by":"陈小满","title":"分我半间",
			"voice":["那排车库以前是不是个馍房？","先不跟你说了。我要那间有窗户的。"],
			"find":"穿过粮站门洞，转身找地上的粉笔格。",
			"hands":["点格子扔瓦片，A 左、D 右，空格两脚。","R 重扔，F 一起跳。X 先歇，回来接着跳。"],
			"when":"town_hop","echo":"两个人挤在一朵蓝花下面。",
			"script":"play/chalk_houses","qa":"flour",
			"later":"瓦片占住哪一格，过那一排就得绕开。回去的车上按门牌喊人，院门槛前还记得哪只脚先迈出去。"
		},
		{
			"id":"hoist","entry":"longstreet","spot":"south_basket","where":"槐树下",
			"by":"远然","title":"送馍上楼",
			"voice":["一篮馍里头，只有一个捏了耳朵。","二楼三楼都伸出手来。"],
			"find":"从馍房一直穿到后院，看谁家放了根绳。",
			"hands":["按住上下拉放，窗边停稳。也能按 2 或 3。","R 先拉回来，X 离开。按 F 一起拉。"],
			"when":"town_delivery","echo":"一包红糖，一个石榴针插。",
			"script":"play/rope_basket","qa":"flour",
			"later":"先到的窗口拿走面兔子。一趟也能走，回来只送剩下的。两家都收到了，才听小满说姥姥家的楼梯。是跑下去买，还是陪她在窗边等，会跟到送别那天。"
		},
		{
			"id":"wake","entry":"longstreet","spot":"town_alarm","where":"豆腐坊里头",
			"by":"陈小满","title":"全街头一个",
			"voice":["你贴近了听。","它比我妈起得还早。"],
			"find":"青花碗往里，压木板的地方，立着只红闹钟。",
			"hands":["E 靠近。你现在八岁，个子矮一截。","N 看前后两屋。推门外的车，回到白天。"],
			"when":"bean_call","echo":"那辆车后座上有半截红毯子。",
			"script":"chapters/first_milk","qa":"dawn",
			"later":"小时候喊妈妈，或学着王姨叫一声秋兰。听听谁答应。白天回到门口，远然也试了一回。"
		},
		{
			"id":"curd","entry":"beanmorning","spot":"bean_basin","where":"小满的搪瓷盆",
			"by":"王姨","title":"给谁挑的",
			"voice":["第一张都留给她？","这么半天，你还没吃着呢。"],
			"find":"穿过里屋，窗下矮桌有个磕了瓷的盆。",
			"hands":["左右挪筷子，按住空格，或鼠标往上提。","F 帮忙，X 先搁下。重新挑能叠起来。"],
			"when":"bean_share","echo":"过来的时候，得把两只碗端平了。",
			"script":"play/milk_skin","qa":"dawn",
			"later":"挑中间、靠边或放回去重挑，小满讲的会不一样。自己吃掉，或给妈妈搭在碗沿上。门外的那一口会变。"
		},
		{
			"id":"sill","entry":"beanmorning","spot":"bean_songbook","where":"糊着旧报纸的窗",
			"by":"陈小满","title":"最高那一声",
			"voice":["你别告诉她我说过。","就那个，怎么也吹不上去。"],
			"find":"窗户底下五片叶子，对面有一扇窗先亮了。",
			"hands":["1 到 5 吹，↑ 听，E 等她回。F 跟王姨学。","R 重来，X 先收起来，下回还能接着吹。"],
			"when":"bean_song","echo":"桥那边照着我的长短答了一遍。",
			"script":"play/five_leaves","qa":"dawn",
			"later":"一到七声，记下你换气的地方。到家属院和送别那天还能听见。回忆册的四点半那页按 Z 听小满、X 听妈妈。"
		}
	]},
	{"name":"院墙两边","notes":[
		{
			"id":"handmill","entry":"apricot","via":"wrong_address","spot":"mill_press","where":"隔壁的面案",
			"by":"陈小满","title":"等我喊三",
			"voice":["奶奶叫你摇两下，你就蹲桌子底下去了。","搭着我袖子，别松。"],
			"find":"从奶奶家出来，巷子对过敲红铁门。往前是面案。",
			"hands":["D 顺摇，A 回转。面垂下来按空格接。","F 搭把手。X 先停，竿上的面留着。"],
			"when":"mill_share","echo":"还有个数，怎么也数不出来。",
			"script":"play/kitchen_yard","qa":"noodles",
			"later":"哪家晾好了，竹竿上看得见。把短面头留给妹妹，或者和小满数三下。回屋蒸鸡蛋、临走时和四年后都有机会想起这事。"
		},
		{
			"id":"comma","entry":"apricot","via":"wrong_address","spot":"mill_pool","where":"井边的搪瓷盆",
			"by":"远然","title":"倒着游的逗号",
			"voice":["我拿勺子给她指。","她说你倒是别搅和呀。"],
			"find":"巷子对面敲开红铁门，往左手边辘轳底下找。",
			"hands":["鼠标或方向键移勺。靠近水纹，停一小会儿。","空格喊人，F 让小满帮忙。X 把勺子放回去。"],
			"when":"mill_seen","echo":"我给她们挡着一点儿太阳。",
			"script":"play/kitchen_yard","qa":"noodles",
			"later":"勺子挪得快，小虾会弹开。手腕搁在谁手上，或是谁抽开蓝线头，过门槛或送别的时候就知道了。"
		},
		{
			"id":"warmegg","entry":"apricot","via":"patch_crate","spot":"patch_stable","where":"黄黄的窝",
			"by":"远然","title":"马圈里没有马",
			"voice":["掀开被角，摸摸。","你手心热还是它热？"],
			"find":"院里绕过面口袋，狗窝看两回。被子是蓝底的。",
			"hands":["空格撒米。等它吃了，E 捡蛋。","方向键对光。E 去找白白，左右挑个地方。"],
			"when":"patch_warm","echo":"那天早饭我吃的鸡蛋羹。",
			"script":"play/little_sun","qa":"stable",
			"later":"可以慢慢喂。看看泥点儿再把蛋放在小红花或爪子边。退出留折角。晚点去灶台、磨坊和小满聊。"
		}
	]},
	{"name":"第三锅","notes":[
		{
			"id":"ember","entry":"yardmeal","spot":"yard_spark","where":"雪垛上的漱口缸",
			"by":"妹妹","title":"一人画一笔",
			"voice":["你把胳膊往那边让让。","我好从这头儿接。"],
			"find":"夜里到东墙边。红帽子底下的雪还在。",
			"hands":["拖着画一笔，或按住空格用方向键。","F 先给妹妹。R 重新画，E 留下。"],
			"when":"yard_glow","echo":"闭着眼睛还看得见。",
			"script":"play/light_writing","qa":"embers",
			"later":"谁起笔会改变夏天窗前那几句话。回忆本上能照着两个人的笔迹再走一遍。"
		},
		{
			"id":"eight","entry":"midnight","spot":"feast_treat","where":"圆桌上的八格糖盘",
			"by":"妹妹","title":"哪一块是你的",
			"voice":["我先把堆在上面的找了一遍。","给咱姑留的，你可别又吃了。"],
			"find":"进了堂屋往左边看，跟着圆桌绕到电视跟前。",
			"hands":["左右转，E 拿。按 1、2、3 选吃糖的人。","按住空格看糖纸。X 放下，过会儿再分。"],
			"when":"feast_tin","echo":"从纸里往外看，旺火也冻住了。",
			"script":"play/night_table","qa":"third_pot",
			"later":"八样果子各有三种话。桌上八格慢慢空出三格。谁拿了糖纸，睡下以后、夏天去镇上的路上还能说起。"
		},
		{
			"id":"steel","entry":"midnight","spot":"feast_bowl","where":"案头的青花盘",
			"by":"奶奶","title":"沉的那只",
			"voice":["谁包的谁也认不出。","你听一听。"],
			"find":"推门进来，右手边一双筷子，八个饺子。",
			"hands":["点饺子试分量。也能左右挑，空格夹。","F 请妹妹帮找。X 放下，下回照着记号接。"],
			"when":"feast_luck","echo":"屋里黑了，枕头底下响了一下。",
			"script":"play/night_table","qa":"third_pot",
			"later":"把五毛钱悄悄塞给妹妹，或给爷爷一份压岁钱。再出门、挤在炕上睡觉，或夏天去隔壁串门都能碰到后话。"
		}
	]},
	{"name":"躲鹅那条巷","notes":[
		{
			"id":"ducklings","entry":"longstreet","spot":"town_sandal","where":"诊所的长凳",
			"by":"远然","title":"三双小脚",
			"voice":["有一年我奶奶抱着我四处借钱。","我就记得有只鹅。"],
			"find":"诊所进里屋。左手边长凳下有只小绿鞋。",
			"hands":["找床单后的小路，或把菜叶扔进槽里。","停一停也行。过了这儿就是小溪。"],
			"when":"creek_way","echo":"床单上有个新补丁。",
			"script":"world/water_lane","qa":"creek",
			"later":"四种走法都到水边。回到诊所，小满会留意右脚、手心或肩膀。后山找鞋的时候能对上另一半。"
		},
		{
			"id":"palms","entry":"waterlane","spot":"creek_fish","where":"两块青石中间",
			"by":"远然","title":"特长一栏",
			"voice":["我记着手心儿里头痒了一下。","那会儿我打算长大当个渔民。"],
			"find":"在溪边往左走。蹲下来，别惊动那几条鱼。",
			"hands":["空格或鼠标按住等它来。松开手，或再等等。","F 搁稳双手。X 上岸，还能再来。"],
			"when":"creek_touch","echo":"她在两字当中挤了个「学」。",
			"script":"play/cupped","qa":"creek",
			"later":"它从手指缝里溜走，或是一头钻进了袖筒。头一次相遇，会变成同学录里小满替你填的那一栏。"
		},
		{
			"id":"willow","entry":"waterlane","spot":"creek_leafboat","where":"上游的石头",
			"by":"远然","title":"给柳叶借条路",
			"voice":["过了河湾桥，水往哪儿走？","我正好也想知道。"],
			"find":"看见溪水往右，找三条细长的石头。",
			"hands":["空格放叶子，按 1、2、3 或点石头转动。","卡住就地解。F 搭手，X 随时离开。"],
			"when":"creek_leaf","echo":"她在桥上飞跑。",
			"script":"play/willow_leaf","qa":"creek",
			"later":"拨到芦苇根下，放它去下游，或捞出来夹在小人书里。回村站到桥边，小满会陪你追赶一片叶子，或补上那几页故事。"
		},
		{
			"id":"whitepaw","entry":"waterlane","spot":"creek_white","where":"过溪的树下",
			"by":"远然","title":"一只耳朵立着",
			"voice":["喊它，还是让我跟它一块儿趴一会儿。","我主意还没拿定，脚先麻了。"],
			"find":"踩着青石过水。沿着右边树荫，听铃铛声。",
			"hands":["走到跟前，E 蹲下。两种想法自己选。","赶车之前，门牌底下喊声奶奶。"],
			"when":"creek_dog","echo":"第二天还剩两小排。",
			"script":"chapters/creek_day","qa":"creek",
			"later":"可以问奶奶借钱那晚，或白白走的那一天。再喊一次，另一件也能问。先问的会被小满记到车上。"
		}
	]},
	{"name":"向阳照相馆","notes":[
		{
			"id":"oneinch","entry":"studio","spot":"photo_camera","where":"三脚架",
			"by":"王杰","title":"替我坐一会儿",
			"voice":["我爸换灯泡了。谁去试试？","一个也行。俩人挤挤，也行。"],
			"find":"进门就能看见一块蓝布。前面架着相机。",
			"hands":["F 拼张合照。方向挪，AD 转脸，QE 补光。","WS 远近，Tab 换衣裳，空格拍，X 放下。"],
			"when":"photo_roll","echo":"他往玻璃上比了比大小。",
			"script":"play/proof_roll","qa":"contact_sheet",
			"later":"一卷有三张。拍一张就能转进暗房。换姿势可以拍下一张。X 先放下也能接着摆。"
		},
		{
			"id":"silver","entry":"studio","via":"photo_camera","spot":"photo_tray","where":"红灯底下",
			"by":"陈小满","title":"它先睁开哪只眼",
			"voice":["我把门帘放下了。","你看着点儿。左边还是右边先有影儿？"],
			"find":"先试光。过挂历右边那道帘子，往左再右。",
			"hands":["左右键或移动鼠标晃盘。空格一起晃。","Tab 换底片。E 晾起来，X 留着下回接着洗。"],
			"when":"photo_keep","echo":"两枚夹子，捏开一枚。",
			"script":"play/develop","qa":"contact_sheet",
			"later":"三张都能洗。洗过的再挂上也行。用这一张跟小满商量，她选定以后仍能接着洗别的。"
		},
		{
			"id":"inframe","entry":"studio","via":"photo_camera","spot":"photo_clip","where":"靠墙的晾绳",
			"by":"陈小满","title":"给她猜是哪年",
			"voice":["毕业，转学，办借书证。","每回剩的寸照，我妈一年夹一张。"],
			"find":"洗好一张，用木夹子夹到暗房右手边。",
			"hands":["靠近相片按 E。出门还是扶凳子，听完再挑。","门口扣上机包。蓝底那张留在相框里。"],
			"when":"photo_for","echo":"角上沾的那一点水干了。",
			"script":"chapters/one_inch","qa":"contact_sheet",
			"later":"可以跟小满去她家，或留下陪王杰换样片。当晚一起去，或次日她骑车来接。两条路都到小满家。"
		},
		{
			"id":"oldglue","entry":"studio","via":"photo_camera","spot":"photo_wall","where":"柜台边的凳子",
			"by":"王杰","title":"我哥长大了干啥",
			"voice":["我妹每两年逼我填一行。","你给我扶着。胶带我来揭？"],
			"find":"取下相片，留下就扣机包。跟小满走了，回来找相框。",
			"hands":["空格揭角，Tab 换角。F 一起揭，X 先放下。","方向键挪正相片，E 贴好。歪一点也行。"],
			"when":"photo_pasted","echo":"他在白边上给自己写了三个字。",
			"script":"play/sample_wall","qa":"contact_sheet",
			"later":"留下就替他扶凳子。先送小满回家也行，日后再到照相馆，王杰会把那页翻给你看。"
		}
	]},
	{"name":"后巷六号","notes":[
		{
			"id":"yellowfruit","entry":"peachyard","spot":"peach_bowls","where":"葡萄架底下",
			"by":"陈小满","title":"给我留块红心儿的",
			"voice":["你那把勺子长，替我够一下。","我妈说不吃。缸子你还是给她拿过来吧。"],
			"find":"进了院右边有个葡萄架，吃饭的小方桌撑好了。",
			"hands":["鼠标或 Tab 挑。空格舀起，方向键换碗。","再按一下放下。E 吃，X 去窗台拿杯子。"],
			"when":"peach_served","echo":"蓝沿儿的是小满的。",
			"script":"play/peach_bowls","qa":"slices",
			"later":"没盛好的可以先放下，已经分给谁的还搁在谁那儿。要给她妈妈留一块，去拿杯子。"
		},
		{
			"id":"oldmug","entry":"peachyard","spot":"peach_mug","where":"水池跟前",
			"by":"吴秋兰","title":"白线留着",
			"voice":["早上起来，缸子就搁枕头边儿上。","她小时候说，拿杯子的声音比闹钟好听。"],
			"find":"过了门帘儿往左，搪瓷杯靠着水池摆在窗台上。",
			"hands":["E 端走。走到葡萄架下，给她分一块桃。","上键能把勺子搁到杯沿儿上。"],
			"when":"peach_mug","echo":"杯把儿上那头线还连着床。",
			"script":"chapters/two_spoons","qa":"slices",
			"later":"取过杯子，元旦到姥姥家翻出压在褥子底下的假条，那根线还在。"
		},
		{
			"id":"deskmates","entry":"peachyard","spot":"peach_album","where":"窗台上",
			"by":"陈小满","title":"跟我妈当同学",
			"voice":["夜校也留暑假作业吗？","中间这页是空的。你帮我写个名儿。"],
			"find":"玻璃窗外头有块能翻下来的木板。暑假作业旁边。",
			"hands":["E 看相册。你来写，或把铅笔给小满。","有寸照的话，一起夹进今年那格里。"],
			"when":"peach_name","echo":"这页写了两个人的名字。",
			"script":"chapters/two_spoons","qa":"slices",
			"later":"中秋去月饼铺，打开放在自行车把上的饭盒。她还记得你写的那个字。"
		}
	]}
]

const PER_PAGE=10
const PILES=SCHOOL+FAMILY

static func family(i):
	return i>=SCHOOL.size()

static func position(i):
	return i-SCHOOL.size() if family(i) else i

static func find(id):
	for pile in PILES:
		for note in pile.notes:
			if note.id==id:return note
	return {}
