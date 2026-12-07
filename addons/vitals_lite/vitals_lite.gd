@icon("res://addons/vitals_lite/icons/vitals.svg")
class_name VitalsLite
extends Node
## Health, hunger and thirst for any character, in 2D or 3D.
##
## Add it as a child of your player, tune the numbers in the Inspector and
## connect to its signals. Hunger and thirst drain over time; when one is
## empty the character loses health, and at zero health it dies.
##
## This is the free Lite version of Vitals. The full version adds stamina,
## temperature, your own custom vitals, status effects, climate zones,
## sprint and gear modifiers, a ready HUD and save/load:
## https://kodogeek.itch.io/vitals-survival-kit

## Emitted whenever a vital's value changes.
signal vital_changed(id: StringName, value: float, max_value: float)
## Emitted when a vital reaches zero.
signal vital_depleted(id: StringName)
## Emitted after [method consume] succeeds.
signal consumed(food: VitalsLiteFood)
## Emitted once when health reaches zero.
signal died
## Emitted by [method revive].
signal revived

const HEALTH := &"health"
const HUNGER := &"hunger"
const THIRST := &"thirst"
const FULL_VERSION_URL := "https://kodogeek.itch.io/vitals-survival-kit"

@export_group("Health")
@export_range(1.0, 10000.0, 0.1, "or_greater") var max_health: float = 100.0
## Health gained per second while hunger and thirst are not empty.
@export_range(0.0, 1000.0, 0.01, "or_greater") var health_regen: float = 0.25

@export_group("Hunger")
@export var use_hunger: bool = true
@export_range(1.0, 10000.0, 0.1, "or_greater") var max_hunger: float = 100.0
## Hunger lost per second.
@export_range(0.0, 1000.0, 0.01, "or_greater") var hunger_drain: float = 0.35

@export_group("Thirst")
@export var use_thirst: bool = true
@export_range(1.0, 10000.0, 0.1, "or_greater") var max_thirst: float = 100.0
## Thirst lost per second.
@export_range(0.0, 1000.0, 0.01, "or_greater") var thirst_drain: float = 0.5

@export_group("Rules")
## Health lost per second for each empty need (hunger or thirst).
@export_range(0.0, 1000.0, 0.01, "or_greater") var empty_damage: float = 1.5
## Stops all changes over time (menus, cutscenes).
@export var paused: bool = false
## Never dies; health stops at zero.
@export var invulnerable: bool = false

var _values: Dictionary = {}   # String id -> float
var _dead: bool = false


func _ready() -> void:
	reset()


func _physics_process(delta: float) -> void:
	_advance(delta)


## Finds a [VitalsLite] on [param node]: the node itself or a direct child.
static func find_in(node: Node) -> VitalsLite:
	if node == null:
		return null
	if node is VitalsLite:
		return node
	for child in node.get_children():
		if child is VitalsLite:
			return child
	return null


## The vitals in use: health, plus hunger and thirst when enabled.
func get_vital_ids() -> Array[StringName]:
	var ids: Array[StringName] = [HEALTH]
	if use_hunger:
		ids.append(HUNGER)
	if use_thirst:
		ids.append(THIRST)
	return ids


func has_vital(id: StringName) -> bool:
	return get_vital_ids().has(id)


func get_value(id: StringName) -> float:
	return _values.get(String(id), 0.0)


func get_max(id: StringName) -> float:
	match id:
		HEALTH:
			return max_health
		HUNGER:
			return max_hunger if use_hunger else 0.0
		THIRST:
			return max_thirst if use_thirst else 0.0
	return 0.0


## The value from 0.0 (empty) to 1.0 (full).
func get_percent(id: StringName) -> float:
	var top := get_max(id)
	return clampf(get_value(id) / top, 0.0, 1.0) if top > 0.0 else 0.0


## Sets a vital directly (clamped between 0 and its maximum).
func set_value(id: StringName, value: float) -> void:
	if not has_vital(id):
		push_warning("Vitals Lite: unknown or disabled vital '%s'." % id)
		return
	var old: float = _values.get(String(id), 0.0)
	var new_value := clampf(value, 0.0, get_max(id))
	if is_equal_approx(old, new_value) and _values.has(String(id)):
		return
	_values[String(id)] = new_value
	vital_changed.emit(id, new_value, get_max(id))
	if new_value <= 0.0 and old > 0.0:
		vital_depleted.emit(id)
		if id == HEALTH and not invulnerable and not _dead:
			_dead = true
			died.emit()


## Adds [param amount] to a vital (negative removes).
func change(id: StringName, amount: float) -> void:
	set_value(id, get_value(id) + amount)


## Fills a vital to its maximum.
func fill(id: StringName) -> void:
	set_value(id, get_max(id))


## Removes health. Ignored while dead.
func damage(amount: float) -> void:
	if not _dead:
		change(HEALTH, -absf(amount))


## Adds health. Ignored while dead.
func heal(amount: float) -> void:
	if not _dead:
		change(HEALTH, absf(amount))


## Uses food, drink or medicine. Returns false if the character is dead.
func consume(food: VitalsLiteFood) -> bool:
	if food == null or _dead:
		return false
	if use_hunger and food.hunger != 0.0:
		change(HUNGER, food.hunger)
	if use_thirst and food.thirst != 0.0:
		change(THIRST, food.thirst)
	if food.health != 0.0:
		change(HEALTH, food.health)
	consumed.emit(food)
	return true


func is_dead() -> bool:
	return _dead


## How many enabled needs (hunger, thirst) are empty right now.
func get_empty_needs() -> int:
	var count := 0
	if use_hunger and get_value(HUNGER) <= 0.0:
		count += 1
	if use_thirst and get_value(THIRST) <= 0.0:
		count += 1
	return count


## Fills every vital and clears death.
func reset() -> void:
	_dead = false
	_values.clear()
	for id in get_vital_ids():
		_values[String(id)] = get_max(id)
		vital_changed.emit(id, get_max(id), get_max(id))


## Brings the character back with every vital full.
func revive() -> void:
	reset()
	revived.emit()


func _advance(delta: float) -> void:
	if paused or _dead or delta <= 0.0:
		return
	if use_hunger:
		change(HUNGER, -hunger_drain * delta)
	if use_thirst:
		change(THIRST, -thirst_drain * delta)
	var empty := get_empty_needs()
	if empty > 0:
		change(HEALTH, -empty_damage * empty * delta)
	elif health_regen > 0.0:
		change(HEALTH, health_regen * delta)
