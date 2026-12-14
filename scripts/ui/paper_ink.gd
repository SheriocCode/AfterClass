extends RefCounted
# Shared pen strokes for the correction book and the unmarked morning exercise.
# All measurements use the same canvas as the subtitles (1600 x 900).
const RED=Color("9e3830")
const RULE=Color("ac9b76")
const BLUE=Color("25486a")
const DARK=Color("353433")
const TEAL=Color("486f69")

static func ink(ui,words,p,sz=26,c=DARK,center=false,hand=true):
	var f=ui.pen if hand else ui.font
	if center: p.x-=f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5
	ui.draw_string(f,p,words,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
static func paper(ui,r,tone,shadow=true):
	if shadow:
		for i in range(4):
			var f=r.grow(i*2.)
			f.position+=Vector2(3+i,4+i)
			ui.draw_rect(f,Color(.046,.037,.016,.095))
	ui.draw_rect(r,tone)
	ui.draw_texture_rect(ui.grain,r,false,Color(.75,.641,.449,.086))
	ui.draw_rect(r,Color(.42,.349,.24,.28),false,1.,true)
static func line(ui,x,y,r,color=RULE,width=1.):
	ui.draw_line(Vector2(x,y),Vector2(x+r,y),color,width,true)
static func rule(ui,start,delta,c=RULE):
	for j in range(36):
		var uv=Vector2(delta)*j/36.
		var width=Vector2(delta)*.011
		ui.draw_line(start+uv,start+uv+width,c,1.1,true)
static func oval(ui,p,w,h,c=RED,weight=2.1,tilt=-.086):
	var pts=PackedVector2Array()
	for i in range(39):
		var a=TAU*i/36.+1.732
		var u=Vector2(cos(a)*(w*.5+sin(a*2.)*1.466),sin(a)*(h*.5+cos(a*3.)*1.29))
		pts.append(p+u.rotated(tilt))
	ui.draw_polyline(pts,c,weight,true)
static func blue_lid(ui,p,r,red=false):
	var paint=Color("a13a28" if red else "304d71")
	ui.draw_circle(p+Vector2(3,6),r+2,Color(.09,.04,.025,.28))
	for i in 21:
		var a=Vector2.from_angle(i*TAU/21.)
		ui.draw_circle(p+a*r*.953,r*.158,paint.darkened(.3))
	ui.draw_circle(p,r,paint.lightened(.06),true,-1,true)
	ui.draw_circle(p,r*.882,Color("b78c56"),true,-1,true)
	ui.draw_circle(p,r*.817,paint,true,-1,true)
	ui.draw_circle(p,r*.66,Color("e1bf7a"),false,maxf(1.,r*.065),true)
	var pts=PackedVector2Array()
	for j in 10: pts.append(p+Vector2.from_angle(j*PI*.2-1.64)*r*(.512 if j%2==0 else .274))
	ui.draw_colored_polygon(pts,Color("f1d69a"))
	ui.draw_arc(p,r*.821,3.54,4.378,16,Color(1.,.96,.67,.62),1.74,true)
static func tape(ui,p,width,tilt=0.14):
	var pts=PackedVector2Array()
	for s in [-1.,1.]:
		for i in 11:
			var xy=Vector2(width*.5+(i%2)*2.5,-14.+i*2.8)*s
			pts.append(p+xy.rotated(tilt))
	ui.draw_colored_polygon(pts,Color(.864,.778,.545,.52))
	var dx=Vector2(width*.497,0.).rotated(tilt)
	ui.draw_line(p-dx+Vector2(0,13),p+dx+Vector2(0,13),Color(1.,1.,.875,.626),1.5)
static func checkmark(ui,p,scale=1.,color=RED):
	ui.draw_polyline(PackedVector2Array([p+Vector2(-18,0)*scale,p+Vector2(-11,9)*scale,p+Vector2(24,-24)*scale]),color,2.9,true)
