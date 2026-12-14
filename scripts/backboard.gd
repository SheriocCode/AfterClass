extends RefCounted
# These notices remain on the blackboard as the term changes. No completion
# counter. If a child comes back to a note, a friend may have written on it.
const IDS=["pinhole","lanyard","relay","westdoor"]
const X=[-2.10,-1.39,1.39,2.10]
const PHASES=["newmate","looseleaf","duty","erase","proof","girl","book","drawer","orange","podium","monday","exhibit","stapler"]
const SPOTS={
	"westdoor":[Vector3(2.1,1.934,4.74),"跟着蓝纸条去西楼","",2.079],
	"relay":[Vector3(1.39,1.935,4.74),"读校运会报名单","",1.934],
	"lanyard":[Vector3(-1.39,1.93,4.74),"看失物招领","",1.936],
	"pinhole":[Vector3(-2.1,1.93,4.74),"翻看校刊留样","",1.942]}
const POSTERS=[
	["校 刊 征 稿","毕业季摄影专题","校内外均可","请留班级和姓名","不收风景照"],
	["失 物 招 领","一食堂丢的饭卡","送到高二三班了","持有人姓名","　　　同学"],
	["秋 季 校 运 会","接力    四乘一百","第二棒   王杰","替补   周远","三号跑道"],
	["西 楼 开 放","西边楼梯下楼","图书室   广播站","暗房找王杰","球台在水房外"]]
var status
var result
var stub
var saved_view=[]
var corner

func build(g):
	var w=g.room
	g.spots.merge(SPOTS)
	corner=w.load_set("Bulletins06")
	w.add_child(corner)
	for j in 4:
		var x=X[j]
		var head=w.ink(POSTERS[j][0],x,2.23,4.771,.061,"ffefd1",PI,0,corner)
		head.font=g.ui.press.sign
		head.shaded=false
		for i in range(1,5):
			var note=w.ink(POSTERS[j][i],x,2.073-(i-1)*.081,4.766,.049,"393832",PI,0,corner)
			note.font=g.ui.press.hand
			if j==3 and i==4:status=note
		w.ink("平 实     ·     求 真",x,1.633,4.767,.022,"816b4b",PI,0,corner)
	w.ink("37",1.26,1.712,4.762,.098,"46382d",PI,0,corner).font=g.ui.press.sign
	w.ink("饭 卡",-1.27,1.751,4.769,.03,"efe8b6",PI,0,corner)
	w.ink("留样",-1.969,1.722,4.768,.047,"9a4a39",PI,0,corner).rotation.z=.177
	result=w.ink("课 间 十 分 钟",2.10,1.721,4.757,.054,"b04128",PI,0,corner)
	result.font=g.ui.press.hand
	result.rotation.z=.066
	stub=w.ink("没有照片",-1.516,1.726,4.766,.047,"ac3e28",PI,0,corner)
	stub.font=g.ui.press.hand
	stub.rotation.z=.054
	update(g)

func update(g):
	if not result:return
	match g.read.get("west_mix",""):
		"empty":result.text="实 到   零 人"
		"phone":result.text="请 接 听 分 机"
		"blend":result.text="带 子 交 了"
		"live":result.text="本 周 免 评"
		"quiet":result.text="优 秀 班 级"
		_:result.text="课 间 十 分 钟"
	status.text="球台有两副拍" if g.read.has("west_rally") else "球台在水房外"
	stub.text="已领" if g.read.has("meal_pick") else "没有照片"

func offer(g,ids):
	if g.phase not in PHASES:return
	for id in IDS:
		if id=="westdoor" or not g.read.has(id) or (id=="pinhole" and g.phase in ["exhibit","stapler"] and not g.read.has("editor")):ids.append(id)

func lines(g,id):
	match id:
		"pinhole":
			if g.phase in ["exhibit","stapler"] and g.read.has("pinhole"):
				g.read.editor=true
				return ["校刊启事|上期第四版，摄影作者错印成了「无名氏」。在此向王杰同学致歉。",
					"王杰|他们要有这诚意，能不能把欠我的六块钱稿费也给一下？",
					"李佳|给你换成两本校刊了。", "王杰|……也行。我爸妈一人一本，各看各的。"]
			return ["王杰|帮忙看一眼，第三排最边上那个人，眼睛闭着没？",
				"周远|这人都快出画了，谁啊？","王杰|我。照相机定时只有十秒。","周远|往近了支啊。",
				"王杰|跟我爸说的一样。我往近了支，最边上不就少一个人了吗？"]
		"lanyard":
			if g.read.has("meal_pick"):return ["李佳|被人拿走了。","周远|不是让你核对一下姓名吗？",
				"李佳|他能背下来他妈拿这个卡套给他绣错的那个字。"]
			return ["李佳|别往群里发照片啊。别把反面也一块儿拍了。","周远|反面怎么了？",
				"李佳|有人把每天能花的钱写在背面。","周远|你咋知道？","李佳|我拿计算器算了半天，没他算得细。"]
		"relay":
			if g.read.has("west_rally"):return ["王杰|今后接棒不兴削球。","周远|也没见谁拿球拍接棒。","王杰|我一想到你那个反手就来气。"]
			var last="王杰|行了，咱班接力最后一名。前面那哥们儿还回头说了声谢谢。"
			if g.phase in ["newmate","looseleaf"]:last="王杰|等九月二十八号，第一棒跑完，第二棒得把我叫醒。"
			return ["周远|四乘一百的替补怎么是我？","王杰|就你没跑。",
				"周远|我都没报名。","王杰|班长喊谁当替补的时候，就你没跑。",last]
	return []

func use(g,id):
	if id=="westdoor":
		g.go_west(0)
		return
	g.read[id]=true
	g.pending=g.phase
	saved_view=[g.player.transform,g.eye.transform,g.eye.fov]
	var x=X[IDS.find(id)]
	g.hold_view(Vector3(x,-.032,3.733),Vector3(x,1.93,4.752),51.)
	g.ui.action=""
	g.ui.hint_time=0.
	g.active=""
	g.snd.fx("paper",-14,.911)
	g.timeline=lines(g,id)+["!put_back"]
	g.advance()

func restore(g):
	if saved_view.is_empty():return
	g.player.transform=saved_view[0]
	g.eye.transform=saved_view[1]
	g.eye.fov=saved_view[2]
	saved_view=[]
	g.focusing=false
	g.snd.fx("paper",-16,1.18)

# Fold one relevant memory into the current scene. Don't recite the checklist.
func recall(g,id):
	var r=g.read
	match id:
		"four":
			if r.get("west_mix")=="phone":
				g.timeline.insert(3,"田昊爸爸|先别撂。不是让你录一段铃声吗？我刚听见了。")
				g.timeline.insert(4,"周远|田昊他爸的声音，怎么跑到我爸家里来了？")
		"father":
			if r.has("west_face"):
				var cut=g.timeline.find("!remember_call")
				g.timeline=g.timeline.slice(0,cut)+["周远|下回我要是跟同学一起走，就不用等我了。",
					"父亲|我没等。","周远|那你扛个折叠椅来干吗？","父亲|……出来坐坐。"]+g.timeline.slice(cut)
			elif r.has("west_tap"):
				g.timeline.insert(2,"周远|咱俩今晚吃面吧。别掰开。")
		"gate":
			if r.get("west_card")==1:
				g.timeline.insert(3,"周远|轮着睡吧。中午十二点四十我叫你。")
				g.timeline.insert(4,"李佳|再晚两分钟行不行？我妈早上又让我起来拌馅儿。")
		"exhibit":
			if r.has("west_rack"):
				g.timeline.insert(2,"李佳|怎么又是这么长一张纸。咱班借书证上罚的那两毛，是不是你俩欠的？")
		"camera":
			if r.has("pinhole"):
				g.timeline.insert(1,"周远|这回我来按快门。你站里边点，眼睛睁开。")
				g.timeline.insert(2,"王杰|拍空台子就行。我刚才站中间了。")
			elif r.has("west_proof"):
				g.timeline.insert(1,"王杰|先给我看一下，拍进来的人得自己点头。上回吃过一回亏。")
		"bib":
			if r.has("relay"):
				g.timeline.append("周远|早知道那天我真跟着你跑了。反正你报上了我的名。")
