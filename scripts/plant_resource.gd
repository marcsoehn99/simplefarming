class_name PlantResource
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var seed_item_id: String = ""
@export var harvest_item_id: String = ""
@export var growth_time: float = 30.0
@export var min_yield: int = 1
@export var max_yield: int = 2
@export var growth_stages: int = 3
@export var stage_textures: Array[Texture2D] = []
