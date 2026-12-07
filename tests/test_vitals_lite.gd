extends SceneTree
## Headless checks for Vitals Lite.
## Run: godot --headless --path . -s tests/test_vitals_lite.gd

const F := "res://addons/vitals_lite/foods/"

var _fails := 0
var _checks := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_test_start_and_drain()
	_test_empty_damage_and_regen()
	_test_food()
	_test_death_and_revive()
	_test_damage_heal_clamp()
	_test_disabled_needs()
	_test_paused_and_invulnerable()
	_test_signals()
	_test_find_in()
	print("%d checks, %d failed" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)


func _check(cond: bool, what: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		printerr("FAIL: ", what)


func _near(a: float, b: float, what: String, eps := 0.05) -> void:
	_check(absf(a - b) <= eps, "%s (got %s, expected %s)" % [what, a, b])


func _make() -> VitalsLite:
	var c := VitalsLite.new()
	c.set_physics_process(false)
	root.add_child(c)
	return c


func _test_start_and_drain() -> void:
	var c := _make()
	_check(Array(c.get_vital_ids()) == [&"health", &"hunger", &"thirst"], "three vitals")
	_near(c.get_value(&"health"), 100, "health starts full")
	_near(c.get_value(&"hunger"), 100, "hunger starts full")
	c._advance(10.0)
	_near(c.get_value(&"hunger"), 96.5, "hunger drains 0.35/s")
	_near(c.get_value(&"thirst"), 95.0, "thirst drains 0.5/s")
	_near(c.get_percent(&"thirst"), 0.95, "percent")
	_near(c.get_value(&"health"), 100, "health stays full while fed")
	c.queue_free()


func _test_empty_damage_and_regen() -> void:
	var c := _make()
	c.set_value(&"hunger", 0)
	c.set_value(&"health", 50)
	c._advance(2.0)
	_near(c.get_value(&"health"), 47.0, "one empty need: -1.5/s")
	c.set_value(&"thirst", 0)
	c._advance(2.0)
	_near(c.get_value(&"health"), 41.0, "two empty needs: -3/s")
	_check(c.get_empty_needs() == 2, "two empty needs counted")
	c.fill(&"hunger")
	c.fill(&"thirst")
	c._advance(4.0)
	_near(c.get_value(&"health"), 42.0, "regen 0.25/s when fed")
	c.queue_free()


func _test_food() -> void:
	var c := _make()
	c.set_value(&"hunger", 40)
	c.set_value(&"thirst", 40)
	_check(c.consume(load(F + "bread.tres")), "consume returns true")
	_near(c.get_value(&"hunger"), 70, "bread +30 hunger")
	_near(c.get_value(&"thirst"), 35, "bread -5 thirst")
	c.consume(load(F + "water.tres"))
	_near(c.get_value(&"thirst"), 75, "water +40 thirst")
	c.set_value(&"health", 30)
	c.consume(load(F + "medkit.tres"))
	_near(c.get_value(&"health"), 70, "medkit +40 health")
	c.consume(load(F + "water.tres"))
	_near(c.get_value(&"thirst"), 100, "clamped at max")
	_check(not c.consume(null), "null food ignored")
	c.queue_free()


func _test_death_and_revive() -> void:
	var c := _make()
	var died := [0]
	c.died.connect(func(): died[0] += 1)
	c.set_value(&"hunger", 0)
	c.set_value(&"thirst", 0)
	c.set_value(&"health", 2)
	c._advance(1.0)
	_check(c.is_dead(), "dies at zero health")
	_check(died[0] == 1, "died emitted once")
	c._advance(5.0)
	_check(died[0] == 1, "died not repeated")
	_check(not c.consume(load(F + "bread.tres")), "can't eat while dead")
	c.heal(50)
	_near(c.get_value(&"health"), 0, "can't heal while dead")
	var revived := [false]
	c.revived.connect(func(): revived[0] = true)
	c.revive()
	_check(revived[0] and not c.is_dead(), "revive")
	_near(c.get_value(&"health"), 100, "revive refills health")
	_near(c.get_value(&"thirst"), 100, "revive refills thirst")
	c.queue_free()


func _test_damage_heal_clamp() -> void:
	var c := _make()
	c.damage(30)
	_near(c.get_value(&"health"), 70, "damage")
	c.damage(-10)
	_near(c.get_value(&"health"), 60, "damage ignores sign")
	c.heal(500)
	_near(c.get_value(&"health"), 100, "heal clamps")
	c.change(&"hunger", -500)
	_near(c.get_value(&"hunger"), 0, "change clamps at zero")
	c.queue_free()


func _test_disabled_needs() -> void:
	var c := VitalsLite.new()
	c.use_thirst = false
	c.max_health = 50
	c.set_physics_process(false)
	root.add_child(c)
	_check(not c.has_vital(&"thirst"), "thirst disabled")
	_check(c.get_vital_ids().size() == 2, "two vitals")
	_near(c.get_value(&"health"), 50, "custom max health")
	c.consume(load(F + "water.tres"))
	c._advance(10)
	_near(c.get_value(&"thirst"), 0, "disabled vital stays 0")
	_check(c.get_empty_needs() == 0, "disabled need never counts as empty")
	c.queue_free()


func _test_paused_and_invulnerable() -> void:
	var c := _make()
	c.paused = true
	c._advance(10)
	_near(c.get_value(&"hunger"), 100, "paused stops drain")
	c.paused = false
	c.invulnerable = true
	c.set_value(&"health", 0)
	_check(not c.is_dead(), "invulnerable doesn't die")
	c.queue_free()


func _test_signals() -> void:
	var c := _make()
	var seen := {}
	c.vital_changed.connect(func(id, _v, _m): seen[id] = true)
	var depleted := []
	c.vital_depleted.connect(func(id): depleted.append(id))
	var eaten := []
	c.consumed.connect(func(f): eaten.append(f.id))
	c._advance(1.0)
	_check(seen.has(&"hunger") and seen.has(&"thirst"), "vital_changed on drain")
	c.set_value(&"thirst", 0)
	_check(depleted == [&"thirst"], "vital_depleted")
	c.consume(load(F + "apple.tres"))
	_check(eaten == [&"apple"], "consumed")
	c.queue_free()


func _test_find_in() -> void:
	var body := Node2D.new()
	var c := VitalsLite.new()
	body.add_child(c)
	root.add_child(body)
	_check(VitalsLite.find_in(body) == c, "find_in child")
	_check(VitalsLite.find_in(c) == c, "find_in self")
	_check(VitalsLite.find_in(null) == null, "find_in null")
	body.queue_free()
