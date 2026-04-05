extends Control

signal purchase_made(item_id: String)
signal sale_made(item_id: String, count: int)

var is_open: bool = false

@onready var shop_panel: PanelContainer = $ShopPanel
@onready var buy_list: VBoxContainer = $ShopPanel/Tabs/Kaufen/ScrollContainer/BuyList
@onready var sell_list: VBoxContainer = $ShopPanel/Tabs/Verkaufen/ScrollContainer/SellList


func _ready() -> void:
	visible = false
	_add_close_button()


var _close_btn: Button

func _add_close_button() -> void:
	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(50, 50)
	_close_btn.size = Vector2(50, 50)
	_close_btn.pressed.connect(close)
	_close_btn.z_index = 10
	add_child(_close_btn)

func _process(_delta: float) -> void:
	if _close_btn and visible:
		_close_btn.global_position = global_position + Vector2(size.x - 58, 8)


func open() -> void:
	is_open = true
	visible = true
	_populate_buy_list()
	_populate_sell_list()


func close() -> void:
	is_open = false
	visible = false


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func _populate_buy_list() -> void:
	if buy_list == null:
		return
	for child in buy_list.get_children():
		child.queue_free()
	# Seeds
	for item_id in ["carrot_seed", "tomato_seed", "wheat_seed", "cabbage_seed", "strawberry_seed", "corn_seed"]:
		var item := ItemDatabase.get_item(item_id)
		if item:
			_add_buy_button(item)
	# Animals
	for animal_id in ["cow", "chicken", "sheep", "cat", "dog"]:
		var animal := ItemDatabase.get_animal(animal_id)
		if animal:
			_add_animal_buy_button(animal)


func _populate_sell_list() -> void:
	if sell_list == null:
		return
	for child in sell_list.get_children():
		child.queue_free()
	var items := Inventory.get_all_items()
	for item_id in items:
		var item := ItemDatabase.get_item(item_id)
		if item and item.sell_price > 0:
			_add_sell_button(item, items[item_id])


func _add_buy_button(item: ItemResource) -> void:
	var btn := Button.new()
	btn.text = "%s - %d Muenzen" % [item.display_name, item.buy_price]
	btn.pressed.connect(func(): _buy_item(item.id))
	buy_list.add_child(btn)


func _add_animal_buy_button(animal: AnimalResource) -> void:
	var btn := Button.new()
	btn.text = "%s - %d Muenzen" % [animal.display_name, animal.buy_price]
	btn.pressed.connect(func(): _buy_animal(animal.id))
	buy_list.add_child(btn)


func _add_sell_button(item: ItemResource, count: int) -> void:
	var btn := Button.new()
	btn.text = "%s x%d - %d Muenzen" % [item.display_name, count, item.sell_price]
	btn.pressed.connect(func(): _sell_item(item.id))
	sell_list.add_child(btn)


func _buy_item(item_id: String) -> void:
	var item := ItemDatabase.get_item(item_id)
	if item == null:
		return
	if not GameManager.can_afford(item.buy_price):
		return
	if Inventory.is_full():
		return
	GameManager.spend(item.buy_price)
	Inventory.add_item(item_id)
	purchase_made.emit(item_id)
	_populate_sell_list()


func _buy_animal(animal_id: String) -> void:
	var animal := ItemDatabase.get_animal(animal_id)
	if animal == null:
		return
	if not GameManager.can_afford(animal.buy_price):
		return
	GameManager.spend(animal.buy_price)
	# Signal to world to spawn animal
	purchase_made.emit("animal:" + animal_id)


func _sell_item(item_id: String) -> void:
	var item := ItemDatabase.get_item(item_id)
	if item == null:
		return
	if not Inventory.has_item(item_id):
		return
	Inventory.remove_item(item_id)
	GameManager.earn(item.sell_price)
	sale_made.emit(item_id, 1)
	_populate_sell_list()
