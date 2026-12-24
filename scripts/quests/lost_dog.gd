class_name LostDog
extends Quest
## The dog ran off. People point the way the Salt Lake way: by the mountains, downtown and the freeway.

const SPOTS := [Vector2(-60, -60), Vector2(62, -140), Vector2(-108, 100), Vector2(-40, -200)]
const TIPS := {"north": "toward downtown", "east": "toward the mountains", "south": "toward Thirteenth South", "west": "toward the freeway"}
var dog: Dictionary
var following := false
var tries := 0
var asked := {}


func _init() -> void:
	super("lost_dog", "Answers to Kevin")


func setup() -> void:
	giver = Quests.person("college", "Marcy", "the woman holding an empty leash", "stand2", 5, 101, 2.6)
	if not giver.p.has("leash"):
		var b := MB.new()
		b.path("cloth", [Vector3(-0.07, 0, 0.02), Vector3(-0.20, 0.01, 0.05), Vector3(-0.42, 0, 0.04), Vector3(-0.62, 0.01, 0.06)], 0.009, Color(0.85, 0.14, 0.12), 5)
		var ring := []
		for k in 13: ring.append(Vector3(-0.69 + cos(TAU * k / 12) * 0.07, 0.01, 0.06 + sin(TAU * k / 12) * 0.07))
		b.path("cloth", ring, 0.010, Color(0.85, 0.14, 0.12), 5)
		giver.p.leash = People.hold(giver.p, "RightHand", b.mesh())
	var w: Node = Quests.park.get_node_or_null("Wildlife")
	if w: _place(w)


func _place(w: Node) -> void:
	var s: Vector2 = SPOTS.pick_random()
	dog = w.quest_dog(s, _call, func(): return _label())


func _label() -> String:
	if done or following: return "Pet the dog"
	if not started: return "Pet the dog"
	return ["Call him Kevin", "Try \"Steve\"", "Try \"Officer Barkley\"", "Say \"sandwich\""][mini(tries, 3)]


func _call() -> void:
	if done or not started or following:
		Game.say("He leans on your leg with his whole weight.", "", 3.5)
		return
	Game.say(["He looks right at you. He does not answer to Kevin.", "Nothing. He may actually be embarrassed for you.", "One ear goes up. Then it goes back down.", "SANDWICH. He is at your side before you finish the word."][mini(tries, 3)], "", 4.5)
	tries += 1
	touch()
	if tries >= 4:
		following = true
		dog.with = Game.player


func start() -> void:
	super()
	asked.clear()


func option(n: NPC) -> String:
	if n == giver: return super(n)
	if not started or done or following or n.who == "cop" and asked.has(n): return ""
	return "Have you seen a brown dog? Answers to Kevin."


func keep() -> Array[String]:
	return ["following", "tries", "asked"]


func resume() -> void:
	if not following and not done: return
	var to: Node3D = Game.player if following else giver
	dog.n.global_position = to.global_position + Vector3(1.2, 0, 0.8)
	dog.with = to


func ask(n: NPC) -> Dictionary:
	if n == giver:
		if started and following: return talk("home" if plan(dog.n.global_position, n.global_position) < 15.0 else "where")
		return super(n)
	asked[n] = true
	touch()
	if Talk.PERSONA.get(n.who, "") == "kid": return talk("kid", hint(n))
	# one in five has nothing useful, but nobody lies
	return talk("no") if hash(n.person + "dog") % 5 == 0 else talk("seen", hint(n))


## Which way, how far, and where that is from the way you are facing.
func hint(n: NPC) -> Dictionary:
	var to := Vector2(dog.n.global_position.x - n.global_position.x, dog.n.global_position.z - n.global_position.z)
	var ns := "south" if to.y > 0 else "north"
	var ew := "east" if to.x > 0 else "west"
	var main := ns if absf(to.y) > absf(to.x) else ew
	var both := minf(absf(to.x), absf(to.y)) > maxf(absf(to.x), absf(to.y)) * 0.41
	var me := Vector2(-sin(Game.player.yaw), -cos(Game.player.yaw))
	var a := me.angle_to(to)
	var rel := "straight ahead of you" if absf(a) < 0.6 else ("behind you" if absf(a) > 2.4 else ("to your right" if a > 0 else "to your left"))
	var far := "He's right there. Turn around once." if to.length() < 35 else ("Not far now." if to.length() < 90 else ("A few minutes' walk." if to.length() < 200 else "It's a good long way."))
	return {"dir": ns + ew if both else main, "tip": TIPS[main], "rel": rel, "far": far}


func tag(w: PackedStringArray, n: NPC) -> bool:
	if w[0] != "home": return super(w, n)
	following = false
	dog.with = giver
	finish()
	return true


func marks() -> Array[Vector3]:
	return [over(giver)] if following else [] as Array[Vector3]


func progress() -> String:
	if following: return "Walk him back to Marcy"
	return "Ask people which way he went" if tries == 0 else "He is not answering to that"
