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
 ['放学铃',[
  ['first_title1280','stop','末班车','E','别急着按下车铃。车窗外的栏杆上住过一个人。'],
  ['carbon_drawing','duty','黑板上的岔路','M　2　E','画完放学的路，试着在小满落笔以前抽一回底下的纸。'],
  ['pc17_wide','terminal','十七号机','M　2　↓ ↓　E','两个人只有一台电脑。看谁先肯把椅子挪开一点。'],
  ['byway_porter_rack','gatehouse','七只手套','M　6　E','散会前，小满在传达室等妈妈。分到最后，暖气上怎么会剩一只？'],
  ['chapter7_2','longstreet','四折地图','M　7','点页顶的季节。把手指放在一件事上，按 Tab，去看这一天和谁在一起。']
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
  ['byway_shop_pair','studio','肩挨着肩','J　K　E','按 F 再放一个。搪瓷盆也能补光，留意领子下边那块影子。'],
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
 ]]
]
const photos=[]
const sha=b=>createHash('sha256').update(b).digest('hex')
for(const [section,pages] of sections){
 for(const [shot,scene,title,keys,note] of pages){
  assert.match(shot,/^[a-z0-9_]+$/)
  const path=resolve(root,'.test',shot+'.png')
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
  if(pair[0])query.set('a',pair[0].title)
  if(pair[1])query.set('b',pair[1].title)
  photos.push({section,scene,title,keys,note,shot,width,height,sha:sha(b),href:'../'+desk+'#'+query})
 }
}
assert.equal(new Set(photos.map(p=>p.shot)).size,photos.length)
const tmpl=readFileSync(resolve(root,'tools','stills.html'),'utf8')
assert.equal(tmpl.split('@@STILLS@@').length,2)
const html=tmpl.replace('@@STILLS@@',()=>JSON.stringify({version,photos}).replaceAll('<','\\u003c'))
mkdirSync(out,{recursive:true})
assert.ok(lstatSync(out).isDirectory())
for(const p of photos){
 const target=resolve(out,p.shot+'.png')
 if(existsSync(target))assert.ok(lstatSync(target).isFile())
 copyFileSync(resolve(root,'.test',p.shot+'.png'),target)
 assert.equal(sha(readFileSync(target)),p.sha,p.shot)
}
const page=resolve(out,'index.html')
if(existsSync(page))assert.ok(lstatSync(page).isFile())
writeFileSync(page,html)
console.log('STILLS_OK',photos.length,'frames in',page)
