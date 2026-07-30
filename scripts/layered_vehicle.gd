extends Node2D
class_name LayeredVehicle

const ART_SCALE := 0.60

var body_sprite: Sprite2D
var front_wheel_sprite: Sprite2D
var back_wheel_sprite: Sprite2D
var extra_wheel_sprite: Sprite2D
var wheel_distance_accumulator := 0.0
var model_data: Dictionary = {
	"body": "res://assets/tractor/C-330/Ursus C-330_35km_h_no_w_cropped.png",
	"front": "res://assets/tractor/C-330/Ursus C-330_35km_h_front_w_cropped.png",
	"back": "res://assets/tractor/C-330/Ursus C-330_35km_h_back_w_cropped.png",
	"full_width": 289.0,
	"body_x": 2.0, "body_y": 2.0, "front_x": 227.0, "front_y": 163.0,
	"back_x": 62.0, "back_y": 142.0, "origin_x": 144.5, "origin_y": 154.333333
}
var front_wheel_radius := 18.0
var back_wheel_radius := 31.2
var model_origin := Vector2.ZERO


func _ready() -> void:
	_build_model()


func configure_model(data: Dictionary) -> void:
	model_data = data.duplicate(true)
	if is_inside_tree():
		_clear_model()
		_build_model()


func _build_model() -> void:
	extra_wheel_sprite = null
	body_sprite = _make_sprite("Body", String(model_data.body), 3)
	front_wheel_sprite = _make_sprite("FrontWheel", String(model_data.front), 2)
	back_wheel_sprite = _make_sprite("BackWheel", String(model_data.back), 1)
	if model_data.has("extra_wheel"):
		extra_wheel_sprite = _make_sprite("ExtraWheel", String(model_data.extra_wheel), 1)
	var origin_x := float(model_data.get("origin_x", float(model_data.full_width) * 0.5))
	var origin_y := float(model_data.get(
		"origin_y",
		maxf(
			float(model_data.front_y) + front_wheel_sprite.texture.get_height() * 0.5,
			float(model_data.back_y) + back_wheel_sprite.texture.get_height() * 0.5
		) - 35.0 / ART_SCALE
	))
	var origin := Vector2(origin_x, origin_y)
	model_origin = origin
	body_sprite.position = (
		Vector2(float(model_data.body_x), float(model_data.body_y))
		+ body_sprite.texture.get_size() * 0.5 - origin
	) * ART_SCALE
	front_wheel_sprite.position = Vector2(
		float(model_data.front_x) - origin_x,
		float(model_data.front_y) - origin_y
	) * ART_SCALE
	back_wheel_sprite.position = Vector2(
		float(model_data.back_x) - origin_x,
		float(model_data.back_y) - origin_y
	) * ART_SCALE
	if extra_wheel_sprite != null:
		extra_wheel_sprite.position = Vector2(
			float(model_data.extra_x) - origin_x,
			float(model_data.extra_y) - origin_y
		) * ART_SCALE
	front_wheel_radius = maxf(
		front_wheel_sprite.texture.get_width(), front_wheel_sprite.texture.get_height()
	) * 0.5 * ART_SCALE
	back_wheel_radius = maxf(
		back_wheel_sprite.texture.get_width(), back_wheel_sprite.texture.get_height()
	) * 0.5 * ART_SCALE


func _clear_model() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()


func _make_sprite(node_name: String, texture_path: String, layer: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = load(texture_path)
	sprite.scale = Vector2.ONE * ART_SCALE
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.z_index = layer
	add_child(sprite)
	return sprite


func add_travelled_distance(distance: float) -> void:
	wheel_distance_accumulator += distance
	front_wheel_sprite.rotation = wheel_distance_accumulator / maxf(1.0, front_wheel_radius)
	back_wheel_sprite.rotation = wheel_distance_accumulator / maxf(1.0, back_wheel_radius)
	if extra_wheel_sprite != null:
		var extra_radius := maxf(
			extra_wheel_sprite.texture.get_width(), extra_wheel_sprite.texture.get_height()
		) * 0.5 * ART_SCALE
		extra_wheel_sprite.rotation = wheel_distance_accumulator / maxf(1.0, extra_radius)


func set_body_pose(world_position: Vector2, terrain_angle: float) -> void:
	position = world_position
	rotation = terrain_angle


func front_axle_offset() -> float:
	if front_wheel_sprite == null:
		return float(model_data.get("full_width", 200.0)) * ART_SCALE * 0.30
	return front_wheel_sprite.position.x


func back_axle_offset() -> float:
	if back_wheel_sprite == null:
		return -float(model_data.get("full_width", 200.0)) * ART_SCALE * 0.30
	return back_wheel_sprite.position.x


func rear_hitch_offset() -> Vector2:
	# Punkt zaczepu wynika z rzeczywistego tylnego koła i obrysu konkretnego
	# modelu. Dzięki temu lina nie zaczyna się już w jednym umownym punkcie
	# wiszącym w powietrzu dla wszystkich ciągników.
	if model_data.has("hitch_x") and model_data.has("hitch_y"):
		return Vector2(
			(float(model_data.hitch_x) - model_origin.x) * ART_SCALE,
			(float(model_data.hitch_y) - model_origin.y) * ART_SCALE
		)
	var rear_x := back_axle_offset() - back_wheel_radius * 0.94
	if body_sprite != null and body_sprite.texture != null:
		var body_left := (
			body_sprite.position.x
			- body_sprite.texture.get_width() * body_sprite.scale.x * 0.5
		)
		rear_x = minf(rear_x, body_left) + 2.0
	var rear_y := (
		back_wheel_sprite.position.y + back_wheel_radius * 0.54
		if back_wheel_sprite != null
		else ground_clearance() * 0.35
	)
	return Vector2(rear_x, rear_y)


func ground_clearance() -> float:
	# Pozycja węzła jest osią obrotu zestawu. Dół każdego koła musi dotykać
	# terenu, dlatego wysokość wynika z faktycznej klatki, a nie ze stałych 35 px.
	var front_bottom := (
		front_wheel_sprite.position.y + front_wheel_radius
		if front_wheel_sprite != null else 0.0
	)
	var back_bottom := (
		back_wheel_sprite.position.y + back_wheel_radius
		if back_wheel_sprite != null else 0.0
	)
	return maxf(1.0, maxf(front_bottom, back_bottom))


func ground_sink() -> float:
	return float(model_data.get("ground_sink", 0.0))


func exhaust_offset() -> Vector2:
	# pipe_x/pipe_y wskazują wylot rury w układzie źródłowego PNG.
	# Dym startuje dodatkowo 2 px nad samym wylotem.
	if model_data.has("pipe_x") and model_data.has("pipe_y"):
		return Vector2(
			(float(model_data.body_x) + float(model_data.pipe_x) - model_origin.x) * ART_SCALE,
			(float(model_data.body_y) + float(model_data.pipe_y) - model_origin.y) * ART_SCALE - 2.0
		)
	return Vector2(front_axle_offset() * 0.48, -ground_clearance() - 52.0)
