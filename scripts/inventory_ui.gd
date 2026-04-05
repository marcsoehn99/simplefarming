extends Control

var is_open: bool = false

@onready var grid: GridContainer = $Panel/GridContainer


func _ready() -> void:
	visible = false
	Inventory.inventory_changed.connect(_refresh)
	_add_close_button()


var _close_btn: Button

func _add_close_button() -> void:
	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(50, 50)
	_close_btn.size = Vector2(50, 50)
	_close_btn.pressed.connect(close)
	_close_btn.z_index = 10
	add_child(_close_btn)

func _process(_delta: float) -> void:
	if _close_btn and visible:
		_close_btn.global_position = global_position + Vector2(size.x - 58, 8)


func toggle() -> void:
	is_open = !is_open
	visible = is_open
	if is_open:
		_refresh()


func open() -> void:
	is_open = true
	visible = true
	_refresh()


func close() -> void:
	is_open = false
	visible = false


func _refresh() -> void:
	if grid == null:
		return
	for child in grid.get_children():
		child.queue_free()
	for i in Inventory.MAX_SLOTS:
		var slot := Inventory.get_slot(i)
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(64, 64)
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if slot.item_id != "":
			var item := ItemDatabase.get_item(slot.item_id)
			if item:
				label.text = "%s\nx%d" % [item.display_name, slot.count]
			else:
				label.text = "%s\nx%d" % [slot.item_id, slot.count]
		else:
			label.text = ""
		panel.add_child(label)
		grid.add_child(panel)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		toggle()
