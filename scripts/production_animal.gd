extends "res://scripts/animal.gd"

signal product_ready(item_id: String)

var production_timer: float = 0.0
var has_product: bool = false


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_update_production(delta)


func _update_production(delta: float) -> void:
	if animal_data == null or is_hungry or has_product:
		return
	production_timer += delta
	var production_time := animal_data.hunger_interval * (2.0 - satisfaction)
	if production_timer >= production_time:
		production_timer = 0.0
		has_product = true
		product_ready.emit(animal_data.product_item_id)


func collect_product() -> Dictionary:
	if not has_product or animal_data == null:
		return {}
	has_product = false
	return {"item_id": animal_data.product_item_id, "count": 1}
