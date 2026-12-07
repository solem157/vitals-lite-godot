extends CharacterBody2D
## Demo player: WASD or arrows to move.

@export var speed: float = 220.0

@onready var vitals: VitalsLite = $Vitals

var _facing := Vector2.RIGHT


func _physics_process(_delta: float) -> void:
	if vitals.is_dead():
		velocity = Vector2.ZERO
		queue_redraw()
		return
	var dir := Vector2(
		_axis(KEY_D, KEY_RIGHT) - _axis(KEY_A, KEY_LEFT),
		_axis(KEY_S, KEY_DOWN) - _axis(KEY_W, KEY_UP)).normalized()
	velocity = dir * speed
	if dir != Vector2.ZERO:
		_facing = dir
	move_and_slide()
	var view := get_viewport_rect().size
	position = position.clamp(Vector2(18, 18), view - Vector2(18, 18))
	queue_redraw()


func _axis(a: Key, b: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0


func _draw() -> void:
	var body := Color(0.96, 0.96, 0.9)
	if vitals and vitals.is_dead():
		body = Color(0.45, 0.45, 0.45)
	elif vitals and vitals.get_empty_needs() > 0:
		body = Color(1.0, 0.62, 0.55)
	draw_circle(Vector2.ZERO, 16, body)
	draw_arc(Vector2.ZERO, 16, 0, TAU, 32, Color(0, 0, 0, 0.6), 2.0)
	draw_circle(_facing * 9.0, 4.0, Color(0.1, 0.1, 0.12))
