extends Node2D
class_name DrunkFarmer

enum FarmerState { IDLE, WALK, JUMP, CROUCH, SEATED }
enum FarmerActivity { NONE, NOSE, DRINK, SLEEP, BURP, WAVE, HAT, PEE, FART, POOP }

const ART_SCALE := 0.48
const SEATED_SCALE := 0.34
const FRAME_RECTS: Array[Rect2i] = [
	Rect2i(41, 15, 89, 181), Rect2i(188, 19, 139, 176),
	Rect2i(372, 34, 96, 161), Rect2i(509, 15, 89, 180),
	Rect2i(608, 29, 131, 160), Rect2i(765, 30, 88, 165),
	Rect2i(908, 53, 114, 140), Rect2i(1051, 29, 130, 160),
	Rect2i(44, 203, 120, 182), Rect2i(202, 205, 125, 169),
	Rect2i(380, 203, 104, 171), Rect2i(565, 200, 101, 173),
	Rect2i(761, 204, 97, 169), Rect2i(916, 205, 100, 168),
	Rect2i(1078, 205, 95, 168), Rect2i(43, 385, 162, 172),
	Rect2i(305, 389, 141, 168), Rect2i(521, 403, 161, 154),
	Rect2i(748, 385, 172, 171), Rect2i(987, 389, 165, 167)
]
const IDLE_FRAMES: Array[int] = [0, 3, 5, 8, 15]
const WALK_FRAMES: Array[int] = [10, 11, 12, 13, 14, 15, 1, 9]
const JUMP_FRAMES: Array[int] = [4, 7]
const CROUCH_FRAMES: Array[int] = [6, 16, 17]
const ACTIVITY_SEQUENCES := {
	FarmerActivity.NOSE: [4,5,6,5,4],
	FarmerActivity.DRINK: [9,10,11,10,9,8],
	FarmerActivity.SLEEP: [1,1,1,1,1,1],
	FarmerActivity.BURP: [12,14,15,22,23,24,23,22,15,14,12],
	FarmerActivity.WAVE: [7,20,7,20,7],
	FarmerActivity.HAT: [13,21,13,21,13],
	FarmerActivity.PEE: [16,17,18,19,18,17,16],
	FarmerActivity.FART: [16,17,18,17,16],
	FarmerActivity.POOP: [16,19,21,22,23,24,23,22,21,20]
}

var sprite: Sprite2D
var activity_sprite: Sprite2D
var state := FarmerState.SEATED
var facing_right := true
var animation_clock := 0.0
var animation_step := 0
var vertical_velocity := 0.0
var grounded := true
var activity := FarmerActivity.NONE
var activity_clock := 0.0
var activity_delay := 5.0
var activity_seated := true
var rng := RandomNumberGenerator.new()
var manual_drink_phase := 0


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load("res://assets/people/farmer_drunk.png")
	sprite.region_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sprite)
	activity_sprite = Sprite2D.new()
	activity_sprite.name = "ActivitySprite"
	activity_sprite.region_enabled = true
	activity_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	activity_sprite.visible = false
	add_child(activity_sprite)
	rng.seed = 1933
	activity_delay = _random_delay(true)
	set_state(FarmerState.SEATED)


func set_state(new_state: FarmerState) -> void:
	if state != new_state:
		state = new_state
		animation_clock = 0.0
		animation_step = 0
	_refresh_frame()


func update_animation(delta: float) -> void:
	if activity != FarmerActivity.NONE:
		_refresh_activity_frame()
		return
	animation_clock += delta
	var frame_duration := 0.18 if state == FarmerState.WALK else 0.34
	if state == FarmerState.JUMP:
		frame_duration = 0.22
	if animation_clock >= frame_duration:
		animation_clock -= frame_duration
		animation_step += 1
	_refresh_frame()


func update_activity(delta: float, seated: bool, movement_input: bool, paused: bool = false) -> void:
	if paused:
		return
	if activity != FarmerActivity.NONE:
		activity_clock += delta
		var sequence: Array = ACTIVITY_SEQUENCES.get(activity, [0])
		var duration := 3.0 if manual_drink_phase == 1 else maxf(0.8, sequence.size() * _activity_frame_duration())
		if activity_clock >= duration:
			if manual_drink_phase == 1:
				manual_drink_phase = 2
				activity = FarmerActivity.FART
				activity_clock = 0.0
			else:
				activity = FarmerActivity.NONE
				manual_drink_phase = 0
				activity_clock = 0.0
				activity_delay = _random_delay(seated)
				activity_sprite.visible = false
				sprite.visible = true
		_refresh_activity_frame()
		return
	activity_delay -= delta
	if activity_delay > 0.0:
		return
	activity_seated = seated
	if seated:
		var choices := [
			FarmerActivity.NOSE, FarmerActivity.DRINK, FarmerActivity.SLEEP,
			FarmerActivity.BURP, FarmerActivity.WAVE, FarmerActivity.HAT
		]
		activity = choices[rng.randi_range(0, choices.size() - 1)]
	elif not movement_input or rng.randf() < 0.65:
		var choices := [FarmerActivity.PEE, FarmerActivity.FART, FarmerActivity.POOP, FarmerActivity.DRINK]
		activity = choices[rng.randi_range(0, choices.size() - 1)]
	else:
		activity_delay = _random_delay(false)
		return
	activity_clock = 0.0
	_refresh_activity_frame()


func start_manual_drink(seated := false) -> void:
	activity_seated = seated
	activity = FarmerActivity.DRINK
	activity_clock = 0.0
	manual_drink_phase = 0 if seated else 1
	_refresh_activity_frame()


func force_on_foot_pose(new_state: FarmerState = FarmerState.IDLE) -> void:
	_cancel_activity()
	activity_seated = false
	scale = Vector2.ONE
	rotation = 0.0
	set_state(new_state)


func force_seated_pose() -> void:
	_cancel_activity()
	activity_seated = true
	set_state(FarmerState.SEATED)


func ensure_on_foot_visual() -> void:
	scale = Vector2.ONE
	if state == FarmerState.SEATED:
		set_state(FarmerState.IDLE)
	if activity != FarmerActivity.NONE and activity_seated:
		_cancel_activity()


func ensure_seated_visual() -> void:
	if state != FarmerState.SEATED:
		set_state(FarmerState.SEATED)
	if activity != FarmerActivity.NONE and not activity_seated:
		_cancel_activity()


func _cancel_activity() -> void:
	activity = FarmerActivity.NONE
	activity_clock = 0.0
	manual_drink_phase = 0
	if activity_sprite != null:
		activity_sprite.visible = false
	if sprite != null:
		sprite.visible = true


func is_busy() -> bool:
	return activity != FarmerActivity.NONE


func _random_delay(seated: bool) -> float:
	var choices := [3.0,5.0,7.0,9.0] if seated else [10.0,15.0,20.0,30.0]
	return choices[rng.randi_range(0, choices.size() - 1)]


func _activity_frame_duration() -> float:
	if activity == FarmerActivity.SLEEP:
		return 0.58
	if activity == FarmerActivity.PEE:
		return 0.40
	if activity == FarmerActivity.POOP:
		return 0.45
	if activity == FarmerActivity.DRINK:
		return 0.38
	return 0.32


func _refresh_activity_frame() -> void:
	if activity_sprite == null or activity == FarmerActivity.NONE:
		return
	var sequence: Array = ACTIVITY_SEQUENCES.get(activity, [0])
	var frame_index: int = int(sequence[mini(sequence.size() - 1, int(activity_clock / _activity_frame_duration()))])
	var row := 0
	var column := frame_index
	for count in [8,8,9]:
		if column < count:
			break
		column -= count
		row += 1
	activity_sprite.texture = load(
		"res://assets/people/farmer_drunk_2_spaced.png"
		if activity_seated or activity == FarmerActivity.PEE
		else "res://assets/people/farmer_drunk_3_spaced.png"
	)
	activity_sprite.region_rect = Rect2(column * 260, row * 240, 260, 240)
	var used_scale := SEATED_SCALE if activity_seated else ART_SCALE
	activity_sprite.scale = Vector2(used_scale if facing_right else -used_scale, used_scale)
	activity_sprite.position = Vector2(0.0, -240.0 * used_scale * 0.5)
	activity_sprite.visible = true
	sprite.visible = false


func set_facing(right: bool) -> void:
	facing_right = right
	_refresh_scale()


func _refresh_frame() -> void:
	if sprite == null:
		return
	var sequence: Array[int]
	match state:
		FarmerState.WALK:
			sequence = WALK_FRAMES
		FarmerState.JUMP:
			sequence = JUMP_FRAMES
		FarmerState.CROUCH:
			sequence = CROUCH_FRAMES
		FarmerState.SEATED:
			sequence = [2]
		_:
			sequence = IDLE_FRAMES
	var frame_index := sequence[animation_step % sequence.size()]
	var rect := FRAME_RECTS[frame_index]
	sprite.region_rect = Rect2(rect)
	var used_scale := SEATED_SCALE if state == FarmerState.SEATED else ART_SCALE
	sprite.position = Vector2(0.0, -rect.size.y * used_scale * 0.5)
	_refresh_scale()


func _refresh_scale() -> void:
	if sprite == null:
		return
	var used_scale := SEATED_SCALE if state == FarmerState.SEATED else ART_SCALE
	sprite.scale = Vector2(used_scale if facing_right else -used_scale, used_scale)
