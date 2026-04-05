extends Control

## Virtual joystick - always visible in bottom-left corner.

const BASE_SIZE: float = 140.0
const KNOB_SIZE: float = 50.0
const DEAD_ZONE: float = 12.0

var active: bool = false
var touch_index: int = -1
var stick_direction: Vector2 = Vector2.ZERO
var base_center_screen: Vector2 = Vector2.ZERO

var base_rect: ColorRect
var knob_rect: ColorRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100

	# Create base (dark semi-transparent square)
	base_rect = ColorRect.new()
	base_rect.name = "JoyBase"
	base_rect.color = Color(0, 0, 0, 0.4)
	base_rect.size = Vector2(BASE_SIZE, BASE_SIZE)
	base_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base_rect)

	# Create knob (white square)
	knob_rect = ColorRect.new()
	knob_rect.name = "JoyKnob"
	knob_rect.color = Color(1, 1, 1, 0.7)
	knob_rect.size = Vector2(KNOB_SIZE, KNOB_SIZE)
	knob_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(knob_rect)


func _process(_delta: float) -> void:
	GameManager.set_meta("joystick_input", stick_direction)

	# Keep joystick positioned at bottom-left
	var screen := get_viewport_rect().size
	var base_pos := Vector2(25, screen.y - BASE_SIZE - 90)
	base_rect.global_position = base_pos
	base_center_screen = base_pos + Vector2(BASE_SIZE / 2, BASE_SIZE / 2)

	# Knob follows stick direction
	var knob_offset := stick_direction * (BASE_SIZE / 2 - KNOB_SIZE / 2)
	knob_rect.global_position = base_center_screen - Vector2(KNOB_SIZE / 2, KNOB_SIZE / 2) + knob_offset


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _is_in_joystick_area(event.position) and not active:
				active = true
				touch_index = event.index
				_update_stick(event.position)
				get_viewport().set_input_as_handled()
		else:
			if event.index == touch_index:
				_release()
	elif event is InputEventScreenDrag:
		if event.index == touch_index and active:
			_update_stick(event.position)
			get_viewport().set_input_as_handled()
	# Mouse fallback for desktop testing
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if _is_in_joystick_area(event.position) and not active:
				active = true
				touch_index = 0
				_update_stick(event.position)
				get_viewport().set_input_as_handled()
		else:
			if active and touch_index == 0:
				_release()
	elif event is InputEventMouseMotion and active and touch_index == 0:
		_update_stick(event.position)
		get_viewport().set_input_as_handled()


func _update_stick(screen_pos: Vector2) -> void:
	var half := BASE_SIZE / 2
	var diff := screen_pos - base_center_screen
	if diff.length() > half:
		diff = diff.normalized() * half
	if diff.length() < DEAD_ZONE:
		stick_direction = Vector2.ZERO
	else:
		stick_direction = diff / half


func _release() -> void:
	active = false
	touch_index = -1
	stick_direction = Vector2.ZERO


func _is_in_joystick_area(pos: Vector2) -> bool:
	return pos.distance_to(base_center_screen) <= BASE_SIZE
