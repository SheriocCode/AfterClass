extends RefCounted
# Pen paths are in the writer's own 100-unit square. The name on the school
# form and the two columns on the sketch are arranged by hand, not typeset.
const DAD=Color("173664")
const SON=Color("283f65")
const MAN=Color("653f37")
const STROKES={
	"远":[[13,10,18,13,24,21],[40,18,52,18,78,13],[32,38,59,35,86,30],
		[51,36,49,48,42,61,30,71],[68,34,64,57,65,64,70,66,84,64,88,53],
		[5,46,22,42,17,55,22,61,18,73,9,82],[5,85,22,73,30,73,58,80,86,82,102,79]],
	"万":[[6,23,29,22,93,13],[43,43,75,36,70,60,60,83,55,89,42,78],
		[49,20,45,35,37,54,27,68,6,84]],
	"平":[[13,12,46,10,89,5],[19,25,23,30,29,41],[80,20,73,31,63,39],
		[3,53,15,53,73,45,98,44],[51,11,49,55,50,81,49,105]],
	"然":[[29,4,20,18,6,29],[20,17,48,12,42,31,29,52,5,68],[21,25,32,32],
		[11,34,25,44],[47,29,93,23],[67,2,62,28,55,45,36,63],[67,27,78,47,96,60],
		[79,6,87,13],[17,75,8,90],[34,73,41,87],[54,70,64,86],[77,68,93,84]],
	"陈":[[9,14,13,42,12,96],[9,15,33,11,23,34,32,47,31,58,21,61],
		[35,25,89,18],[63,3,43,48,92,40],[68,31,67,79,65,91,51,83],
		[49,58,41,69,31,78],[80,56,91,70]],
	"满":[[10,10,22,18],[4,37,17,43],[12,82,23,57],[28,22,91,15],[45,7,47,28],
		[75,3,70,26],[26,38,93,31],[31,49,33,93],[32,51,90,45,91,86,89,92,78,87],
		[53,37,50,63,39,80],[50,63,58,74],[72,35,69,61,60,80],[69,61,82,76]]
}

static func circle(c,at,ink,scale=Vector2.ONE):
	var ring=PackedVector2Array()
	for n in 54:
		var a=.36+n*.132
		var q=Vector2(67.*cos(a)+n*.127-5,39.*sin(a)-12.*cos(a)-2.2*cos(3.*a))
		ring.append(at+q*scale)
	c.draw_polyline(ring,ink,5.*scale.y,true)

# Draw only as far as the nib has travelled. A short dot and a long downward
# stroke get different amounts of time, including the last stroke of 平.
static func pen(c,letter,origin,size,lean,ink,weight,progress=1.):
	if progress<=0.:return
	var glyph=STROKES[letter]
	var count=0
	for path in glyph:count+=(path.size()>>1)-1
	var left=progress*count
	for path in glyph:
		var line=PackedVector2Array()
		for i in range(0,path.size(),2):
			var pt=Vector2(path[i]+(50.-path[i+1])*lean,path[i+1]-path[i]*lean*.48)
			var pos=origin+pt*size*.01
			if i:
				if left<1.:pos=line[-1].lerp(pos,left)
				left-=1.
			line.append(pos)
			if left<=0.:break
		var width=weight*(1.06 if path.size()>6 else .93)
		c.draw_polyline(line,ink,width,true)
		c.draw_circle(line[0],width*.52,ink,true,-1.,true)
		if left<=0.:return

static func report(c,stage,t):
	if not stage:return
	circle(c,Vector2(1244,118),Color("a43b28"),Vector2(1.68,1.37))
	if stage<2:return
	# He wrote the name of the person he came for first. He tries to rub
	# it out. The upper half of his 平 fits, but the tail doesn't.
	var wrong=Color("234671",.94 if stage==2 else .71)
	pen(c,"远",Vector2(785,509),118.,.17,wrong,6.4)
	pen(c,"然",Vector2(975,492),117.,.17,wrong,6.2)
	if stage<3:return
	for i in 12:
		var tip=Vector2(771+i*3.,574+i*3.)
		c.draw_line(tip,tip+Vector2(229.-i*6, -41.+2.*i),Color("32466919"),2.+i*.39,true)
	pen(c,"远",Vector2(491,461),139.,.11,DAD,7.,clampf(t/.39,0.,1.))
	pen(c,"万",Vector2(639,463),134.,.16,DAD,7.6,clampf((t-.39)/.19,0.,1.))
	pen(c,"平",Vector2(824,447),201.,.09,DAD,7.3,clampf((t-.58)/.42,0.,1.))

# Coordinates are relative to the original 768 x 542 charcoal page, so the
# same two hands are visible on the sheet in April and on the windowsill.
static func byline(c,corner,k,stage,t=1.):
	var row=t if stage==1 else 1.
	pen(c,"远",corner+Vector2(580,419)*k,45.*k,.21,SON,2.67*k,minf(1.,row*2.))
	pen(c,"陈",corner+Vector2(625,412)*k,39.*k,.015,MAN,2.22*k,maxf(0.,row*2.-1.))
	if stage<2:return
	pen(c,"然",corner+Vector2(578,468)*k,43.*k,.18,SON,2.51*k,minf(1.,t*2.))
	pen(c,"满",corner+Vector2(626,459)*k,37.*k,-.02,MAN,2.1*k,maxf(0.,t*2.-1.))
