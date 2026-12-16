extends RefCounted
# The optional stall shares the square with the photo. Nothing is gated by
# money, selling, finding all the notes or correcting the scale.
const Stand=preload("res://scripts/world/salvage.gd")
const TARGETS={
	"books":[Vector3(99.276,1.074,-.82),"称一称书包里的书","",2.48],
	"borrower":[Vector3(100.43,.356,-.613),"看看纸箱里的书","",1.672],
	"hemp":[Vector3(98.329,.624,-.896),"看捆书的带子","",1.831]}
const LINES={
	"books":["收书的阿姨|先自己翻翻。上回有个娃把家门钥匙给卖了。","远然|这三本都能卖吗？",
		"收书的阿姨|嗯。要卖的搁秤上，不卖的拿回去。","!on_scale"],
	"borrower":["纸箱|留给下届。自己挑。","远然|书脊上写了七八个名字，没一个是我们这届的。",
		"收书的阿姨|那本别动，底下压东西呢。","远然|一本刚发的《暑假作业》。封面上是她儿子的名字。",
		"收书的阿姨|叫他坐我旁边写点儿。人到后头打乒乓球去了。"],
	"hemp":["远然|捆书用的全是鞋带。","收书的阿姨|后头有个卖鞋的。给孩子换上松紧带，原来的就都给我了。",
		"远然|这两根，怎么一长一短？","收书的阿姨|他妈给系的。他就站在那儿，也不低头。"]}
var stand=Stand.new()
var scales=preload("res://scripts/play/scale.gd").new()
var minute=0.
var called=false

func offer(g,ids):
	if g.phase not in ["camera","goodbye"]:return
	for k in TARGETS:
		if k=="books":
			if not g.read.get("paper_bill",false):ids.append(k)
		elif not g.read.has(k):ids.append(k)

func walk(g,dt):
	if called or g.phase not in ["camera","goodbye"] or g.ui.caption!="" or g.focusing or g.read.has("books"):return
	minute+=dt
	var dx=absf(g.player.position.x-Stand.HOME.x)
	if minute>2. and (dx<2.72 or minute>9.5):
		called=true
		g.snd.fx("paper",-12,.79,TARGETS.books[0])
		if g.ui.hint_time<.5:g.ui.tip("站牌旁边有人喊，收旧书，八毛一斤。",4.51)

func recall(g,id):
	var r=g.read
	if id=="books" and r.has("paper_wait"):
		g.timeline=["收书的阿姨|还搁这儿呢，你看。","!on_scale"]
	if not r.has("paper_bill"):return
	var on=r.get("paper_sold",[])
	if id=="goodbye" and r.get("paper_seen",0)&4:
		var says=["远然|听力题最后那个 D，你后添的吧。","陈小满|你还留着啊？"]
		if 2 in on:says+=["远然|刚卖。连着前头两百道选择题。","陈小满|卖了多少钱？","远然|那本六毛。","陈小满|行。欠我三毛。"]
		else:says+=["远然|我选的 D。","陈小满|那道我没念完。","远然|嗯？","陈小满|下边还有，等谁。"]
		# Keep the exit line by the shutter. This is a chance to talk,
		# before either person feels obliged to say goodbye.
		var n=g.scenario.anchor(g.timeline,"still_drawing")
		g.timeline=g.timeline.slice(0,n)+says+g.timeline.slice(n)
	if id=="lastdesk":
		var lines=[]
		if r.get("paper_torn",false):
			lines=["远然|我用那一条窄纸当了四年书签。","远然|陈科、乔丹、李想、陈小满。书翻得多了，有几个字浅了。"]
		elif 1 in on:
			lines=["远然|抽屉里还有份一模一样的表。那天卖出去的，右下角沾了醋。","远然|这张也有。"]
		elif r.get("paper_seen",0)&2:
			lines=["远然|这回我把那张表竖着叠了两下，只剩中间一栏。刚好够当张通讯录。"]
		if not lines.is_empty():g.timeline=g.timeline.slice(0,1)+lines+g.timeline.slice(1)

func receipt(g):
	var on=g.read.paper_sold
	var lines=[]
	if on.is_empty():lines=["远然|我合上包，拉了两次才拉好。","收书的阿姨|我就知道。你刚来的时候，两只手托着包底儿。"]
	else:
		lines=["收书的阿姨|"+scales.spoken()+"。这个小票拿不拿？","远然|拿。"]
		if on.size()==3:lines+=["远然|书包往肩上一甩，拉链头抽了我一下。"]
		else:lines+=["收书的阿姨|帮忙把书摞摞好。","远然|书摞齐了，最上头那一本自己往下滑。"]
	if g.read.get("paper_torn"):
		lines+=["收书的阿姨|这一溜名字你拿好，风大。","远然|我把它缠在食指上。最里面是我的名字。"]
	elif 1 in on:
		lines+=["收书的阿姨|表上有名字啊。","远然|我刚想伸手拿回来，她已经把那页折进去了。"]
	if 0 in on:lines+=["田昊|我那道斜面题，你看了没？","远然|你说书给我了，随我处置。","田昊|哦。那就好。昨天我又算了一遍，给你画反了。"]
	return lines
