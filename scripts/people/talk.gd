class_name Talk
extends RefCounted
## Deals every person a name, a greeting and their own set of conversations.
## The words live in assets/talk/*.txt. Scripts are dealt least used first and never
## repeated between neighbours if it can be helped.

const EACH := 4
const PERSONA := {
	"girl": "kid", "boy": "kid", "kid2": "kid", "mom": "parent", "dad": "parent", "gramps": "elder", "abuela": "elder",
	"hippie": "hippie", "oldhippie": "hippie", "tiered": "hippie", "dreadman": "hippie", "dreadgirl": "hippie",
	"raver": "raver", "raverboy": "raver", "hulagirl": "raver", "jogger": "young", "jogman": "young", "cop": "cop",
	"latino": "latino", "poly": "poly",
}
const SPECIAL := {
	"Stand worker": "standworker", "Ride operator": "ferrisop", "Carousel operator": "carouselop", "Boat dock kid": "dockkid",
	"Craft seller": "crafts", "Didgeridoo player": "didge", "Guitar player": "guitar", "\"It's church\" regular": "church",
	"Guy in the beanie": "dealer", "Store clerk": "clerk", "Shopper": "shopper", "Ball player": "ballplayer",
	"Gardener": "gardener", "Pool cashier": "pool", "Lifeguard": "pool", "Swimmer": "pool", "Tennis pro": "tennis", "Tennis player": "tennis", "Party guest": "party",
	"Ticket seller": "ticket", "Aviary volunteer": "keeper", "Aviary keeper": "keeper", "Head of the kitchen": "keeper", "Bird doctor": "keeper", "Bird show presenter": "keeper", "Bird watcher": "birder",
	"Raven": "raven", "Rainbow family": "family",
}
const LOOKS := {
	"girl": "the girl", "boy": "the boy", "kid2": "the little one", "mom": "the mom", "dad": "the man in the white shirt",
	"gramps": "the older gentleman", "abuela": "the older lady", "hippie": "the guy in tie-dye", "oldhippie": "the gray-haired hippie",
	"tiered": "the woman in the long skirt", "dreadman": "the guy with dreads", "dreadgirl": "the woman with dreads",
	"raver": "the raver", "raverboy": "the blue-haired raver", "hulagirl": "the pink-haired raver", "jogger": "the runner",
	"jogman": "the runner", "cop": "the bike cop", "latino": "the guy in the ball cap", "poly": "the big guy in the aloha shirt",
	"skater": "the skater", "bandtee": "the guy in the band tee", "college": "the college kid", "halter": "the woman in the halter top",
	"dealer": "the guy in the beanie", "drumgirl": "the woman in the tie-dye", "afroman": "the guy with the afro",
	"shirtless": "the shirtless guy", "vendor": "the park worker", "raven": "the guy in the black trench coat", "bear": "the big guy all in tie-dye",
}
const NAMES := {
	"boy": ["Tanner", "Braden", "Cody", "Tyson", "Parker", "Mateo", "Dallin", "Skyler", "Logan", "Junior", "Colby", "Easton"],
	"girl": ["Kaylee", "Brooklyn", "Hannah", "Lupita", "Sage", "Megan", "Aubrey", "Tess", "Mia", "Brynn", "Callie", "Rosie"],
	"man": ["Rick", "Dusty", "Trent", "Marcus", "Eli", "Shane", "Beau", "Curtis", "Javier", "Travis", "Kip", "Owen", "Desmond", "Lance", "Toby", "Wes", "Andre", "Clint", "Jonah", "Reed", "Theo", "Vince", "Brock", "Ammon", "Darrell", "Felix", "Hugo", "Miles", "Nate", "Quinn", "Russ", "Silas", "Troy", "Zane", "Bryce", "Cole", "Derek", "Gabe", "Ivan", "Jeb"],
	"woman": ["Willow", "Tasha", "Robin", "Marcy", "Dawn", "Jolene", "Heather", "Bree", "Carmen", "Shauna", "Misty", "Nadia", "Paige", "Renee", "Summer", "Tori", "Wendy", "Amber", "Celeste", "Dana", "Erin", "Faye", "Gwen", "Holly", "Ivy", "Jade", "Kirsten", "Lark", "Mandy", "Nicole", "Olive", "Penny", "Rhonda", "Stacy", "Tara", "Vera", "Yvonne", "April", "Becca", "Clover"],
	"oldman": ["Walt", "Verl", "Earl", "Merrill", "Ray", "Gus", "LaMar", "Orson", "Hank", "Ernesto", "Dell", "Floyd", "Otis"],
	"oldwoman": ["Ruth", "Dolores", "LaRue", "Edna", "Pilar", "Afton", "Maxine", "Norma", "Consuelo", "Bev", "Ardith", "June", "Fern"],
	"poly": ["Sione", "Tevita", "Semisi", "Viliami", "Losa", "Mosese", "Tavita", "Pita", "Fetu", "Sefa"],
	"latino": ["Hector", "Luis", "Beto", "Ramon", "Chuy", "Raul", "Oscar", "Memo", "Diego", "Nando"],
}

static var pools := {}
static var greets := {}
static var _uses := {}     # script -> places it is already spoken
static var _names := {}
static var rng := RandomNumberGenerator.new()


static func load_all() -> void:
	pools.clear()
	greets.clear()
	_uses.clear()
	_names.clear()
	rng.seed = 716
	for f in ["people", "doing", "folks", "indoors"]:
		var p := ""
		for l in FileAccess.get_file_as_string("res://assets/talk/%s.txt" % f).split("\n"):
			if l == "" or l.begins_with("#"): continue
			if l.begins_with("@"):
				p = l.substr(1)
				pools[p] = []
				greets[p] = []
			elif l.begins_with(">"): greets[p].append(l.substr(1))
			else: pools[p].append(l)


static func doing(n: NPC) -> String:
	if SPECIAL.has(n.title): return SPECIAL[n.title]
	if n.who == "cop": return "cop"
	var up := n.get_parent()
	while up and not up is Ride and not up is PaddleBoat: up = up.get_parent()
	if up is PaddleBoat: return "boat"
	if up is Ride: return String(up.name).to_lower()
	if n.act.begins_with("drum"): return "drummer"
	if n.act in ["hacky", "frisbee"]: return n.act
	if n.act == "jog": return "jogger"
	if not Game.in_park(n.global_position.x, n.global_position.z): return "neighbor"
	if n.route.size() > 1: return "walker"
	var here := Vector2(n.global_position.x, n.global_position.z)
	if here.distance_to(Vector2(55, -299)) < 16.0: return "party"
	if here.distance_to(Vector2(Game.data.pit[0], Game.data.pit[1])) < 26.0:
		return "dancer" if n.act.begins_with("flow") or n.act.begins_with("dance") or n.act == "hula" else "watcher"
	if n.act == "bench": return "bench"
	if n.act in ["lie", "sitcross", "sitback", "sitground"]: return "picnic"
	return "walker"


## "Are you family?" gets asked every single time. What you can say, and what they say to that.
const FAMILY := [
	["I'm family.", ["I KNEW it. I said so. Didn't I say so? //Then you get the family price, which is the same price, but with a hug.", "Welcome home, then! //You've got to see what we've been making. Your wrist is looking lonely.", "Of course you are. Look at your eyes. //Come on, look at the blanket. Something on there's already yours."]],
	["Not yet. What does it take?", ["You sat down. That was it. That was the whole ceremony. //Now, family usually wears a little something. Have a look.", "Three things: you share your food, you listen when folks talk, and you help carry the pot. //And it doesn't hurt to have a bracelet.", "Just say it out loud once and mean it by dinner. //While you think it over, see anything sparkly?"]],
	["No, I'm just passing through.", ["So are we! That's the family! //One for the road? Hemp doesn't weigh anything.", "That's what my uncle said, and now he drives the bus. //Take a look, anyway. Looking's free, and the crystals like it.", "No pressure, sibling. The door's a blanket. It doesn't even close. //See anything you like?"]],
]
static var _fam := 0
static var _bear: Array = []


static func family_choices() -> Array:
	_fam += 1
	return FAMILY.map(func(q): return [q[0], q[1][_fam % q[1].size()]])


## The next thing Brother Bear has to say. All forty go by before any comes round again.
static func bear() -> String:
	if _bear.is_empty():
		_bear = pools.bear.duplicate()
		for i in range(_bear.size() - 1, 0, -1):
			var j := randi() % (i + 1)
			var q = _bear[i]
			_bear[i] = _bear[j]
			_bear[j] = q
	return _bear.pop_back()


static func give(n: NPC) -> void:
	if n.title == "Brother Bear":
		n.scripts.assign(["What's on your mind?|", "Tell me something true.|", "Say that again, but different.|", "I needed to hear that. What else?|"])
		n.greeting = "C'mere. You look like you've been carrying something."
		n.person = n.alias
		n.look = n.alias_look
		return
	var does := doing(n)
	var is_kid: bool = PERSONA.get(n.who, "") == "kid"
	var me: String = PERSONA.get(n.who, "young")
	var mix: Array
	if does == "family": mix = ["wares", "wares", "family", "family", "wares"]
	elif does in SPECIAL.values(): mix = [does, does, does, does, does, does]
	elif does == "cop": mix = ["cop", "cop", "cop", "cop"]
	elif is_kid: mix = [does if does in ["ferris", "carousel", "swings", "boat"] else "kid", "kid", "kid", "kid"]
	else: mix = [does, me, does, me]
	n.scripts.clear()
	for p in mix:
		var s := _deal(p, n)
		if s != "": n.scripts.append(s)
	if n.scripts.size() < EACH: push_error("too few conversations for " + n.who)
	var g: Array = greets["kid" if is_kid and not does in ["ferris", "carousel", "swings", "boat"] else (does if rng.randf() < 0.6 or does in SPECIAL.values() else me)]
	n.greeting = g[rng.randi() % g.size()]
	n.person = _name(n.who)
	n.look = LOOKS[n.who] if not SPECIAL.has(n.title) else "the " + n.title.to_lower().replace("\"it's church\" regular", "\"it's church\" regular")
	if n.alias:
		n.person = n.alias
		n.look = n.alias_look


static func _deal(pool: String, n: NPC) -> String:
	var best := ""
	var score := -1e9
	for s in pools[pool]:
		if s in n.scripts: continue
		var used: Array = _uses.get(s, [])
		var gap := 400.0
		for p in used: gap = minf(gap, n.global_position.distance_to(p))
		var v := gap - used.size() * 300.0 + rng.randf() * 20.0
		if v > score:
			score = v
			best = s
	if best != "": _uses.get_or_add(best, []).append(n.global_position)
	return best


static func _name(who: String) -> String:
	var c: Dictionary = People.cast[who]
	var female: bool = String(c.sex).begins_with("f")
	var k := "woman" if female else "man"
	if who in ["girl", "boy", "kid2"]: k = "girl" if female else "boy"
	elif who in ["poly", "latino"]: k = who
	elif who in ["gramps", "abuela", "oldhippie"]: k = "oldwoman" if female else "oldman"
	var left: Array = _names.get(k, [])
	if left.is_empty(): left = NAMES[k].duplicate()
	var nm: String = left.pop_at(rng.randi() % left.size())
	_names[k] = left
	return ("Officer " if who == "cop" else "") + nm
