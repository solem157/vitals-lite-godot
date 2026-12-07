extends Node2D
## Vitals Lite demo. Walk over the food and water, watch the bars, and see
## what happens when hunger or thirst runs out.
##
## Keys: WASD/arrows move, T fast-forward, K take 10 damage, R revive.
## The bars here are plain demo code; the full Vitals ships a ready HUD.

const NAMES := {&"health": "Health", &"hunger": "Hunger", &"thirst": "Thirst"}
const COLORS := {
	&"health": Color(0.93, 0.33, 0.36),
	&"hunger": Color(1.0, 0.7, 0.33),
	&"thirst": Color(0.35, 0.77, 1.0),
}

@onready var player: CharacterBody2D = $Player
@onready var vitals: VitalsLite = $Player/Vitals
@onready var ui: CanvasLayer = $UI

var fast := false
var _bars: Dictionary = {}
var _log: Array[String] = []
var _log_label: Label
var _death_label: Label
var _start_position: Vector2
var _base_drains: Vector2


func _ready() -> void:
	_start_position = player.position
	_base_drains = Vector2(vitals.hunger_drain, vitals.thirst_drain)
	_build_ui()
	vitals.vital_changed.connect(_on_vital_changed)
	vitals.vital_depleted.connect(func(id: StringName): _add_log("! " + NAMES[id] + " is empty"))
	vitals.consumed.connect(func(food: VitalsLiteFood): _add_log("Used " + food.display_name))
	vitals.died.connect(_on_died)
	for id in vitals.get_vital_ids():
		_on_vital_changed(id, vitals.get_value(id), vitals.get_max(id))


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_R:
			if vitals.is_dead():
				vitals.revive()
				player.position = _start_position
				_death_label.visible = false
				_add_log("Revived")
		KEY_K:
			vitals.damage(10.0)
			_add_log("Took 10 damage")
		KEY_T:
			set_fast(not fast)


func set_fast(value: bool) -> void:
	fast = value
	var factor := 8.0 if fast else 1.0
	vitals.hunger_drain = _base_drains.x * factor
	vitals.thirst_drain = _base_drains.y * factor
	_add_log("Fast-forward " + ("on" if fast else "off"))


func _on_vital_changed(id: StringName, value: float, max_value: float) -> void:
	if not _bars.has(id):
		return
	var bar: ProgressBar = _bars[id]
	bar.max_value = max_value
	bar.value = value
	(bar.get_meta("label") as Label).text = "%s  %d / %d" % [NAMES[id], ceili(value), int(max_value)]


func _on_died() -> void:
	_death_label.visible = true
	_add_log("You died")


func _add_log(line: String) -> void:
	_log.push_front(line)
	if _log.size() > 6:
		_log.resize(6)
	_log_label.text = "\n".join(_log)


func _build_ui() -> void:
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.position = Vector2(20, 20)
	panel.custom_minimum_size = Vector2(300, 0)
	ui.add_child(panel)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	for id in vitals.get_vital_ids():
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 14)
		box.add_child(label)
		var bar := ProgressBar.new()
		bar.name = String(id).capitalize()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(280, 14)
		var fill := StyleBoxFlat.new()
		fill.bg_color = COLORS[id]
		bar.add_theme_stylebox_override("fill", fill)
		bar.set_meta("label", label)
		box.add_child(bar)
		_bars[id] = bar
	var help := Label.new()
	help.text = "WASD move   T fast-forward   K damage   R revive"
	help.add_theme_font_size_override("font_size", 12)
	help.modulate = Color(1, 1, 1, 0.7)
	box.add_child(help)

	_log_label = Label.new()
	_log_label.name = "Log"
	_log_label.position = Vector2(20, 230)
	_log_label.add_theme_font_size_override("font_size", 13)
	ui.add_child(_log_label)

	var upsell := Label.new()
	upsell.name = "FullVersion"
	upsell.text = "Want stamina, temperature, status effects, climate zones, a ready HUD and save/load?\nGet the full Vitals: kodogeek.itch.io/vitals-survival-kit"
	upsell.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	upsell.add_theme_font_size_override("font_size", 14)
	upsell.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	upsell.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	upsell.offset_top = -64
	upsell.offset_bottom = -16
	upsell.offset_left = -480
	upsell.offset_right = 480
	ui.add_child(upsell)

	_death_label = Label.new()
	_death_label.name = "Death"
	_death_label.text = "You died. Press R to revive."
	_death_label.add_theme_font_size_override("font_size", 32)
	_death_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_death_label.offset_left = -260
	_death_label.offset_right = 260
	_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_label.visible = false
	ui.add_child(_death_label)


func _draw() -> void:
	var view := get_viewport_rect().size
	var grid := Color(1, 1, 1, 0.035)
	for x in range(0, int(view.x), 40):
		draw_line(Vector2(x, 0), Vector2(x, view.y), grid)
	for y in range(0, int(view.y), 40):
		draw_line(Vector2(0, y), Vector2(view.x, y), grid)
