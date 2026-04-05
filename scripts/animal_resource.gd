class_name AnimalResource
extends Resource

enum AnimalType { PRODUCTION, PET }

@export var id: String = ""
@export var display_name: String = ""
@export var animal_type: AnimalType = AnimalType.PRODUCTION
@export var buy_price: int = 50
@export var accepted_food: Array = []
@export var hunger_interval: float = 90.0
@export var product_item_id: String = ""
@export var pet_interval: float = 0.0
@export var move_speed: float = 30.0
@export var sprite_texture: Texture2D
