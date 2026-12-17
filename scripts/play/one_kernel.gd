extends "res://scripts/play/bakery_act.gd"
# One sugared nut can fall either side, or back into the paper. No score.
const LOOK=Site.TEA+Vector3.UP*.116
const FROM=Vector3(2.659,1.463,1.643)
var move=.0
var held=false
var by_mouse=false
var bias=.0
var aim=.0
var sound=false

static func valid(r):
	if r.has("batch_piece")!=r.has("batch_bias"):return false
	if not r.has("batch_piece"):return true
	return r.batch_bias is int and r.batch_bias>=-100 and r.batch_bias<=100 and r.batch_piece==side(r.batch_bias)

static func side(n):
	if n< -28:return "hers"
	if n>28:return "mine"
	return "paper"

func begin(g):
	open(g,FROM,LOOK,44.)
	move=.0
	aim=.0
	bias=.0
	held=false
	by_mouse=false
	sound=false
	site.tear(.0,.0)

func cancel_press():
	super()
	held=false
	by_mouse=false

func finish(g,ok):
	if ok:
		g.read["batch_bias"]=roundi(bias*100.)
		g.read["batch_piece"]=side(g.read.batch_bias)
		g.read["batch_crumb"]=true
		site.tear(1.,bias)
	else:
		g.read.erase("batch_crumb")
		site.tear(.0,.0)
	close(g,"batch_crack" if ok else "")

func input(g,e,k,click):
	if stop(e,k):
		finish(g,move>=.473)
		return
	if move>=.473:return
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:aim=-.91 if k in [KEY_LEFT,KEY_A] else .91
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:aim=.0
	if k in [KEY_E,KEY_ENTER,KEY_F]:assisting=true
	if k==KEY_SPACE:held=true
	if click:
		by_mouse=true
		held=true
	if (e is InputEventMouseMotion and by_mouse) or click:
		aim=clampf((e.position.x/g.ui.size.x-.5)*4.85,-1.,1.)
	if e is InputEventKey and not e.pressed and e.keycode==KEY_SPACE:held=false
	if e is InputEventMouseButton and not e.pressed:
		held=false
		by_mouse=false

func step(g,dt):
	age+=dt
	if move<.473:
		bias=move_toward(bias,aim,dt*3.5)
		if held or assisting:move=minf(.48,move+dt*.342)
		else:move=maxf(.0,move-dt*.173)
		if not sound and move>=.152:
			sound=true
			g.snd.fx("fluted",-14.,.879)
	else:
		if completing==.0:g.snd.fx("fluted",-11.,1.282)
		completing+=dt
		move=minf(1.,move+dt*1.037)
		if completing>1.281:
			finish(g,true)
			return
	site.tear(move,bias)

func draw(u):
	if completing>.0:return
	var p=eye.unproject_position(Site.P+Site.TEA+Vector3(bias*.173,.04,.196))
	arrow(u,p+Vector2(.0,14.),Vector2.UP,Color("f9e4ac"))
	var saying="中间这一颗，掉下来接不接？"
	match side(roundi(bias*100.)):
		"hers":saying="小满，手伸出来。"
		"mine":saying="我接着呢。松手。"
	words(u,saying,"←  她那边      ↓  留在纸上      →  我这边        按住空格或鼠标掰开       E  一起掰       X  放下")
