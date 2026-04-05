extends "res://scripts/animal.gd"

signal wants_pet()
signal was_petted()

var pet_timer: float = 0.0
var wants_petting: bool = false
var cat_sprites: Node = null

@onready var heart_icon: Sprite2D = $HeartIcon


func _ready() -> void:
	super._ready()
	if heart_icon:
		heart_icon.visible = false


func setup(data: AnimalResource, pen: Rect2) -> void:
	super.setup(data, pen)
	pet_timer = data.pet_interval * randf_range(0.5, 1.0)
	# Load cat sprites if this is a cat
	if data.id == "cat":
		var script: GDScript = load("res://scripts/cat_sprites.gd")
		var handler: Node = script.new()
		handler.setup_cat_sprite(self)
		cat_sprites = handler
		add_child(handler)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_update_pet_need(delta)
	# Update cat animation
	if cat_sprites and cat_sprites.has_method("update_animation"):
		cat_sprites.update_animation(wander_direction, wander_direction.length() > 0.1)


func _update_pet_need(delta: float) -> void:
	if animal_data == null or animal_data.pet_interval <= 0:
		return
	pet_timer -= delta
	if pet_timer <= 0 and not wants_petting:
		wants_petting = true
		if heart_icon:
			heart_icon.visible = true
		wants_pet.emit()


func pet() -> bool:
	if not wants_petting:
		return false
	wants_petting = false
	pet_timer = animal_data.pet_interval
	satisfaction = minf(satisfaction + 0.15, 1.0)
	if heart_icon:
		heart_icon.visible = false
	was_petted.emit()
	return true
