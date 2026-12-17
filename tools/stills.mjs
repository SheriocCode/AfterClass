// Optional local companion. Only these named Godot frames, never the
// player's photo folder, editor captures or an entire .test directory.
import assert from 'node:assert/strict'
import {readFileSync, writeFileSync, mkdirSync, existsSync, lstatSync, copyFileSync} from 'node:fs'
import {fileURLToPath} from 'node:url'
import {resolve} from 'node:path'
import {createHash} from 'node:crypto'

const root=fileURLToPath(new URL('../',import.meta.url))
const version=readFileSync(resolve(root,'project.godot'),'utf8').match(/^config\/version="([\d.]+)"/m)[1]
const name='AfterClass-v'+version
const desk=name+'-Readthrough.html'
const out=resolve(root,'build',name+'-Stills')
const script=readFileSync(resolve(root,'build',desk),'utf8').match(/<script id="trace" type="application\/json">(.*?)<\/script>/s)
assert.ok(script,'Build the current reading copy first')
const data=JSON.parse(script[1])
assert.equal(version,data.version)
const sites=data.book.flatMap(c=>c.pages)
const walks=data.scans
const sections=[
 ['末班车',[
  ['front_cover','stop','下一站，县中','E','走到那只红铃跟前。也可以先坐下来，拿手指头追一追护栏。'],
  ['county_arrival','stop','车还在往前开','E　上车','从题字下面露出来的那排座椅，现在能走过去了。'],
  ['county_class','bus','王杰的一条短信','M　0　↓　E','他还当我住在厂子后头。帮他拍一张，得赶在八点钟以前。'],
  ['paper_notice','bus','校门上那张纸','站牌往右走','门卫问我哪一届，班主任却问我想坐哪儿。翻一下，看一看窗边。'],
  ['desk_first','newmate','靠窗第三排','M　1　E','从过道里认一下自己的座位。等六年过去，站在这个位置，还剩什么？'],
  ['switch_ask','newmate','她刚把书包挪开了','面对开关，按 H','摸到开关，想起老师刚才指过的座位。也可以先试试三挡到底怎么响。'],
  ['switch_heard','newmate','二挡','黑板左下角','课桌以外，黑板左下角还有个旋钮。王杰知道它什么时候最安静。'],
  ['stamp_begin','newmate','哈一口气','看向窗边课桌　R','开学这天，我们俩有两张桌子。远然只想借一张。'],
  ['stamp_touch','newmate','美术课上那块橡皮','在桌角上摁一下','把手抬开，看看印得清不清楚。'],
  ['stamp_listen','newmate','少算了','小满第二次开口','头一句「借什么」从身边传过来。她开始认真算日子，我才抬起头。'],
  ['taller','newmate','没车座的自行车','同桌脚边','小满问都没问，就把我爸画高了一点。']
 ]],
 ['放学铃',[
  ['carbon_drawing','duty','黑板上的岔路','M　2　E','画完放学的路，试着在小满落笔以前抽一回底下的纸。'],
  ['pc17_wide','terminal','十七号机','M　2　↓ ↓　E','两个人只有一台电脑。看谁先肯把椅子挪开一点。'],
  ['ink_name','slip','远然那一栏','M　3　↓ ↓ ↓　E','九月贴在东门的座次表上有个圈。听老师问完话，再看一眼右上角。'],
  ['ink_far','slip','家长签字','办公室，等到四点半','爸跑了一路，第一遍签成了我的名。再看他怎么写「平」的最后一竖。'],
  ['byway_porter_rack','gatehouse','七只手套','M　6　E','散会前，小满在传达室等妈妈。分到最后，暖气上怎么会剩一只？'],
  ['exam','roll','所有人的家长','M　6　↓ ↓　E','开学那天还一排排印着名字。现在，每张牌子上写的都是我。'],
  ['warm','father','雪地里的橘子','M　6　选「雪地里推车」','等他把手伸过来，先看看那只手。'],
  ['stamp_reply','monday','原先没有那个「还」','换座后回窗边　R','沿着开学那趟存档。小满的笔不出水，添的字颜色浅了一点。'],
  ['rows_still','monday','靠门第一排','拿起铅笔　E','还记得小满是怎么约你放学一块儿走的吗？听听第一排。'],
  ['rows_back','monday','靠窗第三排','用笔回她两声　R　R','第一下，她分了神。等到第二下，收作业的人才转过脸来。'],
  ['rows_april','exhibit','还欠一下','只回了一声，过完年再见面','订书机正好卡了一根针。分不清她说的是订书钉，还是我欠她的那一下。'],
  ['rows_twice','exhibit','第三十七本','回了两声，过完年再见面','我以为她又在念名次。原来是那天数作业数岔了。'],
  ['ink_offer','exhibit','借了半年','M　7　PgDn　E','十一月，画室的炭笔落在纸上。四月，这张画又回到手里。'],
  ['ink_side','exhibit','一个写横的','两个人都署名','先写了两个姓。再看名字往哪儿落。'],
  ['ink_pair','exhibit','筷子','留下一长一短','不写名字也成。听小满给这两笔起个笔名。'],
  ['chapter7_2','village','隔了两排以后','M　7　PgDn 两次','五个页签，从刚换座一直到高三。点一个日子再按 Tab，去看这一天和谁在一起。']
 ]],
 ['下雪那年',[
  ['byway_map','northyard','两本手记','J','蓝皮本、红皮本各记一趟。按 C 换一本，按 F 翻到记过的那一页。'],
  ['snowcheck_gate','northyard','门朝里开','J　1　E','先在院子里待一会儿。煤块底下压着一张纸，树底下有人藏雪球。'],
  ['snowcheck_brush','northyard','锅刷子','J　1　E','门打开以前，得请爷爷帮着看看，哪一边朝上。'],
  ['byway_ember_tassel','yardmeal','咱家那条路','J　3　E','院里那块雪垛白天用来打雪仗。你先画一笔，看妹妹拿另一根电光棒往哪儿接。'],
  ['byway_ember_page0','yardmeal','一人一笔','J　F　Z','按 E 把这笔留下。再翻到「一人一笔」，按 Z 让它在纸上亮一回。'],
  ['byway_table_sugar','midnight','八格糖盘','J　3　E','等到屋里换上圆桌。挑一件给自己，再挑一件给今天不回来的人。']
 ]],
 ['回村',[
  ['county_field','apricot','过桥以前','M　G','在河湾村的地名下点「暑假」。回程找不着的地方，也可以从这张图上认。'],
  ['north_lane','village','北巷口','J　4　E','先跟爸爸送趟货，礼拜天还可以和小满来。两次回村拿到的东西有点不同。'],
  ['byway_pipe_yard','apricot','院子忽然大了','J　5　E','进北屋，抬头看灶上那截炉筒。按 F，远然小时候的院子一下子全露出来。'],
  ['byway_pipe_kite','apricot','一小圈天','J　5　E','举起来往树杈上看。要是把风筝留下，元旦和小满量一次身高。'],
  ['byway_pipe_kept','apricot','房脊上','J　F　Z','留一眼屋檐上的猫，听听自己敲过的声音。看纸上方那行字，去找她。'],
  ['byway_mill_noodles','apricot','红铁门','J　5　E','敲开对过十三号。扶着把手慢慢转，留意杆上的面。'],
  ['byway_bank_under','apricot','蓝棚底下','J　5　E','从豆角架穿过去，顺坡往上走。缸子里的水可以接一滴，也可以一直听。'],
  ['byway_pits_slab','apricot','石头上的家','J　5　E','掰两颗杏核，和小满一人一下。画出来的圈也叫家。'],
  ['byway_stable_first','apricot','水库后头','J　5　E','牵牛花和旧面袋中间有个木箱。跟小满蹲下来看一眼，再掀一下被角。'],
  ['byway_stable_sun','apricot','转一转','J　5　E','等它吃过一粒米。捡起来，对着门口最亮的地方照一照。'],
  ['byway_stable_wake','apricot','白白的爪子','J　5　E','你觉得这边暖和，还是缝着红花的那边暖和？'],
  ['byway_stable_page_1280','apricot','五岁','J　F','手记里的蛋和妹妹放下的那只，隔得有多远？'],
  ['garden_tins','apricot','两只黄桃罐头','J　5　E','把线拉开，跟小满隔着菜架说话。要是先不出声呢？']
 ]],
 ['长街两头',[
  ['longstreet_foot','longstreet','过街','J　8　E','沿街是豆腐坊、月饼铺和诊所。对面还有八间粉笔画的房子。'],
  ['byway_word_clock','longstreet','捎句话','J　8　E','逛过一回长街，按 J、V 看看小满捎来的话。她为什么给红闹钟垫袜子？'],
  ['byway_word_letter','beanmorning','会走的钟','J　F　End','哪怕没先翻过信，走到钟跟前也会记起这几句。好几张夹在一起时，按 X 或 Z 换一张。'],
  ['byway_dawn_cloud','beanmorning','四点半','J　8　E','去找红闹钟。小满才八岁的时候，每天早晨都在这儿等一个人。'],
  ['byway_dawn_pick','beanmorning','一张豆皮','J　8　E','筷子往哪边挪，翘起来的边儿就往哪边跑。留一口，还是自己先尝尝？'],
  ['byway_creek_goose','waterlane','绿凉鞋','J　8　E','长凳下头那双鞋，通往从前的鹅巷。留意小鹅往哪儿走。'],
  ['byway_cupped','waterlane','掌心里的鱼','J　8　E','把手沉到水里，等一等。走到对岸还有一条白狗。'],
  ['hilltop_pathback','backhill','石墙外','J　9　E','从墙豁口过去，跟着爸爸上山。试着喊一次奶奶叫他的小名。']
 ]],
 ['回程',[
  ['sundown_moon','homebus','借一晚上','J　0　E','坐一回躺椅，看看假如没赶上车，会在谁家吃晚饭。'],
  ['byway_bus_clock','homebus','别急着合上本子','J　0　E','王杰还在店里。回车去还机子，R 换一张便条。'],
  ['byway_end','homebus','第二排靠窗','J　0　E','翻到八月十四，就能先去月饼铺。回头再打开这页，先前的便条还在。']
 ]],
 ['两把勺子',[
  ['byway_studio_front','studio','向阳照相馆','J　K　E','柜台能还摄像机。今天替王杰试光的，已经坐到蓝布前面了。'],
  ['byway_studio_models','studio','那个芽儿别掐','J　K　E','从奶奶的网兜里挑出来的。小满用纸给它折了件白领子。'],
  ['byway_shop_one','studio','一个人先坐','J　K　E','手边还剩三张。小满说后头还有一位。按 F 让它挤进来。'],
  ['byway_shop_pair','studio','肩挨着肩','J　K　E','H 看怎么摆。搪瓷盆也能补光，留意领子下边那块影子。'],
  ['byway_shop_fourth','studio','第四张','J　K　E','把三张都拍完，再回三脚架边。翻到对白，点小满那句话，能看到毕业那天。'],
  ['byway_shop_develop','studio','红灯底下','J　K　E','挂历旁边有道帘子。绕进去，左右轻轻晃浅盘，等衣领露出来。'],
  ['byway_shop_decide','studio','谁替他扶凳子','J　K　E','和小满走，赶得上她妈妈下班。留下来，明天就有人骑车来接你。'],
  ['byway_shop_height','studio','相片背后的事','J　K　E','空格揭开四角，一年一年往下看。先走的人回来也能听王杰把话说完。'],
  ['byway_shop_lean','studio','头歪一歪','J　K　E','拿门框比一比。贴歪也能走。等他说「正好」，看看王杰怎么站的。'],
  ['byway_vine_entry','peachyard','后巷六号','J　T　E','傍晚从巷口看过去。小满说，里头有块砖两头翘。'],
  ['byway_vine_am_entry','peachyard','跟她骑车来','J　K　E','头天夜里在店里帮过忙。早上再来，影子落到另一边去了。'],
  ['byway_shop_year1','peachyard','两个学生','J　K　E','带一张自己洗的相片。翻开窗台上的相册，看看她妈妈念夜大的那一年。'],
  ['byway_yard_serve','peachyard','留一块红心儿的','J　T　E','缸子在窗台上。她说她不吃，你信吗？'],
  ['byway_yard_letter','peachyard','把瓶子拿回去','J　T　E','走前记得把盖子拧紧。看完手记按回车，听听三楼谁还醒着。'],
  ['byway_lamp_sink','dorm','镜子底下','J　G　E','没带瓶子也行，田昊能腾一个。窗前还有场电影。'],
  ['byway_lamp_bus','dorm','今天谁也不用下','J　G　E','把光移到天花板上，晃一下瓶子。水里也有一辆七路。'],
  ['byway_lamp_whale','dorm','尾巴留在了三楼','J　G　E','挪挪手电。按 Tab 换个地方。'],
  ['byway_lamp_note2','dorm','上铺离天近','J　F　Z','把照过的画翻出来看。走正篇时，小满记住的还是那晚留下的那一幅。']
 ]],
 ['下趟见',[
  ['byway_moon_sky','moonoven','最后一炉','J　Y　E','中秋前一晚，镇上还有一家店开着门。小满想留两块糊边儿。'],
  ['byway_tins_turn','moonoven','两盘饼','J　Y　E','有一边比别处先上色。把烤盘往外拉一点，转过来，再推回去。'],
  ['byway_baking_letter','moonoven','写给谁','J　Y　E','上车之前，在包月饼的纸上留个名字。等到元旦，楼上有人记得。'],
  ['byway_half_top','halfstorey','家属院','J　L　E','小满姥姥住三楼。拿起窗台上的勺子，试着用自己的步子敲一次楼梯。'],
  ['byway_loft_dragon','halfstorey','借一天','J　L　E','走到二楼半，帮她把小人书里那几处空白补上。想换一张可以往回翻。'],
  ['byway_jan_roll','apricot','夹在练习本里','J　F　Tab','回北屋，多留几张。最早留的那张也还在。翻到想带给小满看的，按回车。'],
  ['byway_jan_roll_done','halfstorey','从那边收到的','J　F','照片旁边什么时候添了一小个红钩？翻回这一页，看看她写在哪行。'],
  ['byway_jan_worn2','halfstorey','凑齐一双','J　L　E','留下铁丝上的手套，三楼再去摸衣兜。各戴一只，车把也可以分。'],
  ['byway_jan_carp','halfstorey','空出来的地方','J　L　E','留下脸盆。到二楼半，轻轻揭开葱盆上那块有四颗扣子的布。'],
  ['byway_jan_echo','halfstorey','东东','J　L　E','留猫。看一楼半窗外的雪，听见了，先别说话。'],
  ['byway_jan_join','halfstorey','还有我','J　L　E','留风筝。墙上的个头是照着谁的身高画的？把铅笔往旁边挪一挪。'],
  ['byway_jan_taste','halfstorey','这口先给你','J　L　E','留下车轮。站在楼下等吴姨回来，饭盒搁在车筐里。'],
  ['byway_jan_surname','halfstorey','中间那个字','J　L　E','留住纸飞机。信箱里有一封写给远方的信。'],
  ['byway_jan_shade','halfstorey','七月的月亮','J　L　E','只留一片天，去三楼看电表。按住方向键或用鼠标挪一挪，靠着票上的小孔，能看见月牙。'],
  ['byway_jan_wave','halfstorey','一左一右','J　L　E','跟小满分过一双手套，再去车棚。要是你跑一趟回楼上取砖，往南窗底下看看。'],
  ['byway_sill_pinned','lastglass','三格窗','M　9　E','四年后，再站到窗前。有些画要跟着同一本正篇走到这里才会出现。']
 ]],
 ['合影以后',[
  ['byway_gate_write','dorm','散场之后','正篇　三〇六','放完纸影戏，屋里有两件小事留给你。抬头看银幕，可以请一个人吃糖。低头看桌上的船，可以给另一个人留座。'],
  ['dorm_reserve','dorm','三排　靠窗','看着纸船按 E','俩凳子都摆在前头。田昊说数来数去，不够三排。'],
  ['byway_gate_finder','camera','这边，往左一点','M　8　E','王杰想给空台子也照一张。我往左挪了点，画面里还有人。'],
  ['byway_gate_sound','goodbye','相机自己响的','合影台边　E','她说快过来。等第二声的时候，站在她旁边。'],
  ['byway_gate_copies','goodbye','那给我洗两张','正篇，六月十一','去年在向阳照相馆，王杰用嘴照过一回。按 C 看她转身以前。翻到对白，点她这句话能回到去年。'],
  ['byway_gate_stay','goodbye','她没走','E　问小满','考完去哪儿？想再等会儿，顺着木凳走几步。她还在刚才的地方。'],
  ['byway_gate_boat','goodbye','船也来照相','贴着木凳走','田昊非要给船也拍张毕业照。三〇六那晚，摆渡到哪儿了？'],
  ['byway_gate_two','goodbye','操场上有两个你','纸船的折缝里','那天说给她留了座，一直没问她去了没有。按 C 看看九月的票。'],
  ['byway_gate_jar','goodbye','一只罐头瓶','再往那头走两步','在三〇六看过一场电影的人，这会儿能给小满讲讲房顶上那只鲸，或是那辆车。'],
  ['byway_gate_passes','goodbye','两张通校证','E　收起来','摸摸校服的侧缝。这次真有兜儿。'],
  ['byway_gate_call','goodbye','小满！','再回去问问她','去年在街对面叫过她一声。隔着校门口，远然又试了一回。']
 ]],
 ['空教室',[
  ['both_june','lastdesk','还是那两扇窗','M　9　E','抬头看看。窗外一排树还在，教室里少了好几排椅子。'],
  ['switch_june','lastdesk','转一圈，磕一下','黑板旁边','先开到三挡。要还记得王杰说过什么，再拧一下。'],
  ['fan_now','lastdesk','那一年也在响','F　取景','隔着相机听风扇。翻回去看一眼，会认出同一个位置。'],
  ['stamp_bare','lastdesk','落下来的木刺','开学没有盖过章　R','没有人往桌上盖过字。笔帽顺着划痕往过一比，差了半截小指甲。'],
  ['stamp_covered','lastdesk','她原来写的什么','九月盖过章　R','钢笔帽挡着一小块木头。按下去，再读一遍。'],
  ['stamp_now','lastdesk','还是这张桌子','摸一摸桌角　R','开学没用过那块橡皮，就没有这句回话。可以翻回去看刚盖好的那个字。'],
  ['snapshot','lastdesk','当时没拍空','从毕业照一路往下','照片里站的那个人，当年在等谁？不同走法留下的相片会不一样。'],
  ['byway_gate_one','lastglass','玻璃里的泡','窗边　→','听小满讲过那扇窗，再走回去。隔着旧玻璃，两只篮筐慢慢合在一起。按 C 回到刚看到它的时候。'],
  ['phone_return','lastglass','没拍','不拍照，走到窗边','空着手出去，也能回一句话。'],
  ['fin','lastglass','夹在票上的一句话','走到最后','结尾排版试样。这里可以放自己在倒带时抄过的那一句，桌上有什么，得看一路上留下了什么。']
 ]],
 ['夹页',[
  ['first_stop','stop','车还没到','启动时','远处的灯先动，等第一声报站。'],
  ['front_resume','player','再上一次车','有存档时','回来的时候多一行「接着读」。左右翻一翻，在书签上按 F 看看上次谁说到了一半。'],
  ['county_pause','stop','等一会儿','Esc','先留着刚才那句话。想调声音和字幕，可以再去设置。'],
  ['rows_pause','monday','听见了吗','笔还没收起来时按 Esc','隔着椅背，第一排的人和近处的铅笔都还在。听出是从哪边敲的吗？'],
  ['rows_april_pause','exhibit','话说到一半','四月，暂停','小满说，那个撕报纸的大爷还问起过你。那天后街的事，她记得很清楚。'],
  ['first_settings1280','stop','乘车须知','标题按 Esc','上面那句报站是用来试字的。按 F10 就看得出差别。'],
  ['intro_day','girl','今天到哪儿了','十二月的午后','场次题签试样。看看当时的日子和地点，它会自己淡下去。'],
  ['conversation','girl','说小话','E　下一句','字幕试样。小满和远然的声音挨得很近，各有各的颜色。'],
  ['fork','girl','等他回答','1 或 2','对答试样。两句话并排放在嘴边，选一行再开口。'],
  ['first_map1280','yardmeal','旧事','M　7　↓ ↓ ↓','这一天有什么，先看看旁边的画。点它能读小纸条。'],
  ['invite_race','stop','车窗上的小人','M　0　V','我学会骑车以前，已经跟着车跑了好多趟。'],
  ['personal_people','nightline','同路人','M　Tab','隔着几个月的话，也能放在一块儿听。'],
  ['personal_town','nightline','县城','M　G','先点地名，再挑日子。鼠标经过别的地方，不会弄丢手里那一页。'],
  ['west_map','stop','雨廊','M　F','从走廊进去。回来时还在刚才站的地方。'],
  ['near_newmate','newmate','教室里的小路','新同桌　N','想去哪里就记一个方向。走到跟前，看看手边能做的事。'],
  ['near_apricot','apricot','到奶奶家','摘杏时　N','走到坡上也能自己绕回来。'],
  ['hem','newmate','外兜','F4　走路时常显','这是选择常显时的样子。平时等到东西能用了，才在手边写一句。'],
  ['open_pocket','newmate','口袋','I','滚轮翻东西。平时露不露出来，可以用 F4 换。'],
  ['recall_log','girl','倒带','Tab','对白排版试样。停在一句话上，抄进最后那张车票。'],
  ['first_radio1280','stop','听力试音','F8','在音量旋钮旁试一试，把喜欢的那首留到散场。']
 ]]
]
// Optional comparisons are always taken from specifically named game
// captures. Never walk a screenshot folder or read player photos.
const take=process.argv.slice(2).find(p=>p.startsWith('--take='))?.slice(7)||''
assert.ok(!take||/^[a-f0-9]{7,40}(-[a-z0-9]+)?$/.test(take),'Expected a tested revision')
const src=take?resolve(root,'.test','verified-'+take,'.test'):resolve(root,'.test')
const older=process.argv.includes('--before')
const oldDir=resolve(root,'.test','lookbook-paper-before')
const prior='first_stop front_cover front_resume county_arrival hem intro_day conversation fork county_pause first_settings1280 first_map1280 personal_people personal_town west_map byway_map byway_chapter byway_letter byway_reply open_pocket recall_log first_radio1280 fin near_newmate near_apricot'.split(' ')
const pairs={
 byway_gate_write:['dorm_sweet','抬头看银幕','低头看纸船'],
 dorm_reserve:['byway_gate_two','到毕业那天','回三〇六'],
 byway_gate_two:['dorm_reserve','看那张票','听她说下去'],
 byway_gate_one:['byway_gate_double','朝这边看','往旁边挪挪'],
 byway_gate_copies:['byway_gate_sound','看三脚架','看她转身'],
 byway_gate_call:['byway_gate_stay','站在身边','走到对面'],
 byway_gate_passes:['byway_gate_jar','旁边那只瓶子','收起通校证'],
 byway_shop_one:['byway_shop_tips','问王杰怎么摆','只看镜头'],
 byway_shop_pair:['byway_shop_one','还没挤进来','俩人一起'],
 byway_shop_fourth:['byway_shop_apart','隔着一个书包','人也过来呀'],
 stamp_listen:['stamp_new','听她问','抬头看她'],
 switch_ask:['switch_fall','放下提示','想想刚才的事'],
 stamp_touch:['stamp_new','抬起手','摁下去'],
 rows_pause:['rows_still','回到桌边','停一下'],
 rows_still:['rows_back','敲回去','先听她敲'],
 rows_back:['rows_still','她还没回头','等她回头'],
 rows_april:['rows_once','十二月那一下','四月那一下'],
 rows_twice:['rows_back','十二月的第一排','四月的第一排'],
 stamp_reply:['stamp_now','六年以后','换座以后'],
 stamp_bare:['stamp_covered','盖过章的桌子','空桌角'],
 stamp_covered:['stamp_now','挪开笔帽','再遮一回'],
 stamp_now:['stamp_new','刚盖完的字','回到窗边'],
 ink_offer:['ink_wall','回到黑板上','递给小满'],
 ink_name:['ink_empty','再看一眼','老师刚开口'],
 ink_far:['ink_joined','挨着写','签错了'],
 ink_side:['ink_both','再写两个字','先写两个姓'],
 paper_notice:['paper_room','看座次表','看告知书'],
 desk_first:['desk_return','六年以后','回到开学'],
 both_june:['both_september','回到开学','六年以后'],
 fan_now:['fan_then','调回当年','调回现在']
}
const extras=new Map()
function compare(shot){
 const n=prior.indexOf(shot)
 let path,key,other,back
 if(Object.hasOwn(pairs,shot)){
  ;[key,other,back]=pairs[shot]
  path=resolve(src,key+'.png')
 }else if(older&&n>=0){
  key='before_'+shot
  path=resolve(oldDir,String(n+1).padStart(2,'0')+'-'+shot+'.png')
  other='看旧稿'
  back='看现在'
 }else return null
 assert.ok(lstatSync(path).isFile())
 const b=readFileSync(path)
 assert.equal(b.subarray(0,8).toString('hex'),'89504e470d0a1a0a',key)
 extras.set(key,path)
 return {key,other,back,width:b.readUInt32BE(16),height:b.readUInt32BE(20),sha:sha(b)}
}
function reel(suffix){
 const film=name+'-'+suffix+'.mp4'
 return existsSync(resolve(root,'build',film))?'../'+film:''
}
const movie=reel('FirstDay'),borrowed=reel('Borrowed'),returnTrip=reel('ReturnTrip'),fourth=reel('Fourth'),gate=reel('Gate'),seat=reel('Seat')
const photos=[]
const sha=b=>createHash('sha256').update(b).digest('hex')
for(const [section,pages] of sections){
 for(const [shot,scene,title,keys,note] of pages){
  assert.match(shot,/^[a-z0-9_]+$/)
  const path=resolve(src,shot+'.png')
  assert.ok(lstatSync(path).isFile(),'Missing Godot frame '+shot)
  const b=readFileSync(path)
  assert.equal(b.subarray(0,8).toString('hex'),'89504e470d0a1a0a',shot)
  const width=b.readUInt32BE(16),height=b.readUInt32BE(20)
  assert.ok(width>=960&&height>=540,shot+' small')
  assert.ok(sites.some(p=>p.id===scene),scene)
  const preferHome=keys.startsWith('J')
  const available=walks.filter(r=>r.content[scene]?.length)
  const pair=[...available.filter(r=>r.family===preferHome),...available.filter(r=>r.family!==preferHome)]
  const query=new URLSearchParams({scene})
  if(shot==='byway_mill_noodles'&&Object.values(data.notes||{}).some(c=>c.id==='mill_press'))query.set('note','mill_press')
  if(shot==='byway_shop_fourth'||shot==='dorm_reserve'||shot.startsWith('byway_gate_')){
   // Only a school route can carry the exchange into graduation.
   const played=available.find(r=>!r.family&&r.flags.photo_spoken)
   const other=available.find(r=>!r.family&&!r.flags.photo_spoken&&r.flags.photo_for===played?.flags.photo_for)
   const rows=played?.content[scene]||[]
   const copy=shot==='byway_shop_fourth'||shot==='byway_gate_copies'?
     rows.find(row=>row[0]==='陈小满'&&row[1]==='那给我洗两张。'):
     scene==='dorm'?rows.find(row=>row[3]==='dorm_ticket'):
     shot==='byway_gate_two'?rows.find(row=>row[1].includes('操场上有两个你')):
     shot==='byway_gate_one'?rows.find(row=>row[1].includes('两只篮筐')):
     shot==='byway_gate_finder'?rows.find(row=>row[1].includes('给空台子')):
     shot==='byway_gate_stay'?rows.find(row=>row[1].startsWith('班里那张')):
     shot==='byway_gate_call'?rows.find(row=>row[1]==='小满！'):
     shot==='byway_gate_sound'?rows.find(row=>row[1].includes('相机自己')):rows.find(row=>row[3]===shot.slice(6))
   assert.ok(copy&&other,'Rebuild the reading copy with the last exposure and graduation')
   pair.splice(0,2,played,other)
   query.set('at','a-'+copy[2])
  }
  if(pair[0])query.set('a',pair[0].title)
  if(pair[1])query.set('b',pair[1].title)
  photos.push({section,scene,title,keys,note,shot,width,height,sha:sha(b),compare:compare(shot),href:'../'+desk+'#'+query})
 }
}
assert.equal(new Set(photos.map(p=>p.shot)).size,photos.length)
const tmpl=readFileSync(resolve(root,'tools','stills.html'),'utf8')
assert.equal(tmpl.split('@@STILLS@@').length,2)
const html=tmpl.replace('@@STILLS@@',()=>JSON.stringify({version,take,movie,borrowed,returnTrip,fourth,gate,seat,photos}).replaceAll('<','\\u003c'))
mkdirSync(out,{recursive:true})
assert.ok(lstatSync(out).isDirectory())
for(const p of photos){
 const target=resolve(out,p.shot+'.png')
 if(existsSync(target))assert.ok(lstatSync(target).isFile())
 copyFileSync(resolve(src,p.shot+'.png'),target)
 assert.equal(sha(readFileSync(target)),p.sha,p.shot)
}
for(const [id,path] of extras){
 const target=resolve(out,id+'.png')
 const featured=photos.find(p=>p.shot===id)
 if(featured){
  assert.equal(featured.sha,sha(readFileSync(path)),id+' reused for comparison')
  continue
 }
 if(existsSync(target))assert.ok(lstatSync(target).isFile())
 copyFileSync(path,target)
}
const page=resolve(out,'index.html')
if(existsSync(page))assert.ok(lstatSync(page).isFile())
writeFileSync(page,html)
console.log('STILLS_OK',photos.length,'frames in',page)
