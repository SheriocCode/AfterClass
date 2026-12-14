extends RefCounted
# One soft-pencil figure. Feet are pinned during contact. The front and back
# limbs share a pelvis, but knees and elbows bend in opposite directions.
const DARK=Color("202c32")
const CHALK=Color("f2dfaf")
const SUN=Color("e6ac51")
const RED=Color("ce5340")
const NIGHT=Color("263e4e")
const PALE=Color("85b9ab")

static func line(u,pts,w,c):
	u.draw_polyline(PackedVector2Array(pts),c,w,true)

static func disk(u,p,r,c):
	u.draw_circle(p,r,c,true,-1.,true)

static func fill(u,pts,c):
	u.draw_colored_polygon(PackedVector2Array(pts),c)

static func limb(u,a,b,width,inside,bend):
	var v=b-a
	var mid=(a+b)*.5
	var joint=mid+v.orthogonal().normalized()*bend
	var pts=[a,joint,b]
	line(u,pts,width+3.,DARK)
	disk(u,joint,width*.5+1.38,DARK)
	line(u,pts,width,inside)
	disk(u,joint,width*.5,inside)
	line(u,[a+Vector2(2,-1),joint+Vector2(2,0),b+Vector2(1,0)],1.37,CHALK)

static func leg(u,base,t,leap,run,back,clothes):
	var p=fposmod(t+(.5 if back else 0.),1.)
	var travel=clampf((p-.31)/.69,0.,1.)
	# Eleven frames of contact followed by heel recovery and a forward swing.
	var x=lerpf(15.5,-16.,p/.31) if p<=.31 else lerpf(-16.,15.5,smoothstep(0.,1.,travel))
	var height=17.*sin(PI*travel)*(.998-.437*cos(PI*travel+.92))
	var foot=Vector2(x,-3.61-height)
	var poised=Vector2(-5 if back else 5,-3.52)
	foot=poised.lerp(foot,run)
	foot=foot.lerp(Vector2(-24.,-18.) if back else Vector2(14.,-10.),leap)
	var bend=sqrt(maxf(1.,20.35*20.35-.25*base.distance_squared_to(foot)))
	limb(u,base,foot,7.2,clothes.darkened(.24) if back else clothes,bend)
	var toe=foot+Vector2(6.,.77).rotated((.27 if back else -.24)*leap)
	line(u,[foot-Vector2(2,0),toe],6.67,DARK)
	line(u,[foot-Vector2(1,0),toe],4.16,CHALK)
	line(u,[foot+Vector2(-2,2),toe+Vector2(0,2)],1.21,SUN)

static func draw(u,p,s,cycle,leap,run,friend=false,fall=.0,backwards=false):
	var phase=floor(cycle*18.)/18.
	var swing=sin(TAU*phase-.14)
	var jump=smoothstep(0.,.663,leap)
	var bob=(.5+.5*sin(phase*TAU*2.-.2))*run
	var foot=Vector2(0,-37.+3.23*bob+fall*14.+3.*jump)
	var crown=foot+Vector2(3.+run*3.+.68*bob+fall*3.,-20.+fall*3.)
	var color=Color("465269") if friend else NIGHT
	var bag=RED if friend else SUN
	if backwards:s=-s
	u.draw_set_transform(p,fall*.36,Vector2(s,abs(s)))
	var left=Vector2(-18.*swing*run+4.1,12.5-7.*run*absf(swing))
	limb(u,crown-Vector2(2,-2),crown+left,6.45,color.darkened(.11),-8.)
	disk(u,crown+left,3.47,CHALK)
	leg(u,foot,phase,jump,run,true,color)
	leg(u,foot,phase,jump,run,false,color)
	# A loose jacket and a rucksack that trails the shoulders on takeoff.
	fill(u,[crown+Vector2(-10,1),crown+Vector2(7,0),crown+Vector2(10,6),foot+Vector2(8,4),foot+Vector2(-12,3)],DARK)
	fill(u,[crown+Vector2(-8,0),crown+Vector2(6,0),crown+Vector2(8,6),foot+Vector2(6,1),foot+Vector2(-10,0)],color)
	line(u,[crown+Vector2(6,9),crown+Vector2(-8,8)],2.62,CHALK)
	line(u,[foot+Vector2(-9,0),foot+Vector2(6,1)],1.33,PALE)
	var pack=crown+Vector2(-13.-run*2.,10.-bob*2.+3.*jump)
	var a=pack+Vector2(-3.51,7.9)
	var b=pack+Vector2(1.6,-8.82)
	line(u,[a,b],13.76,DARK)
	line(u,[a,b],10.253,bag)
	disk(u,b,5.,bag)
	line(u,[pack+Vector2(-5,-3),pack+Vector2(4,0)],1.986,CHALK)
	line(u,[a+Vector2(-4,-4),a+Vector2(3,-2)],2.6,bag.darkened(.19))
	var face=crown+Vector2(2.,-9.)
	disk(u,face,12.76,DARK)
	disk(u,face+Vector2(1.5,.8),10.35,CHALK)
	disk(u,face+Vector2(7,2),1.37,DARK)
	disk(u,face+Vector2(0,4.73),1.87,Color("d98d68"))
	fill(u,[face+Vector2(-12.,1.),face+Vector2(-9,-10),face+Vector2(3,-12),face+Vector2(11,-6),face+Vector2(13,-2),face+Vector2(3,-3),face+Vector2(4,1),face+Vector2(-2,-1),face+Vector2(-5,9),face+Vector2(-12,7)],DARK)
	if friend:
		disk(u,face+Vector2(-11,-6),5.1,DARK)
		disk(u,face+Vector2(-18,1+2.*swing),5.3,DARK)
		line(u,[face+Vector2(-15,-2),face+Vector2(-22,6+swing*4.)],4.3,DARK)
		line(u,[face+Vector2(-6,-5),face+Vector2(-2,-8)],2.42,SUN)
	else:line(u,[face+Vector2(-11,-1),face+Vector2(-3,-6),face+Vector2(9,-8)],1.35,PALE)
	var wind=4.74*sin(phase*TAU*2.)*run
	line(u,[crown+Vector2(6,0),crown+Vector2(-3,1),crown+Vector2(-14,-2),crown+Vector2(-23,-1+wind),crown+Vector2(-30,3+wind+5*(1-run))],3.59,RED)
	var palm=crown+Vector2(4.1+17.*run*swing,15.-12.*run*absf(swing)).lerp(Vector2(14,-9),jump)
	limb(u,crown,palm,6.8,color,-7.3)
	disk(u,palm,4.19,DARK)
	disk(u,palm,2.92,CHALK)
	u.draw_set_transform(Vector2.ZERO)
