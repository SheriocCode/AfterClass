extends RefCounted
# A quiet length of time, controlled entirely by when the player lifts the cup.
# No countdown and no failed state. X leaves the water until the next visit.
const Bank=preload("res://scripts/world/high_bank.gd")
const FROM=Bank.P+Bank.MUG+Vector3(.916,.576,.248)
const LOOK=Bank.P+Bank.MUG+Vector3(-.13,.08,-.042)
const NOTES=[
	"陈小满|声儿不对。水打到把儿上了。",
	"陈小满|第一声。",
	"远然|你连这个也数？",
	"陈小满|我妈下夜班。我在里屋数漏雨的声儿。",
	"陈小满|她说从桥头走回来，只用数到一百。",
	"远然|真数到一百了呢？",
	"陈小满|九十八，九十九，九十九……",
	"陈小满|等她推门了，我才喊一百。"]
var bank
var view
var aim=.0
var pour=.0
var drag=false
var last=0
var was=.0
var notice=.0

func begin(g):
	bank=g.north.land.bank
	view=g.eye
	bank.at_mug=true
	last=bank.sip
	bank.falling=.0
	was=bank.off
	pour=.0
	notice=.0
	aim=bank.off
	drag=false
	g.orchard.focus(g,FROM,LOOK,42.)
	g.ui.game=self
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	drag=false

func finish(g):
	if pour>.0:
		g.read["grove_water"]=bank.sip
		g.read.erase("grove_jug")
		g.read["grove_cup"]=true
	else:
		if bank.sip>0:g.read["grove_jug"]=bank.sip
		g.read.erase("grove_cup")
	bank.reset_mug(g.read)
	g.orchard.back(g)
	bank=null
	view=null
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if pour>.0:g.play_lines("grove_soil")
	else:
		g.timeline=[]
		g.advance()

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
		finish(g)
		return
	if pour>.0:return
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:drag=false
	if click or (e is InputEventMouseMotion and drag):
		drag=true
		var d=view.project_ray_normal(e.position)
		var p=view.project_ray_origin(e.position)-Bank.P-Bank.MUG
		if absf(d.x)>.01:aim=p.z-d.z*p.x/d.x
	match k:
		KEY_LEFT,KEY_A:aim+=.045
		KEY_RIGHT,KEY_D:aim-=.045
		KEY_F:aim=.0
		KEY_SPACE,KEY_ENTER,KEY_E:
			if bank.sip>0:
				pour=.001
				drag=false
			else:
				notice=1.276
				aim=.0
	aim=clampf(aim,-.17,.177)

func step(g,dt):
	notice=maxf(.0,notice-dt)
	if pour>.0:
		var before=pour
		pour+=dt
		bank.off=move_toward(bank.off,.0,dt*1.8)
		bank.spill(pour)
		if before<1.137 and pour>=1.137:g.snd.fx("paddle",-13.,.836)
		if before<2.436 and pour>=2.436:g.snd.fx("tin",-16.,.867)
		if pour>=2.648:finish(g)
	else:
		bank.off=move_toward(bank.off,aim,dt*.543)
		if (was+.014)*(bank.off+.014)<=.0 and absf(was+.014)>.009:g.snd.fx("tin",-26.,.939)
		was=bank.off
		if last!=bank.sip:
			last=bank.sip
			var pair=NOTES[last].split("|")
			g.ui.remember(pair[0],pair[1])

func draw(u):
	if pour>.0:return
	var w=u.size.x
	var h=u.size.y
	var title=NOTES[bank.sip].replace("|","    ")
	if notice>.0:title="等头一滴落下。"
	elif bank.sip==0 and absf(bank.off+.014)<.085:title="陈小满    先别出声。"
	elif bank.sip==0 and bank.off>.0:title="陈小满    过啦。再回来一点。"
	var keys="左右挪缸子，或用鼠标拖       F   对准        X   留在这儿"
	if bank.sip>0:keys="空格   端去浇树         X   搁着，下次再来"
	u.draw_texture_rect(u.grad,Rect2(.0,h-159.,w,162.),false,Color(1.,1.,1.,.838))
	u.press.print_ink(u,title,Vector2(w*.5,h-76.),28 if u.large else 25,Color("ffedc9"),u.press.hand,1,3,w*.92)
	u.press.print_ink(u,keys,Vector2(w*.5,h-31.),23 if u.large else 21,Color("e3e4d3"),u.press.hand,1,3,w*.91)
