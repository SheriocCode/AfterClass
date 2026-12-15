extends RefCounted
# Dial origin at the red hand's pivot. Dial and hands come from the
# same clockface.py movement on both sides of the street.
static func mark(g,parent,p):
	for k in 12:
		var a=k*TAU/12.
		var n=12 if k==0 else k
		g.room.ink(str(n),p.x+sin(a)*.114,p.y+cos(a)*.114,p.z-.022,.032 if n%3==0 else .026,"6c2017" if n==12 else "272f29",.0,.0,parent)
	var mark_name=g.room.ink("双  穗",p.x,p.y+.048,p.z-.022,.021,"743a21",.0,.0,parent)
	mark_name.font=g.ui.press.hand
	g.room.ink("校 验",p.x,p.y-.071,p.z-.022,.013,"64533b",.0,.0,parent)
