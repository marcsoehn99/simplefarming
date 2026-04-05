extends Node2D

signal state_changed(new_state: TileState)

enum TileState { EMPTY, PLANTED, WATERED, GROWN }

var tile_pos: Vector2i = Vector2i.ZERO
var state: TileState = TileState.EMPTY
var plant_id: String = ""
var growth_timer: float = 0.0
var growth_time: float = 0.0
var is_watered: bool = false

@onready var soil_sprite: Sprite2D = $SoilSprite
@onready var plant_sprite: Sprite2D = $PlantSprite
@onready var tooltip_label: Label = $TooltipLabel
@onready var growth_progress: Timer = $GrowthTimer


func _ready() -> void:
	tooltip_label.visible = false
	plant_sprite.visible = false
	_update_visuals()


func _process(delta: float) -> void:
	if state == TileState.WATERED and growth_time > 0:
		growth_timer += delta
		if growth_timer >= growth_time:
			_set_state(TileState.GROWN)


func plant_seed(seed_id: String) -> bool:
	if state != TileState.EMPTY:
		return false
	var plant_data: PlantResource = ItemDatabase.get_plant_by_seed(seed_id)
	if plant_data == null:
		return false
	plant_id = plant_data.id
	growth_time = plant_data.growth_time
	growth_timer = 0.0
	_set_state(TileState.PLANTED)
	_show_tooltip("Diese Pflanze braucht Wasser!")
	return true


func water() -> bool:
	if state != TileState.PLANTED:
		return false
	is_watered = true
	_set_state(TileState.WATERED)
	tooltip_label.visible = false
	return true


func harvest() -> Dictionary:
	if state != TileState.GROWN:
		return {}
	var plant_data: PlantResource = ItemDatabase.get_plant(plant_id)
	if plant_data == null:
		return {}
	var yield_count := randi_range(plant_data.min_yield, plant_data.max_yield)
	var result := {"item_id": plant_data.harvest_item_id, "count": yield_count}
	# Reset tile
	plant_id = ""
	growth_timer = 0.0
	growth_time = 0.0
	is_watered = false
	_set_state(TileState.EMPTY)
	return result


func _set_state(new_state: TileState) -> void:
	state = new_state
	state_changed.emit(new_state)
	_update_visuals()


func _update_visuals() -> void:
	if soil_sprite == null:
		return
	# Hide soil sprite - ground layer tile handles the look
	soil_sprite.visible = false
	# Update ground tile via TileMap
	var ground: TileMapLayer = get_tree().current_scene.get_node_or_null("GroundLayer")
	var status_text := ""
	match state:
		TileState.EMPTY:
			plant_sprite.visible = false
			if ground:
				ground.set_cell(tile_pos, 0, Vector2i(6, 0))  # Soil tile
			status_text = "ACKER\n(leer)"
		TileState.PLANTED:
			plant_sprite.visible = false  # plantedsoil tile has sprouts already
			if ground:
				ground.set_cell(tile_pos, 0, Vector2i(7, 0))  # Planted soil tile
			var p := ItemDatabase.get_plant(plant_id)
			status_text = "%s\n(braucht Wasser!)" % [p.display_name if p else plant_id]
		TileState.WATERED:
			plant_sprite.visible = false  # watered soil tile
			if ground:
				ground.set_cell(tile_pos, 0, Vector2i(8, 0))  # Watered soil tile
			var p := ItemDatabase.get_plant(plant_id)
			status_text = "%s\n(waechst...)" % [p.display_name if p else plant_id]
		TileState.GROWN:
			plant_sprite.visible = true
			plant_sprite.modulate = Color(0.3, 0.9, 0.1)
			plant_sprite.scale = Vector2(1.0, 1.0)
			if ground:
				ground.set_cell(tile_pos, 0, Vector2i(7, 0))  # Show planted soil for grown
			var p := ItemDatabase.get_plant(plant_id)
			status_text = "%s\n(ERNTEREIF!)" % [p.display_name if p else plant_id]
	# Update status label
	if not has_node("StatusLabel"):
		var lbl := Label.new()
		lbl.name = "StatusLabel"
		lbl.position = Vector2(-50, 30)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_color_override("font_shadow_color", Color.BLACK)
		lbl.add_theme_constant_override("shadow_offset_x", 1)
		lbl.add_theme_constant_override("shadow_offset_y", 1)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(lbl)
	get_node("StatusLabel").text = status_text


func _show_tooltip(text: String) -> void:
	if tooltip_label == null:
		return
	tooltip_label.text = text
	tooltip_label.visible = true
	await get_tree().create_timer(3.0).timeout
	if is_inside_tree() and state == TileState.PLANTED:
		tooltip_label.visible = false
