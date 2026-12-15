extends SceneTree
# Rebuild only the taskbar icon. Opening typography lives in opening.gd.
const OUT="res://assets/props/"

class Sign extends Control:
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

	func _draw():
		bus()

func _initialize():call_deferred("run")
func run():
	if DisplayServer.get_name()=="headless" or "--photos" not in OS.get_cmdline_user_args():
		quit(1)
		return
	var port=SubViewport.new()
	port.size=Vector2i(256,256)
	port.transparent_bg=true
	port.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(port)
	port.add_child(Sign.new())
	for i in 4:await RenderingServer.frame_post_draw
	var icon=port.get_texture().get_image()
	if icon.save_png(OUT+"Fare.png")!=OK:
		quit(1)
		return
	print("SIGN_READY Fare ",icon.get_size())
	port.queue_free()
	quit()
