extends CharacterBody2D

@export_category("Stats")
@export var hitpoints:int = 180
@export_category("Related Scenes")
@export var death_packed: PackedScene

var _dead: bool = false


func take_damage(damage_taken: int) -> void:
	if _dead:
		return
	hitpoints -= damage_taken
	if hitpoints <= 0:
		death()


func death() -> void:
	if _dead:
		return
	_dead = true
	AudioManager.play_monster_death()
	queue_free()
