class_name ItemResource
extends Resource

enum ItemType { SEED, CROP, ANIMAL_PRODUCT, TOOL }

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var item_type: ItemType = ItemType.CROP
@export var buy_price: int = 0
@export var sell_price: int = 0
@export var stackable: bool = true
@export var max_stack: int = 99
