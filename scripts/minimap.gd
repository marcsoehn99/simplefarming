extends Control

## Fullscreen map overlay showing the farm layout with player position.

const MAP_SIZE: int = 64
const TILE_SIZE: int = 128

var is_open: bool = false
var player_ref: CharacterBody2D

# Colors matching the world tiles
var color_grass := Color(0.3, 0.65, 0.2)
var color_path := Color(0.7, 0.6, 0.4)
var color_fence := Color(0.5, 0.3, 0.1)
var color_farmhouse := Color(0.7, 0.2, 0.15)
var color_farmland := Color(0.4, 0.7, 0.3, 0.3)
var color_pen := Color(0.6, 0.5, 0.2, 0.3)
var color_player := Color(1.0, 0.2, 0.2)
var color_animal := Color(1.0, 0.8, 0.0)
var color_farm_tile := Color(0.6, 0.4, 0.2)

# Map areas from world.gd constants
var farmland_rect := Rect2i(10, 2, 30, 24)
var pen_rect := Rect2i(2, 22, 8, 6)
var farmhouse_pos := Vector2i(2, 16)

@onready var map_texture_rect: TextureRect = $Panel/MapTexture
@onready var title_label: Label = $Panel/TitleLabel
@onready var legend: VBoxContainer = $Panel/Legend
@onready var close_btn: Button = $Panel/CloseButton
var _close_btn_custom: Button


func _ready() -> void:
	visible = false
	# Remove old close button from scene
	if close_btn:
		close_btn.queue_free()
	# Add properly positioned one
	_close_btn_custom = Button.new()
	_close_btn_custom.text = "X"
	_close_btn_custom.custom_minimum_size = Vector2(50, 50)
	_close_btn_custom.size = Vector2(50, 50)
	_close_btn_custom.pressed.connect(close)
	_close_btn_custom.z_index = 10
	add_child(_close_btn_custom)


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func open() -> void:
	is_open = true
	visible = true
	_render_map()


func close() -> void:
	is_open = false
	visible = false


func _process(_delta: float) -> void:
	if is_open:
		_render_map()
		if _close_btn_custom:
			_close_btn_custom.global_position = global_position + Vector2(size.x - 58, 8)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_map"):
		toggle()


func _render_map() -> void:
	var map_pixel_size := 512
	var scale_factor: float = float(map_pixel_size) / MAP_SIZE
	var img := Image.create(map_pixel_size, map_pixel_size, false, Image.FORMAT_RGBA8)

	# Background: grass
	img.fill(color_grass)

	# Farmland area (lighter green)
	_fill_rect_on_map(img, farmland_rect, Color(0.35, 0.75, 0.25), scale_factor)

	# Pen area (slightly different)
	_fill_rect_on_map(img, pen_rect, Color(0.45, 0.6, 0.25), scale_factor)

	# Farmhouse
	_fill_rect_on_map(img, Rect2i(farmhouse_pos.x, farmhouse_pos.y, 4, 4), color_farmhouse, scale_factor)

	# Paths
	for x in range(farmhouse_pos.x + 4, farmland_rect.position.x + 1):
		_fill_rect_on_map(img, Rect2i(x, farmhouse_pos.y + 2, 1, 1), color_path, scale_factor)
	for y in range(farmhouse_pos.y + 4, pen_rect.position.y + 1):
		_fill_rect_on_map(img, Rect2i(farmhouse_pos.x + 2, y, 1, 1), color_path, scale_factor)

	# Fence around pen
	for x in range(pen_rect.position.x, pen_rect.end.x):
		_fill_rect_on_map(img, Rect2i(x, pen_rect.position.y, 1, 1), color_fence, scale_factor)
		_fill_rect_on_map(img, Rect2i(x, pen_rect.end.y - 1, 1, 1), color_fence, scale_factor)
	for y in range(pen_rect.position.y, pen_rect.end.y):
		_fill_rect_on_map(img, Rect2i(pen_rect.position.x, y, 1, 1), color_fence, scale_factor)
		_fill_rect_on_map(img, Rect2i(pen_rect.end.x - 1, y, 1, 1), color_fence, scale_factor)

	# Farm tiles (tilled soil)
	var world := get_tree().current_scene
	if world and world.has_method("_is_farmland_area"):
		for pos in world.farm_tiles:
			_fill_rect_on_map(img, Rect2i(pos.x, pos.y, 1, 1), color_farm_tile, scale_factor)

	# Animals
	if world:
		var animals_parent := world.get_node_or_null("Animals")
		if animals_parent:
			for animal in animals_parent.get_children():
				var tile_x := int(animal.global_position.x / TILE_SIZE)
				var tile_y := int(animal.global_position.y / TILE_SIZE)
				_fill_rect_on_map(img, Rect2i(tile_x, tile_y, 1, 1), color_animal, scale_factor)

	# Player position (big red dot)
	if player_ref:
		var px := int(player_ref.global_position.x / TILE_SIZE)
		var py := int(player_ref.global_position.y / TILE_SIZE)
		# Draw 3x3 player marker
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				_fill_rect_on_map(img, Rect2i(px + dx, py + dy, 1, 1), color_player, scale_factor)

	# Labels on map
	var texture := ImageTexture.create_from_image(img)
	if map_texture_rect:
		map_texture_rect.texture = texture


func _fill_rect_on_map(img: Image, rect: Rect2i, color: Color, sf: float) -> void:
	var x0 := clampi(int(rect.position.x * sf), 0, img.get_width() - 1)
	var y0 := clampi(int(rect.position.y * sf), 0, img.get_height() - 1)
	var x1 := clampi(int(rect.end.x * sf), 0, img.get_width())
	var y1 := clampi(int(rect.end.y * sf), 0, img.get_height())
	for x in range(x0, x1):
		for y in range(y0, y1):
			img.set_pixel(x, y, color)
