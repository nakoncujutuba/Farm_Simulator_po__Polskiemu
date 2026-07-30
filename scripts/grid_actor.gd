extends Node2D
class_name GridActor

var texture_path := ""
var cell_size := Vector2i(1, 1)
var row_counts: Array = []
var art_scale := 1.0
var bottom_padding := 0.0
var sprite: Sprite2D
var sequence: Array = [0]
var frame_duration := 0.18
var animation_clock := 0.0
var animation_step := 0
var facing_right := true


func configure(
	path: String,
	frame_size: Vector2i,
	rows: Array,
	scale_value: float,
	padding: float = 0.0
) -> void:
	texture_path = path
	cell_size = frame_size
	row_counts = rows.duplicate()
	art_scale = scale_value
	bottom_padding = padding


func reconfigure(path: String, frame_size: Vector2i, rows: Array, scale_value: float, padding: float = 0.0) -> void:
	configure(path, frame_size, rows, scale_value, padding)
	if sprite != null:
		sprite.texture = load(texture_path)
		sprite.position = Vector2(0.0, -cell_size.y * art_scale * 0.5 + bottom_padding)
		_refresh()


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(texture_path)
	sprite.region_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.position = Vector2(0.0, -cell_size.y * art_scale * 0.5 + bottom_padding)
	add_child(sprite)
	_refresh()


func set_animation(frames: Array, duration: float) -> void:
	if sequence != frames:
		sequence = frames.duplicate()
		animation_step = 0
		animation_clock = 0.0
	frame_duration = maxf(0.02, duration)
	_refresh()


func set_facing(right: bool) -> void:
	facing_right = right
	_refresh_scale()


func set_art_scale(value: float) -> void:
	art_scale = value
	if sprite != null:
		sprite.position = Vector2(0.0, -cell_size.y * art_scale * 0.5 + bottom_padding)
	_refresh_scale()


func update_animation(delta: float) -> void:
	if sequence.is_empty():
		return
	animation_clock += delta
	while animation_clock >= frame_duration:
		animation_clock -= frame_duration
		animation_step += 1
		_refresh()


func set_frame(frame_index: int) -> void:
	sequence = [frame_index]
	animation_step = 0
	animation_clock = 0.0
	_refresh()


func _refresh() -> void:
	if sprite == null or sequence.is_empty():
		return
	var index: int = int(sequence[animation_step % sequence.size()])
	var row := 0
	var column: int = index
	for count_value in row_counts:
		var count: int = int(count_value)
		if column < count:
			break
		column -= count
		row += 1
	sprite.region_rect = Rect2(
		column * cell_size.x, row * cell_size.y,
		cell_size.x, cell_size.y
	)
	_refresh_scale()


func _refresh_scale() -> void:
	if sprite == null:
		return
	sprite.scale = Vector2(art_scale if facing_right else -art_scale, art_scale)
