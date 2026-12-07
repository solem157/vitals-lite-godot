extends Area2D
## Demo pickup: the player uses its food on touch, then it respawns.

@export var food: VitalsLiteFood
@export var respawn_time: float = 5.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	var label := Label.new()
	label.text = food.display_name if food else "?"
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 4)
	label.position = Vector2(-60, 18)
	label.size = Vector2(120, 20)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(label)


func _on_body_entered(body: Node) -> void:
	if not visible or food == null:
		return
	var vitals := VitalsLite.find_in(body)
	if vitals and vitals.consume(food):
		visible = false
		set_deferred("monitoring", false)
		get_tree().create_timer(respawn_time).timeout.connect(_respawn)


func _respawn() -> void:
	visible = true
	monitoring = true


func _draw() -> void:
	var color := food.color if food else Color.WHITE
	draw_circle(Vector2.ZERO, 13, color)
	draw_arc(Vector2.ZERO, 13, 0, TAU, 32, color.lightened(0.5), 2.0)
	draw_circle(Vector2(-4, -4), 3.5, Color(1, 1, 1, 0.55))
