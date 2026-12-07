extends SceneTree
## Checks that the demo's pickups reach VitalsLite and the bars follow.
## Run: godot --headless --path . -s tests/test_demo.gd

var _fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(cond: bool, what: String) -> void:
	if not cond:
		_fails += 1
		printerr("FAIL: ", what)


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _run() -> void:
	var demo: Node = load("res://addons/vitals_lite/demo/demo_lite.tscn").instantiate()
	root.add_child(demo)
	await _frames(3)
	var player: CharacterBody2D = demo.get_node("Player")
	var vitals: VitalsLite = demo.get_node("Player/Vitals")
	var used := []
	vitals.consumed.connect(func(food): used.append(food.id))
	vitals.set_value(&"hunger", 40)
	player.position = demo.get_node("Pickups/Bread").position
	await _frames(4)
	_check(used.has(&"bread"), "bread picked up")
	_check(vitals.get_value(&"hunger") > 60, "bread fed the player")
	vitals.set_value(&"thirst", 20)
	player.position = demo.get_node("Pickups/Water").position
	await _frames(4)
	_check(used.has(&"water"), "water picked up")
	var bar: ProgressBar = demo.get_node("UI/Panel/Box/Thirst")
	_check(absf(bar.value - vitals.get_value(&"thirst")) < 0.01, "thirst bar follows vital")
	demo.set_fast(true)
	_check(is_equal_approx(vitals.thirst_drain, 20.0), "fast-forward multiplies drain")
	vitals.damage(1000)
	_check(vitals.is_dead() and demo.get_node("UI/Death").visible, "death shown")
	_check(demo.get_node("UI/FullVersion").text.contains("kodogeek.itch.io/vitals-survival-kit"), "full version link shown")
	print("demo checks done, %d failed" % _fails)
	quit(1 if _fails > 0 else 0)
