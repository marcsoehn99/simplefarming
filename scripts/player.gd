extends CharacterBody2D

signal tool_used(tool_name: String, tile_pos: Vector2i)

enum Tool { HOE, WATERING_CAN, SEEDS, HAND, FEED_BUCKET }

const SPEED: float = 200.0
const TILE_SIZE: int = 128
const PLAYER_DRAG_RADIUS: float = 80.0

var current_tool: Tool = Tool.HOE
var selected_seed: String = "carrot_seed"
var facing_direction: Vector2 = Vector2.DOWN
var is_using_tool: bool = false

# Touch drag-to-move
var is_dragging: bool = false
var drag_started: bool = false
var drag_touch_index: int = -1
var drag_direction: Vector2 = Vector2.ZERO
var drag_start_pos: Vector2 = Vector2.ZERO
const DRAG_THRESHOLD: float = 30.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var interaction_area: Area2D = $InteractionArea

var player_sprites: Node = null


func _ready() -> void:
	# Load animated farmer lady sprites
	var script: GDScript = load("res://scripts/player_sprites.gd")
	var handler: Node = script.new()
	handler.setup_player_sprite(self)
	player_sprites = handler
	add_child(handler)
	_update_facing_sprite()


func _physics_process(_delta: float) -> void:
	if is_using_tool:
		return

	var keyboard_dir := _get_keyboard_direction()

	if keyboard_dir != Vector2.ZERO:
		is_dragging = false
		velocity = keyboard_dir * SPEED
		facing_direction = keyboard_dir.normalized()
	elif is_dragging and drag_started and drag_direction.length() > 0.1:
		velocity = drag_direction * SPEED
		facing_direction = drag_direction.normalized()
	else:
		velocity = Vector2.ZERO

	var is_moving := velocity.length() > 0
	if is_moving:
		_update_facing_sprite()
	# Update animated sprite
	if player_sprites and player_sprites.has_method("update_animation"):
		player_sprites.update_animation(facing_direction, is_moving)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	# Keyboard tool switching
	if event.is_action_pressed("tool_1"):
		current_tool = Tool.HOE
	elif event.is_action_pressed("tool_2"):
		current_tool = Tool.WATERING_CAN
	elif event.is_action_pressed("tool_3"):
		current_tool = Tool.SEEDS
	elif event.is_action_pressed("tool_4"):
		current_tool = Tool.HAND
	elif event.is_action_pressed("tool_5"):
		current_tool = Tool.FEED_BUCKET
	elif event.is_action_pressed("use_tool"):
		_use_current_tool()
	elif event.is_action_pressed("interact"):
		_use_current_tool()

	# Touch input
	if event is InputEventScreenTouch:
		_handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event)
	# Mouse fallback (for desktop testing)
	elif event is InputEventMouseButton:
		_handle_mouse(event)
	elif event is InputEventMouseMotion and is_dragging:
		_handle_mouse_drag(event)


func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		# Ignore touches on bottom 80px (hotbar)
		if event.position.y > get_viewport_rect().size.y - 80:
			return
		# Ignore touches in joystick area (bottom-left 200x200)
		if event.position.x < 200 and event.position.y > get_viewport_rect().size.y - 250:
			return
		var world_pos := _screen_to_world(event.position)
		var dist_to_player := world_pos.distance_to(global_position)
		if dist_to_player <= PLAYER_DRAG_RADIUS:
			# Touch on player: prepare for potential drag
			is_dragging = true
			drag_started = false
			drag_touch_index = event.index
			drag_start_pos = event.position
			drag_direction = Vector2.ZERO
		else:
			# Touch elsewhere: use tool at that tile
			var tile_pos := Vector2i(world_pos) / TILE_SIZE
			facing_direction = (world_pos - global_position).normalized()
			_update_facing_sprite()
			_use_tool_at_tile(tile_pos)
	else:
		# Release
		if event.index == drag_touch_index:
			is_dragging = false
			drag_started = false
			drag_touch_index = -1
			drag_direction = Vector2.ZERO


func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index == drag_touch_index and is_dragging:
		# Only start moving after dragging past threshold
		if not drag_started:
			if event.position.distance_to(drag_start_pos) > DRAG_THRESHOLD:
				drag_started = true
		if drag_started:
			var world_pos := _screen_to_world(event.position)
			var diff := world_pos - global_position
			if diff.length() > 20.0:
				drag_direction = diff.normalized()
			else:
				drag_direction = Vector2.ZERO


func _handle_mouse(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if event.position.y > get_viewport_rect().size.y - 80:
				return
			var world_pos := _screen_to_world(event.position)
			var dist_to_player := world_pos.distance_to(global_position)
			if dist_to_player <= PLAYER_DRAG_RADIUS:
				is_dragging = true
				drag_started = false
				drag_start_pos = event.position
				drag_direction = Vector2.ZERO
			else:
				var tile_pos := Vector2i(world_pos) / TILE_SIZE
				facing_direction = (world_pos - global_position).normalized()
				_update_facing_sprite()
				_use_tool_at_tile(tile_pos)
		else:
			is_dragging = false
			drag_started = false
			drag_direction = Vector2.ZERO
	elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		_use_current_tool()


func _handle_mouse_drag(event: InputEventMouseMotion) -> void:
	if is_dragging:
		if not drag_started:
			if event.position.distance_to(drag_start_pos) > DRAG_THRESHOLD:
				drag_started = true
		if drag_started:
			var world_pos := _screen_to_world(event.position)
			var diff := world_pos - global_position
			if diff.length() > 20.0:
				drag_direction = diff.normalized()
			else:
				drag_direction = Vector2.ZERO


func _screen_to_world(screen_pos: Vector2) -> Vector2:
	var camera := get_viewport().get_camera_2d()
	if camera:
		return camera.get_screen_center_position() - get_viewport_rect().size / 2 + screen_pos
	return screen_pos


func _use_tool_at_tile(tile_pos: Vector2i) -> void:
	tool_used.emit(Tool.keys()[current_tool], tile_pos)


func _use_current_tool() -> void:
	var target_pos := global_position + facing_direction * TILE_SIZE
	var tile_pos := Vector2i(target_pos) / TILE_SIZE
	tool_used.emit(Tool.keys()[current_tool], tile_pos)


func _get_keyboard_direction() -> Vector2:
	# Check virtual joystick first
	if GameManager.has_meta("joystick_input"):
		var joy_dir: Vector2 = GameManager.get_meta("joystick_input")
		if joy_dir.length() > 0.1:
			return joy_dir.normalized()
	# Keyboard
	var dir := Vector2.ZERO
	dir.x = Input.get_axis("move_left", "move_right")
	dir.y = Input.get_axis("move_up", "move_down")
	if dir.length() > 1.0:
		dir = dir.normalized()
	return dir


func _update_facing_sprite() -> void:
	if sprite == null:
		return
	if facing_direction.x < 0:
		sprite.flip_h = true
	elif facing_direction.x > 0:
		sprite.flip_h = false


func get_facing_tile() -> Vector2i:
	var target_pos := global_position + facing_direction * TILE_SIZE
	return Vector2i(target_pos) / TILE_SIZE


func set_tool(tool_index: int) -> void:
	if tool_index >= 0 and tool_index < Tool.size():
		current_tool = tool_index as Tool
