class_name Quest
extends RefCounted
## One quest. To add another: extend this, override what you need, and list it in quests.gd.

var title := ""
var how := ""            # one line for the pause screen
var ending := ""         # shown once the conversation that finished it is over
var started := false
var done := false


## What the player can say to this person about the quest. "" = nothing.
func option(_n: NPC) -> String:
	return ""


## The person answers: {"line": text, "choices": [[what you say, what they answer], ...]}. Choices may be empty.
func ask(_n: NPC) -> Dictionary:
	return {"line": "", "choices": []}


## An answer contained {word ...}. Return true if this quest dealt with it.
func tag(_w: PackedStringArray, _n: NPC) -> bool:
	return false


## Short text beside the bar, like "$3.25 of $10", and how full the bar is.
func progress() -> String:
	return ""


func part() -> float:
	return 1.0 if done else 0.0


func start() -> void:
	if started: return
	started = true
	Quests.news.emit("New quest: " + title)


func finish() -> void:
	if done: return
	done = true
	Quests.news.emit("Quest complete: " + title)
	Quests.endings.append(ending)
