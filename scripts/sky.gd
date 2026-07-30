extends Node2D
class_name GameSky

const SUN_FRAME_SIZE := Vector2i(232, 237)
const SPECIAL_SEQUENCES: Array = [
	[5,0,0,1,2,1,0,3,4,4,3,0,5],
	[5,6,6,7,7,6,5],
	[5,8,8,9,9,9,8,10,11,10,12,5],
	[5,12,13,13,14,15,15,14,13,12,5]
]

var sun: Sprite2D
var animation_clock := 0.0
var frame_step := 0
var current_sequence: Array = []
var next_special := 8.0
var idle_look_clock := 0.0
var idle_look_delay := 1.2
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	configure(330)
	sun = Sprite2D.new()
	sun.name = "Sun"
	sun.texture = load("res://assets/environment/slonce_spaced.png")
	sun.region_enabled = true
	sun.region_rect = _frame_rect(5)
	sun.position = Vector2(1040.0, 105.0)
	sun.scale = Vector2.ONE * 0.52
	sun.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sun)


func configure(seed_value: int) -> void:
	rng.seed = seed_value * 223 + 1217
	current_sequence.clear()
	animation_clock = 0.0
	frame_step = 0
	next_special = rng.randf_range(8.0, 18.0)
	idle_look_clock = 0.0
	idle_look_delay = rng.randf_range(0.9, 2.2)
	if sun != null:
		sun.flip_h = false
		sun.region_rect = _frame_rect(5)


func _process(delta: float) -> void:
	if not current_sequence.is_empty():
		animation_clock += delta
		while animation_clock >= 0.22:
			animation_clock -= 0.22
			frame_step += 1
			if frame_step >= current_sequence.size():
				current_sequence.clear()
				frame_step = 0
				next_special = rng.randf_range(8.0,18.0)
				sun.flip_h = false
				sun.region_rect = _frame_rect(5)
				return
			sun.region_rect = _frame_rect(int(current_sequence[frame_step]))
		return
	sun.region_rect = _frame_rect(5)
	idle_look_clock += delta
	if idle_look_clock >= idle_look_delay:
		idle_look_clock = fmod(idle_look_clock, idle_look_delay)
		sun.flip_h = not sun.flip_h
		idle_look_delay = rng.randf_range(0.9,2.2)
	next_special -= delta
	if next_special <= 0.0:
		current_sequence = SPECIAL_SEQUENCES[rng.randi_range(0,SPECIAL_SEQUENCES.size()-1)].duplicate()
		frame_step = 0
		sun.flip_h = false
		sun.region_rect = _frame_rect(int(current_sequence[0]))


func _frame_rect(index: int) -> Rect2:
	var column: int = index % 4
	var row: int = int(index / 4)
	return Rect2(column * SUN_FRAME_SIZE.x, row * SUN_FRAME_SIZE.y, SUN_FRAME_SIZE.x, SUN_FRAME_SIZE.y)
