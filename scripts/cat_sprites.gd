extends Node

## Handles animated cat sprites. Attach to a pet_animal node.
## Loads spritesheets, creates animations, plays correct direction.

const CELL_SIZE := 64
const GRID := 3  # 3x3 spritesheet
const FRAME_TIME := 0.15

var anim_sprite: AnimatedSprite2D
var frames: SpriteFrames


func setup_cat_sprite(parent: Node) -> void:
	# Remove old placeholder sprite
	var old_sprite: Sprite2D = parent.get_node_or_null("Sprite2D")
	if old_sprite:
		old_sprite.visible = false

	# Create AnimatedSprite2D
	anim_sprite = AnimatedSprite2D.new()
	anim_sprite.name = "CatAnimSprite"
	frames = SpriteFrames.new()

	# Load spritesheets
	var idle_img := _load_sheet("res://assets/sprites/gingercatidle.png")
	var south_img := _load_sheet("res://assets/sprites/gingercatwalkingsouth.png")
	var west_img := _load_sheet("res://assets/sprites/gingercatwalkingwest.png")
	var north_img := _load_sheet("res://assets/sprites/gingercatwalkinnorth.png")
	var northeast_img := _load_sheet("res://assets/sprites/gingercatwalkingnortheast.png")
	var southwest_img := _load_sheet("res://assets/sprites/gingercatwalkingsouthwest.png")

	# Idle: single frame only (first frame = facing south)
	_add_single_frame("idle", idle_img, 0, 0)
	_add_animation("walk_s", south_img, false)
	_add_animation("walk_w", west_img, false)
	_add_animation("walk_n", north_img, false)
	_add_animation("walk_ne", northeast_img, false)
	_add_animation("walk_sw", southwest_img, false)

	# Mirrored animations
	_add_animation("walk_e", west_img, true)           # East = West flipped
	_add_animation("walk_nw", northeast_img, true)     # NW = NE flipped
	_add_animation("walk_se", southwest_img, true)     # SE = SW flipped

	# Remove default animation if exists
	if frames.has_animation("default"):
		frames.remove_animation("default")

	anim_sprite.sprite_frames = frames
	anim_sprite.play("idle")
	parent.add_child(anim_sprite)


func _load_sheet(path: String) -> Image:
	var tex: Texture2D = load(path)
	if tex:
		return tex.get_image()
	return null


func _add_single_frame(anim_name: String, sheet: Image, gx: int, gy: int) -> void:
	if sheet == null:
		return
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, 1.0)
	frames.set_animation_loop(anim_name, false)
	var frame_img := Image.create(CELL_SIZE, CELL_SIZE, false, Image.FORMAT_RGBA8)
	frame_img.blit_rect(sheet, Rect2i(gx * CELL_SIZE, gy * CELL_SIZE, CELL_SIZE, CELL_SIZE), Vector2i(0, 0))
	frames.add_frame(anim_name, ImageTexture.create_from_image(frame_img))


func _add_animation(anim_name: String, sheet: Image, flip_h: bool) -> void:
	if sheet == null:
		return
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, 1.0 / FRAME_TIME)
	frames.set_animation_loop(anim_name, true)

	# Extract frames from 3x3 grid (read left-to-right, top-to-bottom)
	for gy in GRID:
		for gx in GRID:
			var frame_img := Image.create(CELL_SIZE, CELL_SIZE, false, Image.FORMAT_RGBA8)
			frame_img.blit_rect(sheet, Rect2i(gx * CELL_SIZE, gy * CELL_SIZE, CELL_SIZE, CELL_SIZE), Vector2i(0, 0))
			if flip_h:
				frame_img.flip_x()
			var tex := ImageTexture.create_from_image(frame_img)
			frames.add_frame(anim_name, tex)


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
	# Convert to 8-direction
	# Right=0, Down=PI/2, Left=PI, Up=-PI/2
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
