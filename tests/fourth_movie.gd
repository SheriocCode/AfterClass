extends "res://tests/studio_movie.gd"
# A single visit to Wang Jie's studio. The last click is only his line.

func take(n):
	assert(u.game==g.studio.camera and g.read.get("photo_roll",[]).size()==n-1)
	await skip(68)
	tap(KEY_SPACE)
	for i in 104:
		if not u.game:break
		await physics_frame
	assert(not u.game and g.read.photo_roll.size()==n)
	await read_lines()
	await skip(43)

func visit_yard():
	await read_lines()
	var base=g.studio.P
	await path_to([[.357,-.562]],base)
	await touch("photo_wall")
	await path_to([[-.241,.565]],base)
	await touch("photo_camera")
	await skip(92)
	await take(1)
	await touch("photo_camera")
	await skip(65)
	tap(KEY_F)
	await skip(95)
	key(KEY_D)
	await skip(12)
	key(KEY_D,false)
	await take(2)
	await touch("photo_camera")
	await skip(54)
	tap(KEY_H)
	await skip(135)
	key(KEY_E)
	await skip(25)
	key(KEY_E,false)
	await skip(61)
	tap(KEY_TAB)
	await skip(71)
	tap(KEY_H)
	await take(3)
	var sleeve=g.read.photo_roll.duplicate(true)
	assert(not sleeve[0].pose[0] and sleeve[1].pose[0] and not sleeve[2].pose[5])
	await touch("photo_camera")
	assert(u.game==g.studio.camera and u.game.spare)
	await skip(112)
	stamp("第四张")
	tap(KEY_SPACE)
	await read_lines()
	assert(not u.game and not g.focusing and g.read.photo_roll==sleeve)
	assert(u.history.any(func(row):return row[1]=="咔嚓。"))
	await skip(32)
	for i in 52:
		u.fade=smoothstep(.0,1.,(i+1.)/52.)
		await physics_frame
	print("FOURTH_MOVIE_PASS ",sleeve.size()," exposures")
