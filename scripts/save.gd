extends Node
## Keeps your afternoon. One file, written by itself: when something happens, once a minute, when you
## pause and when you leave. Starting over keeps the previous one, so nothing is lost by a wrong button.

const FILE := "user://afternoon.sav"
const BEFORE := "user://afternoon_before.sav"
const FORMAT := 1

var file := FILE
var before := BEFORE
var on := false            # true once you are in the park
var played := 0.0          # seconds
var _next := 60.0
var _soon := -1.0
var _stand: Variant = null # the last place you stood on your own feet
var _look := 0.0


func _ready() -> void:
	Game.found.connect(func(_w): soon())
	Quests.news.connect(func(_t): soon())
	for a in OS.get_cmdline_user_args():
		if a in ["--play", "--stills", "--shots"]:
			file = "user://test.sav"
			before = "user://test_before.sav"


func soon() -> void:
	if on and _soon < 0.0: _soon = 1.0


func exists(old := false) -> bool:
	return not peek(old).is_empty()


## What is in the file, or nothing if there isn't one we can read.
func peek(old := false) -> Dictionary:
	var f := FileAccess.open(before if old else file, FileAccess.READ)
	if f == null: return {}
	var v: Variant = f.get_var(false)
	return v if v is Dictionary and v.get("format", 0) == FORMAT else {}


## One line about a saved afternoon, for the menu.
func about(old := false) -> String:
	var d := peek(old)
	if d.is_empty(): return ""
	var fin := 0
	for q in d.quests.values(): if q.done: fin += 1
	var m := int(d.played / 60.0)
	return "%s, %d quest%s done, $%.2f" % ["%d min" % m if m < 60 else "%d h %d min" % [m / 60, m % 60], fin, "" if fin == 1 else "s", d.cash]


func new_game() -> void:
	if FileAccess.file_exists(file): DirAccess.rename_absolute(file, before)


## The one before becomes the current one, and the other way round.
func swap() -> void:
	var t := file + ".tmp"
	if FileAccess.file_exists(file): DirAccess.rename_absolute(file, t)
	DirAccess.rename_absolute(before, file)
	if FileAccess.file_exists(t): DirAccess.rename_absolute(t, before)


func _process(d: float) -> void:
	if not on or Game.player == null: return
	played += d
	var p: Node = Game.player
	if p.seat == null and p.is_on_floor():
		_stand = p.global_position
		_look = p.yaw
	_next -= d
	if _soon > 0.0: _soon -= d
	if _next < 0.0 or (_soon <= 0.0 and _soon > -1.0): write()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: write()


func write() -> bool:
	_next = 60.0
	_soon = -1.0
	if not on or Game.player == null or _stand == null: return false
	var main: Node = Quests.park
	var trip: Node = main.get_node("Trip")
	var disc: Node = main.get_node("Discman")
	var book: Node = main.get_node("Book")
	var met := {}
	for n: NPC in main.get_node("Crowd").npcs:
		if n.met or n.asked.size(): met[n.uid] = [n.person, n.asked, n.greeting]
	var q := {}
	for x in Quests.all: q[x.id] = x.pack()
	var d := {"format": FORMAT, "played": played, "look": Game.player_look, "at": _stand, "yaw": _look, "cash": Game.cash, "bag": Game.bag,
		"keys": Game.keys, "finds": Array(Game.finds), "once": Game.once, "met": met, "quests": q, "trip": trip.t, "tripped": trip.done_once,
		"disc": [disc.track, disc.at()], "given": names(book.given), "extra": Game.extra}
	# written beside the old one first, so a power cut can't eat the afternoon
	var f := FileAccess.open(file + ".new", FileAccess.WRITE)
	if f == null: return false
	f.store_var(d, false)
	f.close()
	return DirAccess.rename_absolute(file + ".new", file) == OK


## Puts everything back. Called after the park is built, before you walk in.
func read() -> bool:
	var d := peek()
	if d.is_empty(): return false
	var main: Node = Quests.park
	played = d.played
	Game.player_look = d.look
	Game.cash = d.cash
	Game.bag.merge(d.bag, true)
	Game.keys = d.keys
	Game.finds.assign(d.finds)
	Game.once = d.once
	Game.extra = d.get("extra", {})
	Game.player.global_position = d.at + Vector3(0, 0.05, 0)
	Game.player.yaw = d.yaw
	_stand = d.at
	_look = d.yaw
	for n: NPC in main.get_node("Crowd").npcs:
		if d.met.has(n.uid) and d.met[n.uid][0] == n.person:
			n.met = true
			n.asked = d.met[n.uid][1]
			n.greeting = d.met[n.uid][2]
	for q in Quests.all:
		if d.quests.has(q.id): q.unpack(d.quests[q.id])
	main.get_node("Book").given = people(d.given)
	var disc: Node = main.get_node("Discman")
	disc.load_tracks()
	disc.track = clampi(d.disc[0], 0, disc.tracks.size() - 1)
	disc.pos = d.disc[1]
	var trip: Node = main.get_node("Trip")
	trip.done_once = d.tripped
	if d.trip >= 0.0:
		trip.begin()
		trip.t = d.trip
	Game.loaded.emit()
	Game.money_changed.emit()
	return true


## People can't go in a file, but a tag for each of them can.
static func names(v: Variant) -> Variant:
	if v is NPC: return {"npc!": v.uid}
	if v is Array: return Array(v).map(func(x): return names(x))
	if v is Dictionary:
		var r := []
		for k in v: r.append([names(k), names(v[k])])
		return {"dict!": r}
	return v


static func people(v: Variant) -> Variant:
	if v is Dictionary:
		if v.has("npc!"):
			for n: NPC in Quests.park.get_node("Crowd").npcs: if n.uid == v["npc!"]: return n
			return null
		if v.has("dict!"):
			var r := {}
			for e in v["dict!"]:
				var k: Variant = people(e[0])
				if k != null: r[k] = people(e[1])
			return r
	if v is Array: return v.map(func(x): return people(x))
	return v
