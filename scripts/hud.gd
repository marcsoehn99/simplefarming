extends CanvasLayer

signal tool_selected(index: int)
signal inventory_toggled()
signal map_toggled()

@onready var coins_label: Label = $TopBar/CoinsLabel
@onready var time_label: Label = $TopBar/TimeLabel
@onready var hotbar: HBoxContainer = $BottomBar/Hotbar
@onready var bag_button: Button = $BottomBar/BagButton
@onready var map_button: Button = $BottomBar/MapButton
@onready var tool_buttons: Array[Button] = []

var tool_names := ["Hacke", "Kanne", "Samen", "Hand", "Futter"]
# Icon positions in hotbar.png (4x4 grid, 64px each, 256x256)
# [grid_x, grid_y]
var tool_icons := [[0,0], [1,0], [2,0], [3,0], [0,1]]  # Hacke, Kanne, Korb, Haende, Futtertrog
var bag_icon_pos := [3, 1]   # Rucksack
var map_icon_pos := [2, 1]   # Map

var active_tool: int = 0
var icon_textures: Array[Texture2D] = []


func _ready() -> void:
	GameManager.coins_changed.connect(_on_coins_changed)
	GameManager.game_time_updated.connect(_on_time_updated)
	_update_coins(GameManager.coins)
	_update_time(0)
	_load_icons()
	_setup_hotbar()
	_setup_bag_button()
	_setup_map_button()


func _load_icons() -> void:
	var tex: Texture2D = load("res://assets/tiles/hotbar.png")
	if tex == null:
		return
	var sheet: Image = tex.get_image()
	var cell := 64
	# Extract tool icons
	for pos in tool_icons:
		var icon := _extract_icon(sheet, pos[0], pos[1], cell)
		icon_textures.append(icon)
	# Bag icon
	var bag_img := _extract_icon(sheet, bag_icon_pos[0], bag_icon_pos[1], cell)
	if bag_button:
		bag_button.icon = bag_img
		bag_button.text = ""
		bag_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bag_button.expand_icon = true
	# Map icon
	var map_img := _extract_icon(sheet, map_icon_pos[0], map_icon_pos[1], cell)
	if map_button:
		map_button.icon = map_img
		map_button.text = ""
		map_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		map_button.expand_icon = true


func _extract_icon(sheet: Image, gx: int, gy: int, cell: int) -> ImageTexture:
	var icon := Image.create(cell, cell, false, Image.FORMAT_RGBA8)
	icon.blit_rect(sheet, Rect2i(gx * cell, gy * cell, cell, cell), Vector2i(0, 0))
	return ImageTexture.create_from_image(icon)


func _setup_hotbar() -> void:
	if hotbar == null:
		return
	for i in tool_names.size():
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(70, 70)
		btn.tooltip_text = tool_names[i]
		if i < icon_textures.size():
			btn.icon = icon_textures[i]
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			btn.expand_icon = true
			btn.text = ""
		else:
			btn.text = tool_names[i]
		btn.pressed.connect(func(): _select_tool(i))
		hotbar.add_child(btn)
		tool_buttons.append(btn)
	_highlight_tool(0)


func _setup_bag_button() -> void:
	if bag_button:
		bag_button.custom_minimum_size = Vector2(70, 70)
		bag_button.pressed.connect(func(): inventory_toggled.emit())


func _setup_map_button() -> void:
	if map_button:
		map_button.custom_minimum_size = Vector2(70, 70)
		map_button.pressed.connect(func(): map_toggled.emit())


func _select_tool(index: int) -> void:
	active_tool = index
	_highlight_tool(index)
	tool_selected.emit(index)


func _highlight_tool(index: int) -> void:
	for i in tool_buttons.size():
		if i == index:
			tool_buttons[i].modulate = Color.WHITE
			tool_buttons[i].add_theme_stylebox_override("normal", _create_highlight_style())
		else:
			tool_buttons[i].modulate = Color.WHITE
			tool_buttons[i].remove_theme_stylebox_override("normal")


func _create_highlight_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.25)
	style.border_color = Color.WHITE
	style.border_width_bottom = 3
	style.border_width_top = 3
	style.border_width_left = 3
	style.border_width_right = 3
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	return style


func _on_coins_changed(amount: int) -> void:
	_update_coins(amount)


func _on_time_updated(minutes: int) -> void:
	_update_time(minutes)


func _update_coins(amount: int) -> void:
	if coins_label:
		coins_label.text = "Muenzen: %d" % amount


func _update_time(_minutes: int) -> void:
	if time_label:
		time_label.text = GameManager.get_time_string()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tool_1"):
		_select_tool(0)
	elif event.is_action_pressed("tool_2"):
		_select_tool(1)
	elif event.is_action_pressed("tool_3"):
		_select_tool(2)
	elif event.is_action_pressed("tool_4"):
		_select_tool(3)
	elif event.is_action_pressed("tool_5"):
		_select_tool(4)
	elif event.is_action_pressed("toggle_inventory"):
		inventory_toggled.emit()
	elif event.is_action_pressed("toggle_map"):
		map_toggled.emit()
