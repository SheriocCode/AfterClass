extends SceneTree
# Draw the enamel route number and a two-ink night bus directly with Godot.
# Both PNGs are read as bytes before the editor's import service is available.
const Mark=preload("res://scripts/ui/edition.gd")
const OUT="res://assets/props/"

class Sign extends Control:
	var press=Mark.new()
	var icon=false
	const AIR=Color("10272b")
	const PAPER=Color("efe0b6")
	const WATER=Color("8cafa0")
	const JADE=Color("38736c")
	const TEAL=Color("163f41")
	const STOP=Color("c14a2e")
	const HONEY=Color("ffcb76")

	func line(x,y,u,v,color,w=2.):
		draw_line(Vector2(x,y),Vector2(u,v),color,w,true)
	func ring(x,y,r,color,w=-1.):
		draw_circle(Vector2(x,y),r,color,w<0.,w,true)
	func block(x,y,w,h,color):
		draw_rect(Rect2(x,y,w,h),color)
	func polygon(points,c):
		var poly=PackedVector2Array()
		for i in range(0,points.size(),2):poly.append(Vector2(points[i],points[i+1]))
		draw_colored_polygon(poly,c)
	func fly(x,y,k,c):
		var pts=PackedVector2Array()
		for j in range(11):
			var t=j*.2-1.
			pts.append(Vector2(x+t*k,y+k*(cos(t*2.53)*.178+.11*t)))
		draw_polyline(pts,c,maxf(1.7,k*.208),true)
	func bus():
		ring(128,128,125,AIR)
		ring(128,128,119,PAPER)
		ring(128,128,111,JADE)
		ring(165,79,51,STOP)
		for j in range(4):
			line(132,89+9*j,202-3*j,89+9*j,HONEY,2.4)
		# Luggage rack, rear-view mirrors and the slightly tapered split glass.
		block(94,47,67,12,TEAL)
		polygon([66,58,188,58,201,75,207,177,200,196,56,196,49,177,55,75],AIR)
		polygon([65,84,187,84,194,147,59,147],WATER)
		polygon([69,88,126,88,126,139,63,139],TEAL)
		polygon([134,88,184,88,190,139,134,139],TEAL)
		for j in range(4):
			var x=69+31*j
			if j>1:x+=4
			block(x,121,19,12,PAPER if j!=1 else HONEY)
		block(87,65,80,12,HONEY)
		block(98,65,6,12,TEAL)
		block(144,65,5,12,TEAL)
		for s in [-1,1]:
			line(128+s*68,91,128+s*90,98,PAPER,6.)
			block(121+s*90,97,14,23,AIR)
			block(115+s*54,187,26,24,AIR)
		block(54,149,148,37,PAPER)
		block(54,150,148,7,STOP)
		block(81,185,95,5,WATER)
		for x in [73,182]:
			ring(x,172,10,TEAL)
			ring(x,172,6,HONEY)
		block(103,165,50,13,TEAL)
		block(112,166,31,10,HONEY)
		fly(80,41,14,PAPER)
		fly(104,30,7,PAPER)

	func paper_print():
		var rng=RandomNumberGenerator.new()
		rng.seed=71930
		block(0,0,840,440,AIR)
		var copper=Color("cb5938")
		# A pair of hurrying swallows, a thin moon and the pale window in
		# the old school. Carry the red of the bus ticket into the sky.
		ring(581,176,65,copper)
		for i in range(12):
			var y=168.+5.1*i
			line(511.,y,653.,y,AIR,1.+i*.17)
		for i in range(3):
			var pts=PackedVector2Array()
			for j in range(122):
				var x=119.+j*5.
				var y=193.-sin(x*.036+1.521*i)*8.-cos(x*.014+2.18*i)*10.+8.*i+rng.randf_range(-1.76,1.61)
				y=lerpf(232.,y,smoothstep(0.,17.,j)*smoothstep(0.,21.,121.-j))
				pts.append(Vector2(x,y))
			pts.append(Vector2(724,263))
			pts.append(Vector2(119,263))
			draw_colored_polygon(pts,[Color("235055"),Color("326260"),Color("50807a")][i])
		block(119,232,605,32,AIR)
		for j in range(71):
			var x=134.+j*7.9
			if j>18 and j<43:continue
			if rng.randf()<.364:continue
			var h=rng.randf_range(7.,24.)
			block(x,232.-h,8.,h,TEAL)
			if rng.randf()<.48:block(x+3.,235.-h,1.73,2.27,HONEY)
		for i in range(11):
			var x=[157,166,184,229,295,343,354,544,595,611,674][i]
			var h=rng.randf_range(29.,67.)
			var pts=PackedVector2Array()
			for j in range(34):
				var t=(j+.1)/33.2
				var width=rng.randf_range(.77,1.05)*pow(maxf(.0,sin(t*PI)),.64)*8.3
				pts.append(Vector2(x-width,232.-h*t))
				pts.insert(0,Vector2(x+width,232.-h*t))
			draw_colored_polygon(pts,TEAL if i%3 else AIR)
			line(x,232,x,231-h*.79,Color("71917f"),1.53)
		for segment in [[193.,86.,206.,137.],[399.,78.,220.,151.],[619.,64.,92.,133.]]:
			var x=segment[0]
			var reach=segment[2]
			var delta=14. if x==193. else (-18. if x==399. else 12.)
			var y=segment[3]
			line(x,232,x,y,WATER,2.74)
			if x==619.:continue
			line(x-11,y+8,x+13,y+8,WATER,2.)
			for j in range(4):
				line(x-9.+j*6.,y+4,x-9.+j*6.,y+8,WATER,1.8)
			for i in range(2):
				var pts=PackedVector2Array()
				for j in range(46):
					var t=j/45.
					pts.append(Vector2(x-9.+i*12+reach*t,y+7.+sin(t*PI)*(segment[1]*(.214 if x==399. else .237)+i*3.7)+delta*t))
				draw_polyline(pts,WATER,1.2,true)
		# School roof and stair clock, facing the stop.
		block(243,187,78,45,WATER)
		for y in [190.,201.,212.]:
			for j in range(6):
				block(248.+j*12,y,7,8,AIR if j!=3 or y!=201. else HONEY)
		block(277,175,20.,57.,TEAL)
		ring(287,185,6,PAPER)
		line(287,180,287,186,TEAL,1.3)
		line(287,185,291,186,TEAL,1.3)
		# The long side window has one light left on.
		polygon([377,191,382,183,486,183,499,190,507,223,376,223],PAPER)
		block(388,178,47,5,JADE)
		block(377,211,126,8,STOP)
		for j in range(8):
			block(381.+j*13.1,190,11.5,17,TEAL)
			if j==1:block(382.+j*13.1,191,9.,13,HONEY)
		polygon([486,190,497,192,502,207,486,207],TEAL)
		block(460,190,10.,32,AIR)
		block(463,192,5.,23,JADE)
		block(481,185,11.,4.,STOP)
		line(500,215,507,215,HONEY,4.)
		for x in [397.,484.]:
			ring(x,222,11,AIR)
			ring(x,222,7,WATER)
			ring(x,222,4,TEAL)
		line(118,233,720,233,PAPER,1.6)
		for i in range(78):
			var x=rng.randf_range(129.,716.)
			var y=rng.randf_range(236.,246.)
			line(x,y,x+rng.randf_range(2.,17.),y,Color(JADE,.51),1.4)
		for k in range(3):fly(281.+k*23,112.-k*9.+k%2*6.,11.-k*1.42,PAPER)
		press.print_ink(self,"07",Vector2(431,137),61,PAPER,press.sign,1)
		press.print_ink(self,"北 城 客 运",Vector2(430,70),16,WATER,press.hand,1)
		press.print_ink(self,"和  平  街",Vector2(381,301),32,PAPER,press.hand,2)
		press.print_ink(self,"末  班  车",Vector2(482,301),32,PAPER,press.hand,0)
		ring(431,290,13,STOP)
		ring(431,290,6,HONEY)
		press.print_ink(self,"1 9   :   3 0",Vector2(431,345),19,WATER,press.mono,1)

	func _draw():
		if icon:bus()
		else:paper_print()

func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless" or "--photos" not in OS.get_cmdline_user_args():
		quit(1)
		return
	for piece in ["NightBus","Fare"]:
		var port=SubViewport.new()
		port.size=Vector2i(256,256) if piece=="Fare" else Vector2i(840,440)
		port.transparent_bg=piece=="Fare"
		port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(port)
		var sign=Sign.new()
		sign.icon=port.transparent_bg
		port.add_child(sign)
		for i in 4:await RenderingServer.frame_post_draw
		var print_image=port.get_texture().get_image()
		if piece=="NightBus":print_image.convert(Image.FORMAT_RGB8)
		if print_image.save_png(OUT+piece+".png")!=OK:
			quit(1)
			return
		print("SIGN_READY ",piece," ",print_image.get_size())
		port.queue_free()
	quit()
