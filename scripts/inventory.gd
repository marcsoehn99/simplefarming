extends Node

signal inventory_changed()
signal item_added(item_id: String, count: int)
signal item_removed(item_id: String, count: int)

const MAX_SLOTS: int = 16
const MAX_STACK: int = 99

var slots: Array[Dictionary] = []


func _ready() -> void:
	for i in MAX_SLOTS:
		slots.append({"item_id": "", "count": 0})


func add_item(item_id: String, count: int = 1) -> int:
	var remaining := count
	# First try to stack into existing slots
	for slot in slots:
		if remaining <= 0:
			break
		if slot.item_id == item_id and slot.count < MAX_STACK:
			var can_add := mini(remaining, MAX_STACK - slot.count)
			slot.count += can_add
			remaining -= can_add
	# Then fill empty slots
	for slot in slots:
		if remaining <= 0:
			break
		if slot.item_id == "":
			var can_add := mini(remaining, MAX_STACK)
			slot.item_id = item_id
			slot.count = can_add
			remaining -= can_add
	var added := count - remaining
	if added > 0:
		item_added.emit(item_id, added)
		inventory_changed.emit()
	return remaining


func remove_item(item_id: String, count: int = 1) -> bool:
	if get_item_count(item_id) < count:
		return false
	var remaining := count
	for slot in slots:
		if remaining <= 0:
			break
		if slot.item_id == item_id:
			var can_remove := mini(remaining, slot.count)
			slot.count -= can_remove
			remaining -= can_remove
			if slot.count <= 0:
				slot.item_id = ""
				slot.count = 0
	item_removed.emit(item_id, count)
	inventory_changed.emit()
	return true


func get_item_count(item_id: String) -> int:
	var total := 0
	for slot in slots:
		if slot.item_id == item_id:
			total += slot.count
	return total


func has_item(item_id: String, count: int = 1) -> bool:
	return get_item_count(item_id) >= count


func has_any_of(item_ids: Array) -> String:
	for id in item_ids:
		if has_item(id):
			return id
	return ""


func get_all_items() -> Dictionary:
	var result := {}
	for slot in slots:
		if slot.item_id != "":
			result[slot.item_id] = result.get(slot.item_id, 0) + slot.count
	return result


func get_slot(index: int) -> Dictionary:
	if index < 0 or index >= MAX_SLOTS:
		return {"item_id": "", "count": 0}
	return slots[index]


func is_full() -> bool:
	for slot in slots:
		if slot.item_id == "" or slot.count < MAX_STACK:
			return false
	return true
