extends Node2D

const TILE_SIZE: int = 128
const MAP_SIZE: int = 64
const FARMLAND_RECT := Rect2i(10, 2, 30, 24)
const PEN_RECT := Rect2i(2, 22, 8, 6)
const FARMHOUSE_POS := Vector2i(2, 16)

var farm_tiles: Dictionary = {}
var farm_tile_scene: PackedScene
var shop_open: bool = false

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var farm_node: Node2D = $FarmTiles
@onready var animals_node: Node2D = $Animals
@onready var player: CharacterBody2D = $Player
@onready var hud: CanvasLayer = $UI
@onready var inventory_ui: Control = $UI/InventoryUI
@onready var shop_ui: Control = $UI/ShopUI
@onready var map_ui: Control = $UI/MapUI


func _ready() -> void:
	farm_tile_scene = _create_farm_tile_scene()
	_setup_tileset()
	_setup_ground()
	_setup_farmhouse_sprite()
	_setup_player_sprite()
	_connect_signals()
	player.global_position = Vector2(FARMHOUSE_POS.x + 5, FARMHOUSE_POS.y + 2) * TILE_SIZE
	# Spawn Hund und Katze als Start-Tiere
	spawn_animal("dog")
	spawn_animal("cat")


func _connect_signals() -> void:
	player.tool_used.connect(_on_tool_used)
	if hud:
		hud.tool_selected.connect(func(idx): player.set_tool(idx))
		hud.inventory_toggled.connect(func(): inventory_ui.toggle())
		hud.map_toggled.connect(_toggle_map)
	if map_ui:
		map_ui.player_ref = player
	if shop_ui:
		shop_ui.purchase_made.connect(_on_purchase)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_try_open_shop()


func _try_open_shop() -> void:
	var player_tile := Vector2i(player.global_position) / TILE_SIZE
	if player_tile.distance_to(FARMHOUSE_POS + Vector2i(2, 2)) < 6:
		shop_ui.toggle()


func _is_farmhouse_tile(tile_pos: Vector2i) -> bool:
	return tile_pos.x >= FARMHOUSE_POS.x and tile_pos.x < FARMHOUSE_POS.x + 4 \
		and tile_pos.y >= FARMHOUSE_POS.y and tile_pos.y < FARMHOUSE_POS.y + 4


func _setup_tileset() -> void:
	# Fix tile rendering gaps
	ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var tileset := ground_layer.tile_set
	if tileset == null:
		tileset = TileSet.new()
		tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
		ground_layer.tile_set = tileset
	tileset.set_meta("use_texture_padding", true)

	# Load grass spritesheet
	var sheet_tex := load("res://assets/tiles/newtiles.png")
	var sheet_img: Image
	if sheet_tex:
		sheet_img = sheet_tex.get_image()

	# Load soil spritesheets
	var soil_tex: Texture2D = load("res://assets/tiles/soil.png")
	var soil_img: Image
	if soil_tex:
		soil_img = soil_tex.get_image()

	var planted_tex: Texture2D = load("res://assets/tiles/plantedsoil.png")
	var planted_img: Image
	if planted_tex:
		planted_img = planted_tex.get_image()

	var fence_h_tex: Texture2D = load("res://assets/tiles/fence_h.png")
	var fence_v_tex: Texture2D = load("res://assets/tiles/fence_v.png")
	var fence_corner_tex: Texture2D = load("res://assets/tiles/fence_corner.png")
	var fence_gate_tex: Texture2D = load("res://assets/tiles/fence_gate.png")

	var path_tex: Texture2D = load("res://assets/tiles/gravelpath.png")
	var path_img: Image
	if path_tex:
		path_img = path_tex.get_image()

	var watered_tex: Texture2D = load("res://assets/tiles/wateredsoil.png")
	var watered_img: Image
	if watered_tex:
		watered_img = watered_tex.get_image()

	# Atlas layout:
	# 0 = Grass A (R1T1)
	# 1 = Grass B (R1T2)
	# 2 = Grass C (R1T3)
	# 3 = Deko: Kaefer (R2T2) - punktuell
	# 4 = Deko: Bunte Blumen (R3T2) - punktuell
	# 5 = Deko: Pilze (R4T2) - punktuell
	# 6 = Soil/Acker (soil.png R1T3)
	# 7 = Planted Soil (plantedsoil.png R4T2)
	# 8 = Watered Soil (wateredsoil.png R1T1)
	# 9 = Path (gravelpath.png)
	# 10 = Fence horizontal (woodenfence.png R3T3)
	# 11 = Fence vertical (woodenfence.png R1T1)
	# 12 = Corner top-left (woodenfence.png R4T1)
	# 13 = Corner top-right (R4T1 flipped H)
	# 14 = Corner bottom-left (R4T1 flipped V)
	# 15 = Corner bottom-right (R4T1 flipped H+V)
	# 16 = Gate left (woodenfence.png R2T1)
	# 17 = Gate right (R2T1 flipped H)
	# 18 = Farmhouse (placeholder)
	var total_tiles := 19
	var atlas_img := Image.create(TILE_SIZE * total_tiles, TILE_SIZE, false, Image.FORMAT_RGBA8)

	# Grass tiles from newtiles.png
	var grass_grid := [
		[0, 0],  # 0: Grass A
		[1, 0],  # 1: Grass B
		[2, 0],  # 2: Grass C
		[1, 1],  # 3: Deko Kaefer
		[1, 2],  # 4: Deko Blumen
		[1, 3],  # 5: Deko Pilze
	]

	if sheet_img:
		for i in grass_grid.size():
			var t := _extract_and_scale(sheet_img, grass_grid[i][0], grass_grid[i][1], 32)
			atlas_img.blit_rect(t, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(i * TILE_SIZE, 0))

	# 6 = Soil (soil.png R1T3 - dark earth with small stones)
	if soil_img:
		var soil_t := _extract_and_scale(soil_img, 2, 0, 32)
		atlas_img.blit_rect(soil_t, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(6 * TILE_SIZE, 0))

	# 7 = Planted soil (plantedsoil.png R4T2 - sprouts on brown earth)
	if planted_img:
		var planted_t := _extract_and_scale(planted_img, 1, 3, 32)
		atlas_img.blit_rect(planted_t, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(7 * TILE_SIZE, 0))

	# 8 = Watered soil (wateredsoil.png R4T2 - plant with water drops)
	if watered_img:
		var watered_t := _extract_and_scale(watered_img, 1, 3, 32)
		atlas_img.blit_rect(watered_t, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(8 * TILE_SIZE, 0))

	# Path tile from gravelpath.png (R4T2 = sandy path)
	if path_img:
		var path_t := _extract_and_scale(path_img, 1, 3, 32)
		atlas_img.blit_rect(path_t, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(9 * TILE_SIZE, 0))
	else:
		_fill_tile_region(atlas_img, 9, Color(0.7, 0.6, 0.4))    # Path fallback
	# Fence tiles from individual PixelLab PNGs (32x32 each, transparent bg)
	# 10 = Horizontal fence
	_blit_single_tile(atlas_img, fence_h_tex, 10)
	# 11 = Vertical fence
	_blit_single_tile(atlas_img, fence_v_tex, 11)
	# 12 = Corner top-left (original)
	_blit_single_tile(atlas_img, fence_corner_tex, 12)
	# 13 = Corner top-right (flipped H)
	_blit_single_tile_flipped(atlas_img, fence_corner_tex, 13, true, false)
	# 14 = Corner bottom-left (flipped V)
	_blit_single_tile_flipped(atlas_img, fence_corner_tex, 14, false, true)
	# 15 = Corner bottom-right (flipped H+V)
	_blit_single_tile_flipped(atlas_img, fence_corner_tex, 15, true, true)
	# 16 = Gate left (original)
	_blit_single_tile(atlas_img, fence_gate_tex, 16)
	# 17 = Gate right (flipped H)
	_blit_single_tile_flipped(atlas_img, fence_gate_tex, 17, true, false)

	_fill_tile_region(atlas_img, 18, Color(0.7, 0.2, 0.15))  # Farmhouse placeholder

	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(atlas_img)
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)

	for x in total_tiles:
		source.create_tile(Vector2i(x, 0))

	tileset.add_source(source, 0)


func _blit_single_tile(atlas: Image, tex: Texture2D, idx: int) -> void:
	if tex == null:
		return
	var img: Image = tex.get_image()
	img.resize(TILE_SIZE, TILE_SIZE, Image.INTERPOLATE_NEAREST)
	atlas.blit_rect(img, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(idx * TILE_SIZE, 0))


func _blit_single_tile_flipped(atlas: Image, tex: Texture2D, idx: int, flip_h: bool, flip_v: bool) -> void:
	if tex == null:
		return
	var img: Image = tex.get_image()
	img.resize(TILE_SIZE, TILE_SIZE, Image.INTERPOLATE_NEAREST)
	if flip_h:
		img.flip_x()
	if flip_v:
		img.flip_y()
	atlas.blit_rect(img, Rect2i(0, 0, TILE_SIZE, TILE_SIZE), Vector2i(idx * TILE_SIZE, 0))


func _remove_green_bg(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var px: Color = img.get_pixel(x, y)
			# Remove green grass background pixels
			if px.g > 0.4 and px.g > px.r * 1.3 and px.g > px.b * 1.3:
				img.set_pixel(x, y, Color(0, 0, 0, 0))


func _extract_and_scale(sheet: Image, grid_x: int, grid_y: int, cell_size: int) -> Image:
	var sheet_w := sheet.get_width()
	var start_x: int
	var start_y: int
	var grab_size: int

	if sheet_w == 131:
		# PixelLab 131x131 format: 1px border + 32px tile + 1px grid, repeating
		# Tile starts at: 1 + 33 * index, each tile is 32px
		start_x = 1 + grid_x * 33 + 2
		start_y = 1 + grid_y * 33 + 2
		grab_size = cell_size - 4  # crop 2px from each side
	else:
		# Clean 128x128 format: straight 32x32 grid
		start_x = grid_x * cell_size + 1
		start_y = grid_y * cell_size + 1
		grab_size = cell_size - 2  # crop 1px from each side

	var tile := Image.create(grab_size, grab_size, false, Image.FORMAT_RGBA8)
	tile.blit_rect(sheet, Rect2i(start_x, start_y, grab_size, grab_size), Vector2i(0, 0))
	tile.resize(TILE_SIZE, TILE_SIZE, Image.INTERPOLATE_NEAREST)
	return tile


func _fill_tile_region(img: Image, tile_x: int, color: Color) -> void:
	for x in TILE_SIZE:
		for y in TILE_SIZE:
			img.set_pixel(tile_x * TILE_SIZE + x, y, color)


func _setup_ground() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345

	# Fill map: mostly tiles 0-2 (main grass), with rare deko tiles 3-5
	for x in MAP_SIZE:
		for y in MAP_SIZE:
			var roll := rng.randi_range(0, 100)
			var tile_idx: int
			if roll < 75:
				tile_idx = 0  # Grass A (Zweig) - ueberwiegend
			elif roll < 87:
				tile_idx = 1  # Grass B (Steine)
			elif roll < 95:
				tile_idx = 2  # Grass C (Blumen)
			elif roll < 97:
				tile_idx = 3  # Deko: Kaefer (selten)
			elif roll < 99:
				tile_idx = 4  # Deko: Bunte Blumen (selten)
			else:
				tile_idx = 5  # Deko: Pilze (selten)
			ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(tile_idx, 0))

	# Farmhouse area - keep grass tiles, sprite overlay handles the visuals

	# Path from farmhouse to farmland (index 9)
	for x in range(FARMHOUSE_POS.x + 4, FARMLAND_RECT.position.x + 1):
		ground_layer.set_cell(Vector2i(x, FARMHOUSE_POS.y + 2), 0, Vector2i(9, 0))

	# Path from farmhouse down to pen
	for y in range(FARMHOUSE_POS.y + 4, PEN_RECT.position.y + 1):
		ground_layer.set_cell(Vector2i(FARMHOUSE_POS.x + 2, y), 0, Vector2i(9, 0))

	# Horizontal path to pen
	for x in range(FARMHOUSE_POS.x + 2, PEN_RECT.position.x + 1):
		ground_layer.set_cell(Vector2i(x, PEN_RECT.position.y), 0, Vector2i(9, 0))

	# Fence around pen
	var px := PEN_RECT.position.x
	var py := PEN_RECT.position.y
	var ex := PEN_RECT.end.x - 1
	var ey := PEN_RECT.end.y - 1

	# Corners
	ground_layer.set_cell(Vector2i(px, py), 0, Vector2i(12, 0))  # top-left
	ground_layer.set_cell(Vector2i(ex, py), 0, Vector2i(13, 0))  # top-right
	ground_layer.set_cell(Vector2i(px, ey), 0, Vector2i(14, 0))  # bottom-left
	ground_layer.set_cell(Vector2i(ex, ey), 0, Vector2i(15, 0))  # bottom-right

	# Horizontal fences top/bottom (between corners)
	for x in range(px + 1, ex):
		ground_layer.set_cell(Vector2i(x, py), 0, Vector2i(10, 0))  # top
		ground_layer.set_cell(Vector2i(x, ey), 0, Vector2i(10, 0))  # bottom

	# Vertical fences left/right (between corners)
	for y in range(py + 1, ey):
		ground_layer.set_cell(Vector2i(px, y), 0, Vector2i(11, 0))  # left
		ground_layer.set_cell(Vector2i(ex, y), 0, Vector2i(11, 0))  # right

	# Gate at bottom center (two tiles: left + right half)
	var gate_x := px + PEN_RECT.size.x / 2 - 1
	ground_layer.set_cell(Vector2i(gate_x, ey), 0, Vector2i(16, 0))      # gate left
	ground_layer.set_cell(Vector2i(gate_x + 1, ey), 0, Vector2i(17, 0))  # gate right

	# Placeholder labels
	_add_area_label("FARMHAUS\n(E = Shop)", Vector2(FARMHOUSE_POS.x + 2, FARMHOUSE_POS.y + 2) * TILE_SIZE, Color.WHITE)
	_add_area_label("FARMLAND\n(1=Hacke, Leertaste)", Vector2(FARMLAND_RECT.position.x + 10, FARMLAND_RECT.position.y + 5) * TILE_SIZE, Color.WHITE)
	_add_area_label("TIERGATTER", Vector2(PEN_RECT.position.x + 4, PEN_RECT.position.y + 3) * TILE_SIZE, Color.WHITE)
	_add_area_label("WEG", Vector2(FARMHOUSE_POS.x + 6, FARMHOUSE_POS.y + 2) * TILE_SIZE, Color(1, 1, 1, 0.6))
	_add_area_label("ZAUN", Vector2(PEN_RECT.position.x, PEN_RECT.position.y - 0.5) * TILE_SIZE, Color(1, 1, 1, 0.6))
	_add_area_label("GRAS", Vector2(0, 2) * TILE_SIZE, Color(1, 1, 1, 0.5))


func _setup_farmhouse_sprite() -> void:
	var tex: Texture2D = load("res://assets/tiles/cozy-red-roof-farmhouse.png")
	if tex == null:
		return
	var img: Image = tex.get_image()
	# Remove background color (sample top-left corner pixel as bg)
	var bg_color: Color = img.get_pixel(0, 0)
	var threshold := 0.15
	for y in img.get_height():
		for x in img.get_width():
			var px: Color = img.get_pixel(x, y)
			if absf(px.r - bg_color.r) < threshold and absf(px.g - bg_color.g) < threshold and absf(px.b - bg_color.b) < threshold:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	var farmhouse_sprite := Sprite2D.new()
	farmhouse_sprite.name = "FarmhouseSprite"
	farmhouse_sprite.texture = ImageTexture.create_from_image(img)
	# Center on farmhouse tiles (4x4 = 512x512 area)
	var center_x: float = (FARMHOUSE_POS.x + 2) * TILE_SIZE
	var center_y: float = (FARMHOUSE_POS.y + 2) * TILE_SIZE
	farmhouse_sprite.global_position = Vector2(center_x, center_y)
	# Scale slightly larger than 4x4 tile area to cover red placeholder
	var scale_x: float = (5.0 * TILE_SIZE) / img.get_width()
	var scale_y: float = (5.0 * TILE_SIZE) / img.get_height()
	farmhouse_sprite.scale = Vector2(scale_x, scale_y)
	farmhouse_sprite.z_index = 1
	var buildings: Node2D = $Buildings
	buildings.add_child(farmhouse_sprite)

	# Add collision body matching the visible house sprite
	var farmhouse_body := StaticBody2D.new()
	farmhouse_body.name = "FarmhouseCollision"
	farmhouse_body.global_position = Vector2(center_x, center_y)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	# Match the scaled sprite size (5 tiles wide, 4 tiles tall for the building part)
	shape.size = Vector2(2.5 * TILE_SIZE, 2.0 * TILE_SIZE)
	collision.shape = shape
	collision.position = Vector2(0, 0.3 * TILE_SIZE)
	farmhouse_body.add_child(collision)
	buildings.add_child(farmhouse_body)


func _setup_player_sprite() -> void:
	var sprite: Sprite2D = player.get_node("Sprite2D")
	if sprite and sprite.texture == null:
		var img := Image.create(64, 96, false, Image.FORMAT_RGBA8)
		# Body
		for x in range(16, 48):
			for y in range(20, 80):
				img.set_pixel(x, y, Color(0.2, 0.4, 0.8))
		# Head
		for x in range(20, 44):
			for y in range(0, 30):
				img.set_pixel(x, y, Color(0.9, 0.75, 0.6))
		# Hat
		for x in range(12, 52):
			for y in range(0, 10):
				img.set_pixel(x, y, Color(0.8, 0.7, 0.3))
		sprite.texture = ImageTexture.create_from_image(img)


func _on_tool_used(tool_name: String, tile_pos: Vector2i) -> void:
	# Tap on farmhouse opens shop regardless of tool
	if _is_farmhouse_tile(tile_pos):
		shop_ui.toggle()
		return
	match tool_name:
		"HOE":
			_use_hoe(tile_pos)
		"WATERING_CAN":
			_use_watering_can(tile_pos)
		"SEEDS":
			_use_seeds(tile_pos)
		"HAND":
			_use_hand(tile_pos)
		"FEED_BUCKET":
			_use_feed_bucket(tile_pos)


func _use_hoe(tile_pos: Vector2i) -> void:
	if not _is_farmland_area(tile_pos):
		return
	if tile_pos in farm_tiles:
		return
	# Change ground tile to soil (index 6)
	ground_layer.set_cell(tile_pos, 0, Vector2i(6, 0))
	var tile := farm_tile_scene.instantiate()
	tile.tile_pos = tile_pos
	tile.position = Vector2(tile_pos) * TILE_SIZE + Vector2(TILE_SIZE / 2, TILE_SIZE / 2)
	farm_node.add_child(tile)
	farm_tiles[tile_pos] = tile


func _use_watering_can(tile_pos: Vector2i) -> void:
	var target := _find_nearest_farm_tile(tile_pos)
	if target == Vector2i(-1, -1):
		return
	farm_tiles[target].water()


func _use_seeds(tile_pos: Vector2i) -> void:
	var target := _find_nearest_farm_tile(tile_pos)
	if target == Vector2i(-1, -1):
		return
	tile_pos = target
	# Find first seed in inventory
	var seed_id := ""
	for id in ["carrot_seed", "tomato_seed", "wheat_seed", "cabbage_seed", "strawberry_seed", "corn_seed"]:
		if Inventory.has_item(id):
			seed_id = id
			break
	if seed_id == "":
		return
	if not Inventory.has_item(seed_id):
		return
	if farm_tiles[tile_pos].plant_seed(seed_id):
		Inventory.remove_item(seed_id)


func _use_hand(tile_pos: Vector2i) -> void:
	# Try harvest on tapped tile or nearby
	var target := _find_nearest_farm_tile(tile_pos)
	if target != Vector2i(-1, -1):
		var result: Dictionary = farm_tiles[target].harvest()
		if not result.is_empty():
			Inventory.add_item(result.item_id, result.count)
			return
	_try_pet_animal_near(tile_pos)
	_try_collect_product_near(tile_pos)


func _use_feed_bucket(tile_pos: Vector2i) -> void:
	var world_pos := Vector2(tile_pos) * TILE_SIZE
	for animal_node in animals_node.get_children():
		if animal_node.global_position.distance_to(world_pos) < TILE_SIZE * 2:
			if animal_node.is_hungry and animal_node.animal_data:
				var food_id: String = Inventory.has_any_of(animal_node.animal_data.accepted_food)
				if food_id != "":
					if animal_node.feed(food_id):
						Inventory.remove_item(food_id)
						return


func _try_pet_animal_near(tile_pos: Vector2i) -> void:
	var world_pos := Vector2(tile_pos) * TILE_SIZE
	for animal_node in animals_node.get_children():
		if animal_node.global_position.distance_to(world_pos) < TILE_SIZE * 2:
			if animal_node.has_method("pet"):
				animal_node.pet()
				return


func _try_collect_product_near(tile_pos: Vector2i) -> void:
	var world_pos := Vector2(tile_pos) * TILE_SIZE
	for animal_node in animals_node.get_children():
		if animal_node.global_position.distance_to(world_pos) < TILE_SIZE * 2:
			if animal_node.has_method("collect_product"):
				var result: Dictionary = animal_node.collect_product()
				if not result.is_empty():
					Inventory.add_item(result.item_id, result.count)
					return


func _toggle_map() -> void:
	if map_ui:
		map_ui.toggle()


func _on_purchase(item_id: String) -> void:
	if item_id.begins_with("animal:"):
		spawn_animal(item_id.substr(7))


func spawn_animal(animal_id: String) -> void:
	var data := ItemDatabase.get_animal(animal_id)
	if data == null:
		return
	var animal_node: CharacterBody2D
	var move_rect: Rect2
	if data.animal_type == AnimalResource.AnimalType.PET:
		# Pets roam the whole farm freely
		animal_node = _create_pet_animal()
		move_rect = Rect2(
			Vector2(TILE_SIZE, TILE_SIZE),
			Vector2(MAP_SIZE - 2, MAP_SIZE - 2) * TILE_SIZE
		)
		# Spawn near farmhouse
		animal_node.global_position = Vector2(FARMHOUSE_POS.x + 5, FARMHOUSE_POS.y + 4) * TILE_SIZE + Vector2(randf() * 256, randf() * 256)
	else:
		# Production animals stay in the pen
		move_rect = Rect2(
			Vector2(PEN_RECT.position) * TILE_SIZE + Vector2(TILE_SIZE * 2, TILE_SIZE * 2),
			Vector2(PEN_RECT.size) * TILE_SIZE - Vector2(TILE_SIZE * 4, TILE_SIZE * 4)
		)
		animal_node = _create_production_animal()
		animal_node.global_position = move_rect.position + Vector2(
			randf() * move_rect.size.x, randf() * move_rect.size.y
		)
	animal_node.setup(data, move_rect)
	# Name label above animal
	var name_label := Label.new()
	name_label.name = "NameLabel"
	name_label.text = data.display_name
	name_label.position = Vector2(-40, -70)
	name_label.add_theme_font_size_override("font_size", 14)
	name_label.add_theme_color_override("font_color", Color.YELLOW)
	animal_node.add_child(name_label)
	animals_node.add_child(animal_node)


func _is_farmland_area(pos: Vector2i) -> bool:
	return FARMLAND_RECT.has_point(pos)


func _find_nearest_farm_tile(tile_pos: Vector2i) -> Vector2i:
	# Check exact tile first
	if tile_pos in farm_tiles:
		return tile_pos
	# Check neighbors (3x3 area around tapped tile)
	var best := Vector2i(-1, -1)
	var best_dist := 999.0
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var check := tile_pos + Vector2i(dx, dy)
			if check in farm_tiles:
				var dist := Vector2(tile_pos - check).length()
				if dist < best_dist:
					best_dist = dist
					best = check
	return best


func _add_area_label(text: String, pos: Vector2, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.global_position = pos - Vector2(60, 20)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)


func _create_farm_tile_scene() -> PackedScene:
	var scene := PackedScene.new()
	var root := Node2D.new()
	root.name = "FarmTile"
	root.set_script(load("res://scripts/farm_tile.gd"))

	var soil := Sprite2D.new()
	soil.name = "SoilSprite"
	# Use soil tile from spritesheet (R2T1)
	var soil_tex2: Texture2D = load("res://assets/tiles/soil.png")
	if soil_tex2:
		var soil_img2: Image = soil_tex2.get_image()
		var soil_tile2: Image = _extract_and_scale(soil_img2, 2, 0, 32)
		soil.texture = ImageTexture.create_from_image(soil_tile2)
	else:
		var img := Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.6, 0.4, 0.2))
		soil.texture = ImageTexture.create_from_image(img)
	root.add_child(soil)
	soil.owner = root

	var plant := Sprite2D.new()
	plant.name = "PlantSprite"
	plant.visible = false
	var plant_img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	plant_img.fill(Color(0.2, 0.8, 0.2))
	plant.texture = ImageTexture.create_from_image(plant_img)
	plant.position = Vector2(0, -20)
	root.add_child(plant)
	plant.owner = root

	var tooltip := Label.new()
	tooltip.name = "TooltipLabel"
	tooltip.visible = false
	tooltip.position = Vector2(-60, -80)
	tooltip.add_theme_font_size_override("font_size", 14)
	root.add_child(tooltip)
	tooltip.owner = root

	var timer := Timer.new()
	timer.name = "GrowthTimer"
	root.add_child(timer)
	timer.owner = root

	scene.pack(root)
	return scene


func _create_production_animal() -> CharacterBody2D:
	var node := CharacterBody2D.new()
	node.set_script(load("res://scripts/production_animal.gd"))
	_add_animal_nodes(node, Color.WHITE, 64)
	return node


func _create_pet_animal() -> CharacterBody2D:
	var node := CharacterBody2D.new()
	node.set_script(load("res://scripts/pet_animal.gd"))
	_add_animal_nodes(node, Color(1.0, 0.6, 0.2), 48)
	# Heart icon for pets
	var heart := Sprite2D.new()
	heart.name = "HeartIcon"
	heart.visible = false
	heart.position = Vector2(20, -40)
	var hr_img := Image.create(20, 20, false, Image.FORMAT_RGBA8)
	hr_img.fill(Color.DEEP_PINK)
	heart.texture = ImageTexture.create_from_image(hr_img)
	node.add_child(heart)
	heart.owner = node
	return node


func _add_animal_nodes(node: CharacterBody2D, color: Color, size: int) -> void:
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(color)
	sprite.texture = ImageTexture.create_from_image(img)
	node.add_child(sprite)
	sprite.owner = node

	var hunger := Sprite2D.new()
	hunger.name = "HungerIcon"
	hunger.visible = false
	hunger.position = Vector2(0, -float(size) / 2 - 16)
	var h_img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	h_img.fill(Color.RED)
	hunger.texture = ImageTexture.create_from_image(h_img)
	node.add_child(hunger)
	hunger.owner = node

	var collision := CollisionShape2D.new()
	collision.shape = CircleShape2D.new()
	collision.shape.radius = float(size) / 2 - 4
	node.add_child(collision)
	collision.owner = node
