extends Node
## Autoload: player progress + inventory (persisted to user://).

signal points_changed(total_points: int)

const INVENTORY_PATH := "user://inventory.cfg"

var level: int = 1
var experience: int = 0
var points: int = 0

var inventory: Dictionary = {
	"meat": 2,
	"coin": 0,
	"sword": 1,
	"shield": 1,
	"wood": 0,
}


func _ready() -> void:
	load_inventory()


func add_points(amount: int) -> void:
	points = maxi(0, points + amount)
	save_inventory()
	points_changed.emit(points)


func save_progress() -> void:
	save_inventory()


func get_item_count(id: String) -> int:
	return int(inventory.get(id, 0))


func add_item(id: String, amount: int = 1) -> void:
	inventory[id] = get_item_count(id) + amount
	save_inventory()


func use_item(id: String) -> bool:
	if get_item_count(id) <= 0:
		return false
	inventory[id] = get_item_count(id) - 1
	save_inventory()
	return true


func load_inventory() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(INVENTORY_PATH) != OK:
		return
	for id: String in inventory:
		inventory[id] = maxi(0, int(cfg.get_value("items", id, inventory[id])))
	points = maxi(0, int(cfg.get_value("progress", "points", 0)))
	level = maxi(1, int(cfg.get_value("progress", "level", 1)))
	experience = maxi(0, int(cfg.get_value("progress", "experience", 0)))


func save_inventory() -> void:
	var cfg := ConfigFile.new()
	for id: String in inventory:
		cfg.set_value("items", id, int(inventory[id]))
	cfg.set_value("progress", "points", points)
	cfg.set_value("progress", "level", level)
	cfg.set_value("progress", "experience", experience)
	cfg.save(INVENTORY_PATH)
