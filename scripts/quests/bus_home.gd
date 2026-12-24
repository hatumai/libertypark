class_name BusHome
extends Quest
## Get ten dollars out of people for a one dollar bus that does not run today.
## The words are in assets/quests/bus_home.txt.

const GOAL := 1000            # cents
const EARSHOT := 7.0          # ask again this close to the last person and they heard you
const MEMORY := 60.0          # seconds they remember it
const WORKERS := ["Stand worker", "Ride operator", "Carousel operator", "Boat dock kid", "Craft seller"]

var got := 0
var told := {}                # person -> "gave" or "no"
var pools := {}               # name -> [{"line", "choices"}]
var asks: Array[String] = []
var _bag: Array = ["yes", "doubt", "yes", "no", "doubt"]
var _used := {}
var _last := Vector3.INF
var _last_t := -INF
var _count := 0
var rng := RandomNumberGenerator.new()


func _init() -> void:
	title = "A dollar for the bus"
	how = "Tell people you need a dollar for the bus home. Get $10."
	ending = "Ten dollars. That is ten rides on a one dollar bus that does not run on Sundays. You were going to walk home anyway."
	rng.randomize()
	var p := ""
	for l in FileAccess.get_file_as_string("res://assets/quests/bus_home.txt").split("\n"):
		if l == "" or l.begins_with("#"): continue
		if l.begins_with("@"):
			p = l.substr(1)
			if p != "ask": pools[p] = []
		elif p == "ask": asks.append(l)
		elif l.begins_with("+"): pools[p][-1].choices.append([l.substr(1).get_slice("|", 0), l.get_slice("|", 1)])
		else: pools[p].append({"line": l, "choices": []})


func option(n: NPC) -> String:
	if done: return ""
	return "About that bus dollar..." if told.has(n) else asks[n.get_index() % asks.size()]


func ask(n: NPC) -> Dictionary:
	start()
	if told.has(n): return _pick("again " + told[n], n)
	var kind := _kind(n)
	told[n] = "no"
	_last = n.global_position
	_last_t = Time.get_ticks_msec() / 1000.0
	_count += 1
	return _pick(kind, n)


func _kind(n: NPC) -> String:
	if n.who == "cop": return "cop"
	if Talk.PERSONA.get(n.who, "") == "kid" and not n.title in WORKERS: return "kid"
	if n.title in WORKERS: return "worker"
	if n.global_position.distance_to(_last) < EARSHOT and Time.get_ticks_msec() / 1000.0 - _last_t < MEMORY: return "overheard"
	if got >= 200 and _count % 6 == 5: return "enough"
	if _bag.is_empty():
		_bag = ["yes", "yes", "yes", "doubt", "doubt", "doubt", "no", "no"]
		for i in range(_bag.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var t = _bag[i]
			_bag[i] = _bag[j]
			_bag[j] = t
	return _bag.pop_front()


## Least used first, and lines written for this kind of person before the general ones.
func _pick(pool: String, n: NPC) -> Dictionary:
	var own: String = pool + " " + Talk.PERSONA.get(n.who, "young")
	var from: Array = pools[pool] + pools.get(own, [])
	var best := {}
	var score := INF
	for e in from:
		var v: float = _used.get(e.line, 0) * 10.0 + rng.randf() - (2.0 if pools.has(own) and e in pools[own] else 0.0)
		if v < score:
			score = v
			best = e
	_used[best.line] = _used.get(best.line, 0) + 1
	var fill := func(t: String) -> String: return t.replace("[got]", money(got))
	return {"line": fill.call(best.line), "choices": best.choices.map(func(c): return [fill.call(c[0]), fill.call(c[1])])}


func tag(w: PackedStringArray, n: NPC) -> bool:
	if w[0] != "change": return false
	var c := int(w[1])
	got += c
	told[n] = "gave"
	Game.cash += c / 100.0
	Game.money_changed.emit()
	Game.play_at("coin", n.global_position)
	if got >= GOAL and not done:
		finish()
		Game.finds.append("Bus schedule with no Sundays on it")
	else: Quests.news.emit("+" + money(c))
	return true


static func money(c: int) -> String:
	return "$%d.%02d" % [c / 100, c % 100]


func progress() -> String:
	return "%s of $10" % money(got)


func part() -> float:
	return clampf(float(got) / GOAL, 0.0, 1.0)


## The sign at the stop on 500 East.
func read_sign() -> void:
	var t := "BUS STOP. Adult fare $1.00. Monday through Saturday. NO SUNDAY SERVICE."
	if done: t += " You have ten dollars and nowhere to spend one of them."
	elif started: t += " Best not to bring anybody over here."
	Game.say(t, "", 8.0)
