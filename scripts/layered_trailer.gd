extends Node2D
class_name LayeredTrailer

const ART_SCALE := 0.60

var body_sprite: Sprite2D
var front_wheel_sprite: Sprite2D
var back_wheel_sprite: Sprite2D
var cargo_sprite: Sprite2D
var action_sprite: Sprite2D
var travelled := 0.0
var wheel_radius := 15.5
var load_fraction := 0.0
var model_data: Dictionary = {
	"body": "res://assets/trailer/Trzytonowka/Trzytonowka_3t_no_w_cropped.png",
	"front": "res://assets/trailer/Trzytonowka/Trzytonowka_3t_front_w_cropped.png",
	"back": "res://assets/trailer/Trzytonowka/Trzytonowka_3t_back_w_cropped.png",
	"cargo": "res://assets/trailer/Trzytonowka/trzytonowka_cargo_overlay.png",
	"full_width": 229.0, "body_x": 2.0, "body_y": 2.0,
	"front_x": 179.0, "front_y": 77.0, "back_x": 50.0, "back_y": 76.5,
	"origin_x": 114.5, "origin_y": 63.333333
}


func _ready() -> void:
	_build_model()


func configure_model(data: Dictionary) -> void:
	model_data = data.duplicate(true)
	if is_inside_tree():
		_clear_model()
		_build_model()


func _build_model() -> void:
	if bool(model_data.get("combined", false)):
		body_sprite = _make_sprite("Body", String(model_data.body), 3)
		body_sprite.position = Vector2(0.0, -body_sprite.texture.get_height() * ART_SCALE * 0.5 + 35.0)
		front_wheel_sprite = null
		back_wheel_sprite = null
		cargo_sprite = null
		return

	body_sprite = _make_sprite("Body", String(model_data.body), 3)
	front_wheel_sprite = _make_sprite("FrontWheel", String(model_data.front), 2)
	back_wheel_sprite = _make_sprite("BackWheel", String(model_data.back), 1)
	if model_data.has("cargo"):
		cargo_sprite = _make_sprite("Cargo", String(model_data.cargo), 0)

	var origin_x := float(model_data.get("origin_x", float(model_data.full_width) * 0.5))
	var origin_y := float(model_data.get(
		"origin_y",
		maxf(
			float(model_data.front_y) + front_wheel_sprite.texture.get_height() * 0.5,
			float(model_data.back_y) + back_wheel_sprite.texture.get_height() * 0.5
		) - 35.0 / ART_SCALE
	))
	var origin := Vector2(origin_x, origin_y)
	body_sprite.position = (
		Vector2(float(model_data.body_x), float(model_data.body_y))
		+ body_sprite.texture.get_size() * 0.5 - origin
	) * ART_SCALE
	front_wheel_sprite.position = Vector2(
		float(model_data.front_x) - origin_x, float(model_data.front_y) - origin_y
	) * ART_SCALE
	back_wheel_sprite.position = Vector2(
		float(model_data.back_x) - origin_x, float(model_data.back_y) - origin_y
	) * ART_SCALE
	wheel_radius = maxf(
		front_wheel_sprite.texture.get_width(), front_wheel_sprite.texture.get_height()
	) * 0.5 * ART_SCALE

	# The cargo layer uses the separately prepared Windows overlay. It starts
	# hidden because the first trailer is empty at game start.
	if cargo_sprite != null:
		_apply_cargo_layout(1.0)
		cargo_sprite.visible = false
	if model_data.has("action_loading"):
		action_sprite = Sprite2D.new()
		action_sprite.name = "ActionFrame"
		action_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		action_sprite.z_index = 4
		action_sprite.visible = false
		add_child(action_sprite)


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
	travelled += distance
	var turn := travelled / maxf(1.0, wheel_radius)
	if front_wheel_sprite != null:
		front_wheel_sprite.rotation = turn
	if back_wheel_sprite != null:
		back_wheel_sprite.rotation = turn


func set_loaded(loaded: bool) -> void:
	set_load_fraction(1.0 if loaded else 0.0)


func set_load_fraction(value: float) -> void:
	load_fraction = clampf(value, 0.0, 1.0)
	if body_sprite != null and model_data.has("loading_frames"):
		var loading_frames: Array = model_data.loading_frames
		if load_fraction <= 0.01:
			body_sprite.texture = load(String(model_data.body))
		elif load_fraction >= 0.999 and model_data.has("loaded_body"):
			body_sprite.texture = load(String(model_data.loaded_body))
		else:
			var frame_index := clampi(int(floor(load_fraction * loading_frames.size())), 0, loading_frames.size() - 1)
			body_sprite.texture = load(String(loading_frames[frame_index]))
	if cargo_sprite != null:
		cargo_sprite.visible = load_fraction > 0.01
		var vertical_scale := 0.20 + load_fraction * 0.80
		_apply_cargo_layout(vertical_scale)
	queue_redraw()


func show_action_visual(action: String, progress: float) -> void:
	if action_sprite == null:
		set_load_fraction(progress if action == "loading" else 1.0 - progress)
		return
	var paths: Array
	var scale_value := 1.0
	if action == "loading":
		paths = model_data.action_loading
	else:
		var unloading: Array = model_data.action_unloading
		var lowering: Array = model_data.action_lowering
		var unload_share := float(unloading.size()) / float(unloading.size() + lowering.size())
		if progress < unload_share:
			paths = unloading
			progress /= unload_share
		else:
			paths = lowering
			progress = (progress - unload_share) / (1.0 - unload_share)
		scale_value = 1.0
	var frame_index := clampi(int(floor(progress * paths.size())), 0, paths.size() - 1)
	action_sprite.texture = load(String(paths[frame_index]))
	# Źródłowe klatki Trzytonówki mają 1013 albo 693 px szerokości.
	# Jedna klatka rozładunku ma dodatkowo ogromne przezroczyste płótno.
	# Skalujemy i ustawiamy według faktycznie użytego obszaru alfa, dzięki
	# czemu żadna klatka nie zamienia przyczepy w miniaturkę.
	var target_width := (
		body_sprite.texture.get_width() * body_sprite.scale.x
		if body_sprite != null else float(model_data.get("full_width", 229.0)) * ART_SCALE
	)
	var full_rect := Rect2i(
		Vector2i.ZERO,
		Vector2i(action_sprite.texture.get_width(), action_sprite.texture.get_height())
	)
	var visible_rects: Dictionary = model_data.get("action_visible_rects", {})
	var rect_values: Array = Array(visible_rects.get(
		String(paths[frame_index]), []
	))
	var used_rect := (
		Rect2i(
			int(rect_values[0]), int(rect_values[1]),
			int(rect_values[2]), int(rect_values[3])
		)
		if rect_values.size() == 4 else full_rect
	)
	if used_rect.size.x <= 0 or used_rect.size.y <= 0:
		used_rect = full_rect
	scale_value = target_width / maxf(1.0, float(used_rect.size.x))
	action_sprite.scale = Vector2.ONE * scale_value
	var texture_center := Vector2(
		action_sprite.texture.get_width(), action_sprite.texture.get_height()
	) * 0.5
	var used_center_x := used_rect.position.x + used_rect.size.x * 0.5
	var used_bottom_y := used_rect.position.y + used_rect.size.y
	action_sprite.position = Vector2(
		-(used_center_x - texture_center.x) * scale_value,
		ground_clearance() - (used_bottom_y - texture_center.y) * scale_value
	)
	action_sprite.visible = true
	body_sprite.visible = false
	if front_wheel_sprite != null:
		front_wheel_sprite.visible = false
	if back_wheel_sprite != null:
		back_wheel_sprite.visible = false
	if cargo_sprite != null:
		cargo_sprite.visible = false
	load_fraction = clampf(progress if action == "loading" else 1.0 - progress, 0.0, 1.0)


func clear_action_visual(final_fraction: float) -> void:
	if action_sprite != null:
		action_sprite.visible = false
	if body_sprite != null:
		body_sprite.visible = true
	if front_wheel_sprite != null:
		front_wheel_sprite.visible = true
	if back_wheel_sprite != null:
		back_wheel_sprite.visible = true
	set_load_fraction(final_fraction)


func _draw() -> void:
	if cargo_sprite != null or load_fraction <= 0.01:
		return
	var top := -47.0 + (1.0 - load_fraction) * 25.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-74.0, -17.0), Vector2(-66.0, top + 8.0),
		Vector2(-18.0, top - 4.0), Vector2(49.0, top),
		Vector2(74.0, -17.0)
	]), Color("#c9a143"))


func front_axle_offset() -> float:
	if front_wheel_sprite == null:
		return float(model_data.get("full_width", 200.0)) * ART_SCALE * 0.27
	return front_wheel_sprite.position.x


func back_axle_offset() -> float:
	if back_wheel_sprite == null:
		return -float(model_data.get("full_width", 200.0)) * ART_SCALE * 0.27
	return back_wheel_sprite.position.x


func front_hitch_offset() -> Vector2:
	var hitch_y := (
		front_wheel_sprite.position.y + wheel_radius * 0.20
		if front_wheel_sprite != null else ground_clearance() * 0.30
	)
	return Vector2(float(model_data.get("full_width", 200.0)) * ART_SCALE * 0.70, hitch_y)


func rear_hitch_offset() -> Vector2:
	var hitch_y := (
		back_wheel_sprite.position.y + wheel_radius * 0.20
		if back_wheel_sprite != null else ground_clearance() * 0.30
	)
	return Vector2(-float(model_data.get("full_width", 200.0)) * ART_SCALE * 0.50, hitch_y)


func ground_clearance() -> float:
	if front_wheel_sprite != null and back_wheel_sprite != null:
		var front_radius := maxf(
			front_wheel_sprite.texture.get_width(), front_wheel_sprite.texture.get_height()
		) * 0.5 * ART_SCALE
		var back_radius := maxf(
			back_wheel_sprite.texture.get_width(), back_wheel_sprite.texture.get_height()
		) * 0.5 * ART_SCALE
		return maxf(
			front_wheel_sprite.position.y + front_radius,
			back_wheel_sprite.position.y + back_radius
		)
	if body_sprite != null:
		return body_sprite.position.y + body_sprite.texture.get_height() * body_sprite.scale.y * 0.5
	return 35.0


func ground_sink() -> float:
	return float(model_data.get("ground_sink", 0.0))


func _apply_cargo_layout(vertical_scale: float) -> void:
	if cargo_sprite == null:
		return
	# Overlay ma 692 px, ale ziarno zajmuje tylko 502 px. Skala i kotwica
	# wynikają z nieprzezroczystej części, dzięki czemu kopiec trafia w burtę.
	var detected := cargo_sprite.texture.get_image().get_used_rect()
	var used := Rect2(
		float(model_data.get("cargo_content_x", detected.position.x)),
		float(model_data.get("cargo_content_y", detected.position.y)),
		float(model_data.get("cargo_content_w", detected.size.x)),
		float(model_data.get("cargo_content_h", detected.size.y))
	)
	var body_left := (
		body_sprite.position.x - body_sprite.texture.get_width() * body_sprite.scale.x * 0.5
		if body_sprite != null else 0.0
	)
	var bed_left := float(model_data.get("cargo_bed_left", 0.0))
	var bed_right := float(model_data.get(
		"cargo_bed_right",
		body_sprite.texture.get_width() if body_sprite != null else model_data.get("full_width", 229.0)
	))
	var target_content_width := (bed_right - bed_left) * (
		body_sprite.scale.x if body_sprite != null else ART_SCALE
	)
	var base_scale := target_content_width / maxf(1.0, used.size.x)
	var y_scale := base_scale * vertical_scale
	var texture_size := cargo_sprite.texture.get_size()
	var used_center_x := used.position.x + used.size.x * 0.5
	var desired_center_x := (
		body_left + (bed_left + bed_right) * 0.5 * body_sprite.scale.x
		if body_sprite != null else 0.0
	)
	var body_top := (
		body_sprite.position.y - body_sprite.texture.get_height() * body_sprite.scale.y * 0.5
		if body_sprite != null else -36.0
	)
	var desired_content_bottom := body_top + 4.0
	cargo_sprite.scale = Vector2(base_scale, base_scale * vertical_scale)
	cargo_sprite.position = Vector2(
		desired_center_x - (used_center_x - texture_size.x * 0.5) * base_scale,
		desired_content_bottom
			- (used.position.y + used.size.y - texture_size.y * 0.5) * y_scale
	)
