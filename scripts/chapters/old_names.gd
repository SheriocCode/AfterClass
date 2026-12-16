extends RefCounted
# Old names may exist on either side of the dialogue, and on a saved
# quotation. Never rewrite a file, a photograph, a place key or an actor id.
const EDITION=2
const TOWEL="她给我寄过一条洗过的蓝毛巾。上面绣着吴秋兰三个字，一个走字给我缝成了张小板凳。"
const BEFORE={
	TOWEL:"她给我寄过一条洗过的蓝毛巾。绣着吴秋兰。翻个面，背后是我的「远」，那个走之拖得老长，够坐两个人。",
	"周 建 平":"远 万 平",
	"周建平":"远万平",
	"周 赵 远 满":"远 陈 然 满",
	"周赵远满":"远陈然满",
	"周赵。远满。":"远陈。然满。",
	"个周字。她挨着写了个赵":"个远字。她挨着写了个陈",
	"周      赵":"远      陈",
	"喊的是周还是赵":"喊的是远还是陈",
	"周元":"元然",
	"歪歪的「周」":"歪歪的「远」",
	"许多个周。":"许多个远。",
	"姓周？":"姓远？",
	"讲台上的周老师":"讲台上的远老师",
	"周老师，":"远老师，",
	"周师傅":"远师傅",
	"周父":"远万平",
	"小远":"小然",
	"远远两根":"然然两根",
	"远远。":"然然。",
	"周远":"远然",
	"赵小满":"陈小满",
	"赵 小 满":"陈 小 满",
	"赵爷爷":"陈爷爷",
	"赵记钟表":"陈记钟表",
	"赵 记 钟 表":"陈 记 钟 表",
	"赵建国":"陈建国",
	"赵老师":"陈老师",
	"赵师傅":"陈师傅",
	"赵  吴":"陈  吴",
	"赵的旁边":"陈的旁边",
	"那个赵字":"那个陈字",
	"赵字剩个走":"陈字剩个东",
	"小赵家的":"小陈家的",
	"周 远":"远 然",
	"周  远":"远  然",
	"周   远":"远   然",
	"周    远":"远    然",
	"周　远":"远　然"}

static func translate(s:String,edition=0)->String:
	if edition==1:return s.replace(TOWEL,BEFORE[TOWEL])
	for before in BEFORE:
		if s.contains(before):s=s.replace(before,BEFORE[before])
	return s

static func page(data):
	var edition=data.get("cast",0)
	if edition==EDITION:return
	for row in data.history:
		for side in 2:row[side]=translate(row[side],edition)
	var quote=data.read.get("underline")
	if quote is Array and quote.size()==2:
		for side in 2:
			if quote[side] is String:quote[side]=translate(quote[side],edition)
	data.cast=EDITION
