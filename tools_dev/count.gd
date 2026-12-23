extends Node
func _ready():
	var c := {}; var w := {}; var t := {}
	for q in 3: pass
	for n in get_parent().get_node("Crowd").npcs:
		var k := "%s" % (n.act if n.route.is_empty() else "ROUTE_" + n.act)
		c[k] = c.get(k, 0) + 1; w[n.who] = w.get(n.who, 0) + 1
	print(c); print(w); get_tree().quit()
