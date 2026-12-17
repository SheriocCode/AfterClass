extends RefCounted

# One prop seen in the light from the bedsheet and later at the east gate.
# The ticket lives in the fold, so restoring either date needs no baked image.
const INSERT=Vector3(-.003,.096,.061)
const TURN=Vector3(-.21,.085,.103)

static func load_pieces(room):
	if not room.library.has("PaperFerry"):room.kit("ReturnSteps06")

static func fold(g,boat):
	var seat=g.room.module("SeatStub",INSERT,boat,TURN)
	var ink=g.room.ink("三排 靠窗",-.008,.008,.00083,.016,"422723",0.,0.,seat)
	ink.font=g.ui.press.hand
	seat.visible=g.read.has("dorm_ticket")
	return seat
