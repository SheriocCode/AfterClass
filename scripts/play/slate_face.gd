extends Control
# Both hands really sit on the slate in the 3D room. The wipe mixes these
# transparent layers in local coordinates. Do not render menus into them.
const NAMES=["李佳","田昊","王杰","陈小满"]
const WANT=["下回的歌，我想自己唱。","六点醒，翻个身，接着睡。","拍全家福，得把我爸也拍上。","想有间铺子。两扇窗，都朝北。"]
const ANSWERS=["建议报本地师范，离家近。","晚自习再延长半小时。","照相馆有我，暂不缺人。","服从调剂，专业不限。"]
const TARGETS=[Vector2(.26,.338),Vector2(.74,.338),Vector2(.26,.728),Vector2(.74,.728)]
const RES=Vector2(1776,592)
var copy=false
var face
var printed
func text(s,at,n,c,font):
	var length=font.get_string_size(s,0,-1,n).x
	draw_string(font,(at-Vector2(length*.5,0.)).round(),s,0,-1,n,c)
func pencil(a,b,hue):
	var path=PackedVector2Array()
	for j in 57:
		var t=j/56.
		path.append(a.lerp(b,t)+Vector2(.72*cos(5.*t),sin(t*9.)*1.45+sin(t*70.3)*.623))
	draw_polyline(path,hue,2.07,true)
func _draw():
	var chalk=Color("efebcf")
	var faded=Color("84bca5")
	text("家　长　意　见" if copy else "等考完了，我想",Vector2(888,73),58,Color("d19c84") if copy else Color("f2d887"),printed if copy else face)
	text("六月二十八",Vector2(179,69),38,faded,face)
	text("星期五",Vector2(1632,69),39,faded,face)
	pencil(Vector2(48,96),Vector2(1729,97),Color(faded,.49))
	pencil(Vector2(887,119),Vector2(888,528),Color(faded,.29))
	for i in 4:
		var at=TARGETS[i]*RES
		draw_set_transform(at,-.017+.008*i if not copy else 0.)
		var tint=Color("d3a493") if copy else [Color("efda98"),Color("a6d9cf"),Color("d1b4dc"),Color("eab4a6")][i]
		var name=NAMES[i]+"家长" if copy else NAMES[i]
		text(name,Vector2(.0,-24),37 if copy else 46,tint,printed if copy else face)
		text(ANSWERS[i] if copy else WANT[i],Vector2(0,52),48 if copy else 49,chalk,printed if copy else face)
		if not copy:
			var a=Vector2(-133 if i!=3 else -196,-39)
			pencil(a-Vector2(38,0),a+Vector2(30,0),Color(tint,.74))
			pencil(-a*Vector2(1,-1)+Vector2(35,0),-a*Vector2(1,-1)-Vector2(32,1),Color(tint,.74))
		draw_set_transform(Vector2.ZERO)
	if not copy:
		# Doodles left in the margin in two colours.
		for i in 2:
			var pt=Vector2(591+i*64,159.-i*11)
			pencil(pt,pt+Vector2(0,43.-i*8),Color("e4b692"))
			draw_circle(pt+Vector2(-8,44.-i*8),10.,Color("e4b692"),false,2.,true)
		for j in 2:
			var pt=Vector2(1170.+j*17.,176.-j*7)
			text("z",pt,24+j*10,Color("bcada0"),face)
	text("交  表  之  前   请  核  对  姓  名" if copy else "值日生   陈小满   远然",Vector2(1518,565),30,Color(chalk,.73),face)
