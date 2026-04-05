extends Node

var items: Dictionary = {}
var plants: Dictionary = {}
var animals: Dictionary = {}


func _ready() -> void:
	_register_items()
	_register_plants()
	_register_animals()


func get_item(id: String) -> ItemResource:
	return items.get(id)


func get_plant(id: String) -> PlantResource:
	return plants.get(id)


func get_animal(id: String) -> AnimalResource:
	return animals.get(id)


func get_plant_by_seed(seed_id: String) -> PlantResource:
	for plant in plants.values():
		if plant.seed_item_id == seed_id:
			return plant
	return null


func _register_items() -> void:
	_add_item("carrot_seed", "Karottensamen", ItemResource.ItemType.SEED, 5, 2)
	_add_item("tomato_seed", "Tomatensamen", ItemResource.ItemType.SEED, 8, 3)
	_add_item("wheat_seed", "Weizensamen", ItemResource.ItemType.SEED, 3, 1)
	_add_item("cabbage_seed", "Kohlsamen", ItemResource.ItemType.SEED, 10, 4)
	_add_item("strawberry_seed", "Erdbeersamen", ItemResource.ItemType.SEED, 12, 5)
	_add_item("corn_seed", "Maissamen", ItemResource.ItemType.SEED, 6, 2)

	_add_item("carrot", "Karotte", ItemResource.ItemType.CROP, 0, 10)
	_add_item("tomato", "Tomate", ItemResource.ItemType.CROP, 0, 15)
	_add_item("wheat", "Weizen", ItemResource.ItemType.CROP, 0, 6)
	_add_item("cabbage", "Kohl", ItemResource.ItemType.CROP, 0, 25)
	_add_item("strawberry", "Erdbeere", ItemResource.ItemType.CROP, 0, 20)
	_add_item("corn", "Mais", ItemResource.ItemType.CROP, 0, 12)

	_add_item("milk", "Milch", ItemResource.ItemType.ANIMAL_PRODUCT, 0, 30)
	_add_item("egg", "Ei", ItemResource.ItemType.ANIMAL_PRODUCT, 0, 15)
	_add_item("wool", "Wolle", ItemResource.ItemType.ANIMAL_PRODUCT, 0, 25)


func _register_plants() -> void:
	_add_plant("carrot", "Karotte", "carrot_seed", "carrot", 30.0, 1, 2)
	_add_plant("tomato", "Tomate", "tomato_seed", "tomato", 45.0, 1, 3)
	_add_plant("wheat", "Weizen", "wheat_seed", "wheat", 20.0, 2, 4)
	_add_plant("cabbage", "Kohl", "cabbage_seed", "cabbage", 60.0, 1, 1)
	_add_plant("strawberry", "Erdbeere", "strawberry_seed", "strawberry", 50.0, 2, 3)
	_add_plant("corn", "Mais", "corn_seed", "corn", 40.0, 1, 2)


func _register_animals() -> void:
	_add_animal("cow", "Kuh", AnimalResource.AnimalType.PRODUCTION, 100, ["wheat", "corn"], 90.0, "milk")
	_add_animal("chicken", "Huhn", AnimalResource.AnimalType.PRODUCTION, 50, ["wheat", "carrot"], 60.0, "egg")
	_add_animal("sheep", "Schaf", AnimalResource.AnimalType.PRODUCTION, 80, ["wheat", "cabbage"], 120.0, "wool")
	_add_animal_pet("cat", "Hofkatze", 30, ["milk"], 120.0, 60.0)
	_add_animal_pet("dog", "Hofhund", 30, ["carrot", "tomato", "wheat", "cabbage", "strawberry", "corn", "milk", "egg", "wool"], 90.0, 60.0)


func _add_item(id: String, display_name: String, type: ItemResource.ItemType, buy: int, sell: int) -> void:
	var item := ItemResource.new()
	item.id = id
	item.display_name = display_name
	item.item_type = type
	item.buy_price = buy
	item.sell_price = sell
	items[id] = item


func _add_plant(id: String, display_name: String, seed_id: String, harvest_id: String, growth: float, min_y: int, max_y: int) -> void:
	var plant := PlantResource.new()
	plant.id = id
	plant.display_name = display_name
	plant.seed_item_id = seed_id
	plant.harvest_item_id = harvest_id
	plant.growth_time = growth
	plant.min_yield = min_y
	plant.max_yield = max_y
	plants[id] = plant


func _add_animal(id: String, display_name: String, type: AnimalResource.AnimalType, price: int, food: Array, hunger: float, product: String) -> void:
	var animal := AnimalResource.new()
	animal.id = id
	animal.display_name = display_name
	animal.animal_type = type
	animal.buy_price = price
	animal.accepted_food = food
	animal.hunger_interval = hunger
	animal.product_item_id = product
	animals[id] = animal


func _add_animal_pet(id: String, display_name: String, price: int, food: Array, hunger: float, pet_interval: float) -> void:
	var animal := AnimalResource.new()
	animal.id = id
	animal.display_name = display_name
	animal.animal_type = AnimalResource.AnimalType.PET
	animal.buy_price = price
	animal.accepted_food = food
	animal.hunger_interval = hunger
	animal.pet_interval = pet_interval
	animals[id] = animal
