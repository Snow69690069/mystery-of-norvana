extends Node2D
## Physical point orb dropped by monsters, like a coin on the ground.
## Scatters out, bobs/glows, then magnets to the player and collects.

signal collected(value: int, at_position: Vector2)

var value: int = 10
var _velocity: Vector2 = Vector2.ZERO
var _age: float = 0.0
var _collected: bool = false
var _player: Node2D = null


func setup(point_value: int, scatter_velocity: Vector2) -> void:
	value = maxi(point_value, 1)
	_velocity = scatter_velocity


func _ready() -> void:
	z_index = 20
	_player = get_tree().get_first_node_in_group("player") as Node2D
	queue_redraw()


func _process(delta: float) -> void:
	if _collected:
		return
	_age += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node2D
	var target: Vector2 = global_position
	if _player != null:
		target = _player.global_position + Vector2(0.0, -32.0)
	var distance: float = global_position.distance_to(target)
	# Brief scatter first so the drop is visible on the ground, then
	# magnet in (faster when close / after a moment so none get lost).
	if _age > 0.35 and _player != null and (distance < 300.0 or _age > 1.4):
		var speed: float = clampf(900.0 - distance * 1.5, 420.0, 900.0)
		global_position = global_position.move_toward(target, speed * delta)
	else:
		global_position += _velocity * delta
		_velocity = _velocity.move_toward(Vector2.ZERO, 520.0 * delta)
	if _player != null and _age > 0.25 and distance < 46.0:
		_collected = true
		collected.emit(value, global_position)
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var pulse: float = 1.0 + sin(_age * 6.0) * 0.12
	var bob: float = sin(_age * 4.0) * 3.0
	var centre := Vector2(0.0, bob)
	# Glow halo, gold coin body, bright core, white sparkle.
	draw_circle(centre, 24.0 * pulse, Color(1.0, 0.78, 0.15, 0.22))
	draw_circle(centre, 16.0 * pulse, Color(1.0, 0.72, 0.10, 0.95))
	draw_arc(centre, 16.0 * pulse, 0.0, TAU, 40, Color(0.55, 0.32, 0.02, 1.0), 3.0)
	draw_circle(centre, 10.0 * pulse, Color(1.0, 0.88, 0.30, 1.0))
	draw_circle(centre + Vector2(-4.0, -4.0), 3.5, Color(1.0, 1.0, 1.0, 0.95))
