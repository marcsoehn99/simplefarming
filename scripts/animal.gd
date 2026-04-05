extends CharacterBody2D

signal became_hungry()
signal was_fed()

var animal_data: AnimalResource
var hunger_timer: float = 0.0
var is_hungry: bool = false
var satisfaction: float = 1.0
var wander_timer: float = 0.0
var wander_direction: Vector2 = Vector2.ZERO
var pen_rect: Rect2 = Rect2(0, 0, 2560, 2048)

const WANDER_INTERVAL_MIN: float = 2.0
const WANDER_INTERVAL_MAX: float = 5.0
const IDLE_CHANCE: float = 0.3

@onready var sprite: Sprite2D = $Sprite2D
@onready var hunger_icon: Sprite2D = $HungerIcon


func _ready() -> void:
	if hunger_icon:
		hunger_icon.visible = false
	_pick_new_wander()


func setup(data: AnimalResource, pen: Rect2) -> void:
	animal_data = data
	pen_rect = pen
	hunger_timer = data.hunger_interval * randf_range(0.5, 1.0)


func _physics_process(delta: float) -> void:
	_update_hunger(delta)
	_update_wander(delta)
	move_and_slide()
	_clamp_to_pen()


func _update_hunger(delta: float) -> void:
	if animal_data == null:
		return
	hunger_timer -= delta
	if hunger_timer <= 0 and not is_hungry:
		is_hungry = true
		if hunger_icon:
			hunger_icon.visible = true
		became_hungry.emit()


func _update_wander(delta: float) -> void:
	wander_timer -= delta
	if wander_timer <= 0:
		_pick_new_wander()
	if wander_direction != Vector2.ZERO and animal_data:
		velocity = wander_direction * animal_data.move_speed
		if sprite:
			sprite.flip_h = wander_direction.x < 0
	else:
		velocity = Vector2.ZERO


func _pick_new_wander() -> void:
	wander_timer = randf_range(WANDER_INTERVAL_MIN, WANDER_INTERVAL_MAX)
	if randf() < IDLE_CHANCE:
		wander_direction = Vector2.ZERO
		return
	# 8 directions
	var directions := [
		Vector2.UP, Vector2(1, -1).normalized(), Vector2.RIGHT,
		Vector2(1, 1).normalized(), Vector2.DOWN, Vector2(-1, 1).normalized(),
		Vector2.LEFT, Vector2(-1, -1).normalized()
	]
	wander_direction = directions[randi() % directions.size()]


func _clamp_to_pen() -> void:
	global_position.x = clampf(global_position.x, pen_rect.position.x, pen_rect.end.x)
	global_position.y = clampf(global_position.y, pen_rect.position.y, pen_rect.end.y)


func feed(food_item_id: String) -> bool:
	if animal_data == null:
		return false
	if not is_hungry:
		return false
	if food_item_id not in animal_data.accepted_food:
		return false
	is_hungry = false
	hunger_timer = animal_data.hunger_interval
	satisfaction = minf(satisfaction + 0.25, 1.0)
	if hunger_icon:
		hunger_icon.visible = false
	was_fed.emit()
	return true


func get_satisfaction() -> float:
	return satisfaction


func decrease_satisfaction(amount: float) -> void:
	satisfaction = maxf(satisfaction - amount, 0.0)
