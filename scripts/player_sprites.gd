extends Node

## Handles animated farmer lady sprites.

const IDLE_CELL := 64
const IDLE_GRID := 3
const WALK_CELL := 64
const WALK_GRID := 4
const FRAME_TIME := 0.12

var anim_sprite: AnimatedSprite2D
var frames: SpriteFrames


func setup_player_sprite(parent: Node) -> void:
	# Hide old placeholder sprite
	var old_sprite: Sprite2D = parent.get_node_or_null("Sprite2D")
	if old_sprite:
		old_sprite.visible = false

	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.name = "PlayerAnimSprite"
	frames = SpriteFrames.new()

	# Load spritesheets
	var idle_img := _load_sheet("res://assets/sprites/farmerlady8directionsstanding.png")
	var east_img := _load_sheet("res://assets/sprites/farmerladywalkingeast.png")
	var north_img := _load_sheet("res://assets/sprites/farmerladywalkingnorth.png")
	var northeast_img := _load_sheet("res://assets/sprites/farmerladywalkingnortheast.png")
	var south_img := _load_sheet("res://assets/sprites/farmerladywalkingsouth.png")
	var southeast_img := _load_sheet("res://assets/sprites/farmerladywalkingsoutheast.png")

	# Idle: single frame (south-facing = first frame)
	_add_single_frame("idle", idle_img, 0, 0, IDLE_CELL)

	# Walk animations from originals
	_add_walk_animation("walk_e", east_img, false)
	_add_walk_animation("walk_n", north_img, false)
	_add_walk_animation("walk_ne", northeast_img, false)
	_add_walk_animation("walk_s", south_img, false)
	_add_walk_animation("walk_se", southeast_img, false)

	# Mirrored: East -> West, Northeast -> Northwest, Southeast -> Southwest
	_add_walk_animation("walk_w", east_img, true)
	_add_walk_animation("walk_nw", northeast_img, true)
	_add_walk_animation("walk_sw", southeast_img, true)

	# Remove default animation
	if frames.has_animation("default"):
		frames.remove_animation("default")

	anim_sprite.sprite_frames = frames
	anim_sprite.scale = Vector2(2.0, 2.0)
	anim_sprite.play("idle")
	parent.add_child(anim_sprite)


func _load_sheet(path: String) -> Image:
	var tex: Texture2D = load(path)
	if tex:
		return tex.get_image()
	return null


func _add_single_frame(anim_name: String, sheet: Image, gx: int, gy: int, cell: int) -> void:
	if sheet == null:
		return
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, 1.0)
	frames.set_animation_loop(anim_name, false)
	var frame_img := Image.create(cell, cell, false, Image.FORMAT_RGBA8)
	frame_img.blit_rect(sheet, Rect2i(gx * cell, gy * cell, cell, cell), Vector2i(0, 0))
	frames.add_frame(anim_name, ImageTexture.create_from_image(frame_img))


func _add_walk_animation(anim_name: String, sheet: Image, flip_h: bool) -> void:
	if sheet == null:
		return
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, 1.0 / FRAME_TIME)
	frames.set_animation_loop(anim_name, true)

	# 4x4 grid, 64px cells
	for gy in WALK_GRID:
		for gx in WALK_GRID:
			var frame_img := Image.create(WALK_CELL, WALK_CELL, false, Image.FORMAT_RGBA8)
			frame_img.blit_rect(sheet, Rect2i(gx * WALK_CELL, gy * WALK_CELL, WALK_CELL, WALK_CELL), Vector2i(0, 0))
			if flip_h:
				frame_img.flip_x()
			frames.add_frame(anim_name, ImageTexture.create_from_image(frame_img))


func update_animation(direction: Vector2, is_moving: bool) -> void:
	if anim_sprite == null:
		return

	if not is_moving:
		if anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		return

	var anim_name := _direction_to_anim(direction)
	if anim_sprite.animation != anim_name:
		anim_sprite.play(anim_name)


func _direction_to_anim(dir: Vector2) -> String:
	if dir.length() < 0.1:
		return "idle"
	var angle := dir.angle()
	if angle >= -PI/8 and angle < PI/8:
		return "walk_e"
	elif angle >= PI/8 and angle < 3*PI/8:
		return "walk_se"
	elif angle >= 3*PI/8 and angle < 5*PI/8:
		return "walk_s"
	elif angle >= 5*PI/8 and angle < 7*PI/8:
		return "walk_sw"
	elif angle >= 7*PI/8 or angle < -7*PI/8:
		return "walk_w"
	elif angle >= -7*PI/8 and angle < -5*PI/8:
		return "walk_nw"
	elif angle >= -5*PI/8 and angle < -3*PI/8:
		return "walk_n"
	else:
		return "walk_ne"
