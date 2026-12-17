# 场景制作 · Blender 4.5

场景目录在 [资源目录](../../docs/资源目录.md)。每行给出玩家看见的物件、导出的 GLB、可编辑的 Blender 母版、重建脚本、负责接入的 Godot 脚本，以及原型网格三角面数量。

## 想改一张桌子

1. 从资源目录打开对应 `.blend`。三班用 [Classroom06](Classroom06.blend)，桌面上的作业和水壶用 [Seatwork06](Seatwork06.blend)，窗外用 [Quarter06](Quarter06.blend)。片尾的木桌用 [ReturnDesk06](ReturnDesk06.blend)。各处的镜头距离差异很大。
2. 改生成逻辑时以同名生成脚本为准。改完只重建那一项。脚本会同时写入这里的 `.blend` 和 `assets/scenes/` 下的 `.glb`。若已手工雕改 Blender 工程，先另存或提交，别让重建抹掉手改。单独导出时保留节点名、原点、活动顶点色和 UV。
3. 从运行脚本检查交互点和碰撞体。第一人称下看得到且碰得到才算接入。确认站着、坐着、靠近与面朝窗户时都没有刺眼的白斑。再用移动测试从入口走到出口。
4. 更新索引。源文件、导出和变更过的摆放脚本一起提交。Windows 包只分发运行必需的 GLB。

在仓库根目录使用 PowerShell。下面一组示例只重建片尾桌面。

```powershell
$blender = 'E:\software\Blender\blender.exe'
$godot = 'E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64_console.exe'
& $blender -b --factory-startup --python-exit-code 1 -P tools/blender/desktop.py
& $godot --headless --path . --script res://tools/asset_index.gd
& $godot --path . --fixed-fps 60 --disable-vsync --script res://tests/keepsakes.gd -- --photos
```

## 放回游戏时的约定

- [forms.py](forms.py) 以米为单位写 Godot 坐标，Y 向上，+Z 朝向正面。生成网格时转为 Blender 的 X、−Z、Y。保持脚底、铰链、桌面与灯光的局部原点。建模阶段看活动颜色属性 `Paint`，引擎使用[表面着色器](../../shaders/enamel.gdshader)。`Finish` 的 U 编码材质类型，0 至 8 分别对应漆面、木材、墙、金属、纸、发光物、布料、枝叶、地面。9 留给车厢吊环。
- [stage.gd](../../scripts/world/stage.gd) 的 `load_set` 载入一整套场景，`kit` 按节点名提取原型，`module` 放置独立物件，`repeat_module` 将重复网格集中提交。层级型场景在 Godot 里找活动部件。不要把门扇、秤盘、指针、可翻的纸页、灯罩或投影面合成一个静态网格。
- [east.py](east.py) 从 [早期东门场景](../base/EastGate.blend) 起步，再由 [east_detail.py](east_detail.py) 和车架部件细化。[bicycles.py](bicycles.py) 是复用的自行车建模库。修车摊在 [lanes.py](lanes.py) 中，车窗外平移的镜头见 [conductor.gd](../../scripts/world/conductor.gd)。
- [seatwork.py](seatwork.py) 给八类桌面和两个主角各做一套物件。三班六排，靠窗两列，中间三列，靠门三列。[room.gd](../../scripts/world/room.gd) 的 `seat_position` 和 `chair_position` 也是月考名牌和家长的定位依据。窗外 [quarter.py](quarter.py) 的三层树叶随 `set_month` 分开显隐。从书签回到十月时也要恢复相应的树色。
- [noon.py](noon.py) 包括停表、检查表与黑板里的第二座球场。场景在独立的 SubViewport 里，只在照黑板时渲染。[attendance.py](attendance.py) 的临时座和翻牌器在第七排拿铅笔时才读入。
- 寝室软物在 [bedding.py](bedding.py)，旧书袋和封皮在 [bundles.py](bundles.py)，食堂餐具在 [messware.py](messware.py)。[west_rooms.py](west_rooms.py) 和 [west_yard.py](west_yard.py) 共用西楼入口。[night_props.py](night_props.py) 配合夜间走廊。这些库由场景脚本加载。
- [sports.py](sports.py) 建西看台、旧水塔、跨线桥、跑道、羽毛球拍和两张折纸，导出 [Bleachers06.blend](Bleachers06.blend) 和 [Bleachers06.glb](../../assets/scenes/Bleachers06.glb)。[sports_day.gd](../../scripts/world/sports_day.gd) 拼接树和楼，安排九节车厢。上层地面高 4.604 米。改北墙或考桌时同时校验 [airflow.gd](../../scripts/play/airflow.gd) 的落点，运行 [updraft.gd](../../tests/updraft.gd) 看是否越线。
- [north_lane.py](north_lane.py) 调用 [seeds.py](seeds.py)、[august_house.py](august_house.py)、[hillside.py](hillside.py)，生成 [NorthLane06.blend](NorthLane06.blend) 和 [NorthLane06.glb](../../assets/scenes/NorthLane06.glb)。院门分扇转动，黄黄的四肢、头和尾巴保留局部轴心。移动桥岸、台阶、院门、长凳要同步 [village.gd](../../scripts/world/village.gd)、[footpath.gd](../../scripts/world/footpath.gd) 和 [north_lane.gd](../../scripts/chapters/north_lane.gd)。坡顶比北巷高 9.9 米，海拔跟随 66 级台阶的斜面。
- [actors.py](actors.py) 使用 `tools/xiaoman_v03/Xiaoman_Actor.blend` 和 `tools/father_v03/Father_Actor.blend`，输出目录是 `assets/actors/`。人物已有过渡版，等游戏定型再换。直接预览可用 [Preview-Xiaoman.cmd](../../Preview-Xiaoman.cmd)。原始 Tripo 导出只在制作库中保留。
- [music.py](../sound/music.py) 用 NumPy 生成听力机的六首曲子。[score_suite.py](../sound/score_suite.py) 生成四首场景曲《自习铃以前》《北巷的杏》《复写纸》《水桥》。使用安装有 NumPy 的 Python，或随 Blender 安装的 Python 解释器直接运行。文件为 24 kHz、16 位立体声 PCM WAV。
- `assets/.gdignore` 与 `tools/.gdignore` 有意保留。用 Godot 直接读原始 GLB、TTF 和 WAV，避免将母版当运行资源重复导入。

## 手上的东西

- [walk_form.py](walk_form.py) 导出两联路线表。不同轴心分别控制掀页、抽掉复写纸与笔尖。蓝线和红线来自 [walk_form.gd](../../scripts/play/walk_form.gd)。两张纸在游戏里共用同一组路线，底联只记下垫过复写纸的几笔。
- [satchel.py](satchel.py) 做口袋里的票、工具和册子。磁带取自 [oxide.py](oxide.py)，倒带和近看用同一盘。[receiver.py](receiver.py) 做听力机、挎带和调台旋钮。不要把三套模型的支点归到世界原点。
- [winter_room.py](winter_room.py) 做冬季堂屋，夏天使用北巷的外墙和窗框。两处都要能显示 [rosette.gd](../../scripts/play/rosette.gd) 从玩家下剪位置折出的窗花。

- [terminal_room.py](terminal_room.py) 用 [cathode.py](cathode.py) 做机房的显像管、键盘、凳子和讲台。[机房场景](../../scripts/world/terminal_room.gd)给屏幕指定共用的画面。移动十七号机时一起检查镜头、屏幕局部坐标和两侧的通道。
- [slide_lamp.py](slide_lamp.py) 用第一排右手边的空桌作尺寸基准，机身和卷轴分开。幕布面对镜头，游戏里由[银幕](../../scripts/world/slide_lamp.gd)放好。修改宽度记得同步光照平面、点击投射和[三档尺寸巡检](../../tests/lamps.gd)。
- [watchmaker.py](watchmaker.py) 给对街做了柜台、修理单、钟摆、发条和两套墙针。[clockface.py](clockface.py) 是两处绿钟共用的钟圈和三根针。[刻度字](../../scripts/world/clock_type.gd)都相对红针原点。改了钟面要重做 Watchmaker07 和 NorthWindow07 两个导出。用 [工作台巡检](../../tests/watch_survey.gd) 看全景与近景。
- [north_window.py](north_window.py) 载入 [treadle.py](treadle.py) 做菜站。双手轮、针杆、脚踏板、四把凳子、五颗算珠和两根钟针各有本地旋转中心。开场摆四个碗，后来那次只留下靠门这排的餐具，第一排放签到簿和周日的东西。[market.gd](../../scripts/world/market.gd) 设置两个年份的光、门店与陈设。
- [blue_bowl.py](blue_bowl.py) 使用菜站的碗沿和花纹函数，可独立运行。碗底圈是支点，沿口有缺，胶布和粉笔头只在教室出现。[borrowed_bowl.gd](../../scripts/world/borrowed_bowl.gd) 翻碗时把底字一起带过来。

## 汽车站

- [候车厅](coach_station.py)的车体、四个轮子、代办所、行李台和茶摊由[车站脚本](../../scripts/world/coach_yard.gd)装配。清晨有车和小满，下午留空站台。信筒、灯、纸牌和茶摊蒸气用同一个场景原点。
- [帆布箱](canvas_case.py)的画夹、外套和四件小东西各自带着原点。格宽 0.151 米。[装箱](../../scripts/play/case_game.gd)按实际投影取得落点，旋转方向与格子编号见[拼放规则](../../scripts/play/bag_tiles.gd)。箱盖的原点留在铰链处。
- [柜台秤](letter_scale.py)和[寄信](../../scripts/play/post_game.gd)共用秤盘、邮票和红针。贴票时印章和票一起走，投递时使用同样的顺序。改尺寸后请试拖画夹和揭第一枚邮票，窄屏和宽屏各试一遍。

## 翻页册

[桌角的旧票](thumbbook.py)由布脊、钉子、纸边和短铅笔组成。可落笔的纸面是 252 × 144 毫米。两张薄面在[装订处](../../scripts/world/ticket_book.gd)共用[页角着色器](../../shaders/ticket_leaf.gdshader)和同一张正在画的纸。[票面](../../scripts/ui/rail_picture.gd)沿用[末班车窗的小人](../../scripts/play/pencil_kid.gd)。重做桌子时注意旧票、毕业照、蓝边碗、画册分开摆，玩家站在过道里应能分别瞄准。

## 冬天的传达室

`gatehouse.py` 制作县中的两面窗、外头的教学楼、门房火炉、登记桌、书包和搪瓷缸。[wool.py](wool.py) 单独保留织纹、椅背和线团的做法。从工程根目录执行 `blender --background --factory-startup --python-exit-code 1 --python tools/blender/gatehouse.py`，导出 Porter08。

- 七只手套以衣夹为轴，左右手镜像，掌心的一到四针与[游戏规则](../../scripts/play/spare_mitten.gd)一致。空夹子留在绳上。门框有钩子，另一种放法让杯子套住手套。
- 每圈毛线独立。收线端由[传达室脚本](../../scripts/world/porter_room.gd)在同一圈的 54 个折点之间插值。调整 `wind` 的圈数、间距或下垂量时，同看 `point_on_wrap` 和 `yarn_at`。测试 `waiting` 会从挂住的第三圈重新进入房间。
- 门、炉子、窗沿和暖气的碰撞体都在进入时启用。书签恢复在入口，登记簿最后一排和绳子上已经取走的几副按这次选择摆好。`porter_views` 看房间和登记桌，`waiting` 两种走法各检查一种去处。

## 回北巷

冬天和七月有共用物件，检查时从同一个角度看一次院门。室内和院外过门要能来回走。屋门、凳腿、台阶上的东西先在脚本里定尺寸，再放标签和镜头。资源数量、面数和负责接入的脚本统一看[生成目录](../../docs/资源目录.md)。

- [春节院子](new_year.py)和[屋里](winter_room.py)共享一扇门。右边糖盘是电话玩法的支点。雪地脚印、旺火和盆里盛的菜由游戏控制。
- [旧马圈](horse_stall.py)导出 OldStable08。[菜地](riverside_beds.py)导出 Garden08。两处共用[狗窝的棉被](kennel_cloth.py)。动了那朵花，两个场景都要导出，照着五岁和高二两个机位检查。

- [旧院](august_house.py)、[河湾](north_lane.py)、[菜地](riverside_beds.py)和[晚饭前](sunflower_supper.py)在同一个坐标系中。改后门时测试来回两趟，尤其是黄黄、菜篮、牵牛花棚和两个人同时堵住门的情况。
- [过会](stone_fair.py)和[十月](october.py)用小时候的眼高。不能用正常站姿来判断玩家能否望见坡上的树杈或土里的弹珠。
- [街面](town_strip.py)包括三间店。诊所内靠左的凳子离桌角要留出碰撞胶囊的宽度。锦旗和抽屉文字在运行时排，最低一面金穗在中间编起来。[锦旗下](wait_for_mum.py)从地板上方二十厘米看进门的脚，两只黄边胶靴分别穿在不同的人身上，穗、桶、鞋和裤脚保留各自原点。
- [三轮](three_wheels.py)按桥的分段长度换景。手上的圈和车斗同坐标，路边物件按段裁剪，桥头的两下颠簸对齐车轴。树林和远处的半间房优先使用复用网格。

- [第三锅](last_bowl.py)跟除夕堂屋共用原点。进门换圆桌，糖盘整体转，每一格能单独拿起。饺子绕同一个盘心摆放，各有自己的局部原点。改位置时同步[原点和机位](../../scripts/world/new_year_table.gd)。
- [北屋](blue_kitchen.py)、[对门](kneading.py)、[躺椅和夜景](cool_night.py)、[等车长凳](waiting_stool.py)都可从河湾原路折返。先确认衣物、灯光、锅盖、院门碰撞随时间切换，再走一趟从菜地到车窗的路。
- [杏坡主场](high_bank.py) 接在 [后院的豆角架](august_house.py) 后头。改门洞需同时导出 [北巷](north_lane.py) 和 HighBank08。西边是坡地，[蓝棚](blue_tunnel.py)、[石台和袖口](stone_game.py)、[梯田](orchard_edge.py) 分开制作。水滴和缸子的轴、插销的碰撞和坡高在 [场景脚本](../../scripts/world/high_bank.gd)，校服在 [布面着色器](../../shaders/apron.gdshader)。
- [四点半](bean_morning.py)里屋和街面连在一起。[红钟](hours.py)也摆在 [白天的店](town_strip.py)。改钟时两处都要导出。盆沿、窗口和自行车的定位与[作坊](../../scripts/world/bean_house.gd)对应。凝结和挑起的那层皮在运行时绘制，近景先用 `tests/dawn_views.gd` 核对。
- [八月十四](oven_shift.py)沿用夏天的门脸，按秋天的人流重摆桌子。[烤箱和气压模](kiln.py)与[绳结和半块饼](moon_packets.py)分别出网格。烤盘把手朝外，每块饼跟着盘的局部坐标移动，出炉放到右后方两对木条上。抬车篷要一起看[落款镜头](../../scripts/chapters/borrowed_oven.gd)。用 [baking](../../tests/baking.gd) 跑两种写法。
- [家属院](half_storey.py)四趟楼梯共用两个平面投影。每半层 1.49 米。改踏步需同步 [楼层和寻路](../../scripts/world/half_storey.gd) 和 [附近地图](../../scripts/ui/nearby.gd)。三十六根栏杆按自下而上的顺序编号。[搪瓷盆](pear_ice.py)的三只梨和八片冰要留各自原点，三维投影同时用来判断鼠标落点。
- 家属院还从 [school_coats.py](school_coats.py) 取校服、晾衣杆和两只手套，从 [winter_landing.py](winter_landing.py) 取盆底的鲤鱼、屋顶的麻雀、身高刻度、电表旁的车票、信和下班时的饭盒。车票上的两个孔保留镂空。衣架绕竹竿转，纸飞机落在第二级，两个动作都依赖物体原点。动过这些部件要重新运行 `half_storey.py`，用 [landing_visit.gd](../../tests/landing_visit.gd) 验证七个机位和退回时的视角。三楼的南窗对着车棚。独自上楼取砖时，从这里俯看楼下的小满。`MendedRight` 单独挂在她的右手腕上，离开机位就解除。用[同一本留七张](../../tests/seven_prints.gd)检查落点和楼上楼下的手套。
- [鹅巷](water_lane.py)用孩子的视线穿过床单。水位、扁石和[掌心](palms.py)用米，动起来时[水面](../../shaders/creek_flow.gdshader)在本地坐标里算小鱼和脚步的涟漪。改手型要同时看 X 离开、暂停松手和袖口抖动。重导街面时保留诊所凳下的绿凉鞋。
- [馍房](flour_yard.py)隔着一条街与豆腐坊相望。跳格子看地面，给两扇窗口送馍时看树上，来回一趟都要留出两个人的位置。[坡上](hawthorn.py)沿用后山梯田的尺寸，石头墙缺口接上坡道后检查父亲停步的位置。

## 同一个物件，隔一段日子再看

- [东门](east_detail.py)读取 Classroom06 里的课桌、椅子。靠窗第三排两张桌子中心在旧楼局部横坐标 −2.795、−2.105 米，纵深 0.11 米。空教室沿 X 平移 150 米，桌面高 5 毫米。[橡皮章](../../scripts/world/desk_print.gd)和[木纹](../../shaders/enamel.gdshader)用同一处位置。改动桌面后，在两间教室分别看一次印迹。
- [合影台上的东西](photo_steps.py)导出 ReturnSteps06。PaperFerry、OldGlass 和 ExamBag 各用一个底面原点，放到东门前排木凳上，高 0.505 米。Delayed 是三脚架上的延时灯。九月窗前桌面的纸船和六月木凳上的共用同一份网格。[票根](../../scripts/world/seat_ticket.gd)放在两层折纸之间，对光的一面留给字。摆位、相机和读档后哪些东西还在，见[毕业照](../../scripts/chapters/graduation.gd)。要调镜头请从她身边也看一次，正面看不到的灯在背面入画。
- [钢笔帽](pen_lid.py)保留同一支 Pen 的铜夹、漆皮和磨痕，按相连的网格剔除嵌进笔帽的笔杆。开口一端在 x=0，长 45 毫米。替换 Pocket06 后请同步重建 PenLid06。
- [盖章](borrowed.py)从 Pocket06.blend 取原尺寸的 Rubber，加右手。橡皮的红色印面接触点是原点。换口袋里的橡皮后先运行 [satchel.py](satchel.py)，再运行 borrowed.py。后者输出 InkPress06，载入时会核对模型名和脚本归属。
- [直板手机](county_mobile.py)只导出 Handset06。屏幕、按键和右手在模型里，短信文字由[游戏](../../scripts/world/last_call.gd)按当前句子排。先看车站的灯，再看结尾窗下的亮度。

## 新增一套场景

[forms.py](forms.py) 在写入前用 [output_owner.py](output_owner.py) 核对登记过的模型名。Windows 下大小写不同也视作同名。把登记项写进 [manifest.gd](../manifest.gd)，检查 [asset_index.gd](../asset_index.gd) 能找到载入位置和源工程。新的制作辅助目录不要放进运行清单。图像、声音和字体有外部来源时一并记录出处与许可。游戏以外的角色预览、待选稿和早期模型留在发行包之外。
