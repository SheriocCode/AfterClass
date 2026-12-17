extends RefCounted
const TARGETS={
	"erase":[Vector3(-.024,1.91,-4.721),"拿起板擦","讲台旁，擦掉前黑板上那行作文题",2.785],
	"exhibit":[Vector3(.062,1.853,4.603),"取下最后一张画","去后黑板看看，正中间只剩下一张画了",2.432],
	"stapler":[Vector3(2.12,1.167,-2.14),"把画递给小满","靠门第一排，小满在给作业本钉封皮",2.112]
}
const LINES={
	"erase":["!paper","远然|黑板上还留着上一届的粉笔印儿。",
	"陈小满|你擦中间。我擦边上。","!wipe","陈小满|行了。右边别动，我明天还想看一眼。","远然|值日生，陈小满、远然。",
	"!faint","远然|远然后面，好像还有个数。","陈小满|哪儿啊？","!pavilion_day",
	"陈小满|我在长亭那儿等你。记得跟阿姨要两个瓶盖！"],
	"exhibit":["!seen","远然|期中考试前一天。老师让我们把墙上带字的东西全摘下来。",
	"李佳|这张归你。一直藏在板报底下，差点叫我撕了。","!old_study",
	"远然|角上那两道杠，一长一短。她说借两天，借了快半年。","李佳|你俩画的啊？",
	"远然|算是吧。","李佳|那我给谁发奖状去？","远然|啊？","李佳|逗你的。这么经不起逗。",
	"李佳|她在第一排。你自己去问她。","!unpin"],
	"stapler":["!close_seat","远然|喏，李佳叫我拿给你。她说这是咱俩的。",
	"陈小满|干吗拿给我？我都给你压平了。","远然|我想问你，后来还去画室吗？",
	"陈小满|去。现在我坐七路。大爷还问过你，问那个撕报纸的小伙子怎么不来了。",
	"远然|明明是他自己撕的。","陈小满|我也这么说。","!staple",
	"陈小满|别动，钉歪了。","远然|她从我手里抽走订书机，用指甲把卡住的那根针拨了出来。",
	"!pass_sketch","陈小满|那个，校刊还收画。我拿这张去投好不好？","远然|不一定能登吧。",
	"!read_corner","陈小满|嗯。你想怎么署名？",
	["把咱俩的名字都写上。","就留这一长一短，咱俩认得。","together","two_marks"]],
	"together":["!both_names","陈小满|那你写你的，我写我的。","!surname_row","远然|我在右下角写了个远字。她挨着写了个陈。",
	"陈小满|哎，写岔了。我还以为你写竖的呢。","!finish_names","远然|远陈。然满。","陈小满|不许念。","!last_period"],
	"two_marks":["陈小满|行。编辑要是问，我就说这是个笔名。",
	"远然|怎么念？","陈小满|筷子。","远然|哪有一长一短的筷子。","陈小满|我家就有。","!last_period"],
	"period":["!release","值班老师|最后一遍提醒，考场里不能留个人物品。","!last_bell",
	"远然|那天我把课桌上的书全抱回了家。","远然|走到楼下，才想起来书包还挂在钩子上。",
	"!shop_entry"],
	"after_may":["!july_day","!north_summer"],
	"september":["!dorm_day","远然|开学第三周，雨从下午一直下到晚自习。爸刚出车间，让我等他一会儿。",
	"田昊|进来呀。通校生没见过上下铺？","远然|你们怎么不开灯？",
	"王杰|小满给校刊剪了条鱼，咱们借来演电影。票钱一人一颗糖。","田昊|你爸来了我叫你。"]
}
var rows=preload("res://scripts/world/two_rows.gd").new()
var exhibit
var first_leaves
var inked
var mark
var binder
var paper
var placecards=[]
var held

func build(g):
	var w=g.room
	mark=w.ink("37",2.421,1.674,-4.713,.086,"ebdbb0")
	mark.hide()
	first_leaves=w.module("FirstLeaves",Vector3.ZERO,w)
	first_leaves.hide()
	exhibit=w.pivot(Vector3(.046,1.866,4.653))
	exhibit.rotation.y=PI
	w.module("Pinboard",Vector3.ZERO,exhibit)
	inked=MeshInstance3D.new()
	inked.mesh=QuadMesh.new()
	inked.mesh.size=Vector2(.773,.544)
	exhibit.add_child(inked)
	inked.position=Vector3(-.004,.016,.032)
	inked.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.ink("高二（三）班    秋季写生",.171,-.304,.029,.025,"675644",0,0,exhibit)
	exhibit.hide()
	binder=w.pivot(Vector3(2.337,.818,-2.572))
	w.box(0,0,0,.041,.011,.134,"3c4741",binder)
	w.box(0,.018,-.015,.024,.021,.104,"727066",binder)
	w.box(0,.031,0,.043,.024,.14,"80302b",binder,Vector3(-.124,0,0))
	binder.hide()
	for i in [-1,1]:
		for j in range(3):
			var tag=w.pivot(Vector3(i*3.192,1.947+j*.296,-4.768))
			w.box(0,0,0,.812,.303,.019,"ddc6a2",tag)
			tag.hide()
			placecards.append(tag)
	print("APRIL_OK")
func read_drawing(png):
	var art=Image.new()
	# Check the PNG signature and big-endian IHDR dimensions before decoding save data.
	var header=PackedByteArray([137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,3,0,0,0,2,30])
	if png is PackedByteArray and png.size()>24 and png.size()<1400000 and png.slice(0,24)==header:
		if art.load_png_from_buffer(png)!=OK or art.get_size()!=Vector2i(768,542): art=Image.new()
	return art

func apply_page(g):
	var art=read_drawing(g.read.get("charcoal"))
	if art.is_empty():
		# An imported December save predates the Saturday lesson.
		var legacy=preload("res://scripts/play/charcoal.gd").new()
		legacy.suggest(false)
		legacy.line([679,464,683,492],.95,3)
		legacy.line([695,453,697,492],.88,3)
		art=legacy.pixels
	paper=StandardMaterial3D.new()
	paper.albedo_texture=ImageTexture.create_from_image(art)
	paper.roughness=.936
	paper.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	inked.material_override=paper
func spring(g):
	var w=g.room
	apply_page(g)
	g.term.scene(g,"newmate")
	w.set_month(4)
	g.ui.date_card=preload("res://scripts/chapters/seasons.gd").caption("spring_day")
	g.ui.date_time=4.
	g.late=true
	w.stub.hide()
	if w.pencil_note: w.pencil_note.hide()
	w.barrier.set_deferred("disabled",false)
	w.tin.hide()
	w.book.hide()
	w.specks.show()
	w.sun.look_at(Vector3(1,-.375,-.222),Vector3.UP)
	w.sun.light_color=Color("ffefc6")
	w.sun.light_energy=.864
	w.env.fog_density=.011
	for light in w.tubes: light.light_energy=.23
	w.fan_setting=1.44
	g.term.set_board("诚 信 应 考","本 考 场    已 清 场","值日生\n────\n李  佳\n远  然")
	g.term.page_date("四月    04","13","星期五","春 季 作 品 展")
	first_leaves.show()
	for tag in placecards: tag.show()
	binder.show()
	exhibit.show()
	g.girl.position=rows.SEAT
	g.girl.rotation.y=PI
	g.girl.following=false
	g.girl.stand(false)
	g.place(Vector3(1.237,0,.987),Vector3(.051,1.827,4.613))
	g.snd.fx("paper",-14,.97)
func event(g,cmd):
	match cmd:
		"wipe":
			g.touch.open(g,"board")
			return true
		"faint":
			mark.show()
			mark.shaded=false
			g.snd.fx("pipe",-18,.643)
			g.ui.lens.set_shader_parameter("fright",.28)
			g.hold_view(Vector3(1.17,0,-3.195),Vector3(2.165,1.84,-4.708),36.)
		"seen":
			g.hold_view(Vector3(.043,0,3.635),Vector3(.055,1.855,4.679),46.)
			g.snd.fx("paper",-13,.86)
		"old_study":
			if g.read.has("drawing_pose"): g.timeline.push_front("远然|头发鼓出来一块。我怎么把她画得跟个小蘑菇似的。")
			else: g.timeline.push_front("远然|我爸那辆车还在。车条倒是一根也没少。")
		"unpin":
			g.focusing=false
			exhibit.hide()
			g.snd.fx("paper")
			g.place(Vector3(1.2,0,3.72),Vector3(2.015,1.198,-2.28))
		"close_seat":
			g.girl.following=true
			g.hold_view(Vector3(1.231,0,-3.258),Vector3(2.118,1.052,-2.22),46.)
		"staple":
			g.girl.following=false
			g.snd.fx("tin",-14,.61)
			rows.staple(g)
		"one_more":
			g.snd.fx("knock",-11.,1.72,binder.global_position)
		"pass_sketch":
			held=preload("res://scripts/world/writing.gd").new()
			g.eye.add_child(held)
			held.install(g,paper.albedo_texture)
			held.write(g,0)
			g.snd.fx("paper",-16,.85)
		"read_corner":held.look(g)
		"both_names":g.read["byline"]=true
		"surname_row","finish_names":
			held.write(g,1 if cmd=="surname_row" else 2)
			g.snd.fx("pencil",-16,1.09 if cmd=="surname_row" else .91)
		"last_period":
			held.put_away()
			held.queue_free()
			held=null
			g.play_lines("period")
			return true
		"last_bell":
			g.snd.fx("bell",-15,.92)
			g.girl.following=true
			g.room.fan_setting=0.
	return false
