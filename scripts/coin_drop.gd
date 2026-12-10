extends Node2D
## Physical gold coin dropped by monsters, using the same Gold Coin
## icon as the inventory (Icon_03). Scatters onto the ground, bobs,
## then magnets to the player and collects on walk-over.

signal collected(value: int, at_position: Vector2)

const COIN_TEXTURE_PATH := "res://assets/tiny_swords_free/UI Elements/UI Elements/Icons/Icon_03.png"

var value: int = 1
var texture_path: String = COIN_TEXTURE_PATH
var _velocity: Vector2 = Vector2.ZERO
var _age: float = 0.0
var _collected: bool = false
var _player: Node2D = null
var _sprite: Sprite2D = null


func setup(coin_value: int, scatter_velocity: Vector2, item_texture_path: String = COIN_TEXTURE_PATH) -> void:
	value = maxi(coin_value, 1)
	_velocity = scatter_velocity
	texture_path = item_texture_path


func _ready() -> void:
	z_index = 20
	_player = get_tree().get_first_node_in_group("player") as Node2D
	_sprite = Sprite2D.new()
	if ResourceLoader.exists(texture_path):
		_sprite.texture = load(texture_path)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(1.6, 1.6)
	add_child(_sprite)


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
	# Brief scatter first so coins are visible on the ground, then
	# magnet in when the player walks near (or after a moment, so
	# none get lost).
	if _age > 0.35 and _player != null and (distance < 320.0 or _age > 1.6):
		var speed: float = clampf(900.0 - distance * 1.5, 420.0, 900.0)
		global_position = global_position.move_toward(target, speed * delta)
	else:
		global_position += _velocity * delta
		_velocity = _velocity.move_toward(Vector2.ZERO, 520.0 * delta)
	if _sprite != null:
		_sprite.position.y = sin(_age * 4.0) * 4.0
		var pulse: float = 1.6 * (1.0 + sin(_age * 6.0) * 0.08)
		_sprite.scale = Vector2(pulse, pulse)
	if _player != null and _age > 0.25 and distance < 52.0:
		_collected = true
		collected.emit(value, global_position)
		queue_free()
