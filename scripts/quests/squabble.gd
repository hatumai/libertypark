class_name Squabble
extends Quest
## Shauna and Trent are not speaking. You carry the messages, and nobody checks your work.

var step := 0        # 1 to Trent, 2 to Shauna, 3 to Trent, 4 to Shauna
var mood := 0
var other: NPC


func _init() -> void:
	super("squabble", "Tell them I'm not mad")


func setup() -> void:
	giver = Quests.person("halter", "Shauna", "the woman sitting alone by the fountain", "sitcross", 20, 66, 2.4)
	other = Quests.person("bandtee", "Trent", "the guy staring at the grass", "sitground", 26, 6, 0.6)


func _target() -> NPC:
	return other if step in [1, 3] else giver


func option(n: NPC) -> String:
	if done or not n in [giver, other]: return ""
	if not started: return words.option[0].line if n == giver else ""
	return words.option[2 if n == other else 1].line if n == _target() else ""


func keep() -> Array[String]:
	return ["step", "mood"]


func ask(_n: NPC) -> Dictionary:
	return talk("offer") if not started else talk("step%d" % step)


func hello(n: NPC) -> String:
	if n == giver: return super(n)
	if n != other: return ""
	return words["hello other"][2 if done else (1 if started else 0)].line


func wants(n: NPC) -> bool:
	return not done and (n == _target() if started else n == giver)


func start() -> void:
	super()
	step = 1


func tag(w: PackedStringArray, n: NPC) -> bool:
	if w[0] != "mood": return super(w, n)
	mood += int(w[1])
	touch()
	if step < 4: step += 1
	else:
		var how := "good" if mood >= 2 else ("bad" if mood <= -2 else "fair")
		ending = words["end " + how][0].line
		Game.finds.append({"good": "Two tickets to nothing in particular", "bad": "Half of a friendship bracelet", "fair": "Mix tape, side B only"}[how])
		finish()
	return true


func marks() -> Array[Vector3]:
	return [over(_target(), 1.35)]


func place() -> String:
	return _target().alias


func progress() -> String:
	return "Take the message to " + _target().alias
