extends Control
class_name ShopItemPreview

var item_kind := ""
var item_id := ""
var item_data: Dictionary = {}
var warmup_redraw_frames := 0
static var preview_texture_cache: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	warmup_redraw_frames = 16
	set_process(true)


func configure(kind: String, id: String, data: Dictionary) -> void:
	item_kind = kind
	item_id = id
	item_data = data.duplicate(true)
	warmup_redraw_frames = 16
	set_process(true)
	queue_redraw()


func _process(_delta: float) -> void:
	if warmup_redraw_frames <= 0:
		set_process(false)
		return
	warmup_redraw_frames -= 1
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.035, 0.025, 0.72))
	if item_kind == "alcohol":
		_draw_bottle()
	elif item_kind in ["tractor", "trailer"]:
		_draw_machine()


func _draw_machine() -> void:
	if item_data.is_empty() or not item_data.has("body"):
		return
	var pieces: Array[Dictionary] = []
	var body: Texture2D = _preview_texture(String(item_data.body))
	if body == null:
		return
	if bool(item_data.get("combined", false)):
		pieces.append({
			"texture": body, "position": Vector2.ZERO,
			"size": body.get_size(), "layer": 3
		})
	else:
		_add_wheel_piece(pieces, "back", "back_x", "back_y", 1)
		_add_wheel_piece(pieces, "extra_wheel", "extra_x", "extra_y", 1)
		_add_wheel_piece(pieces, "front", "front_x", "front_y", 2)
		pieces.append({
			"texture": body,
			"position": Vector2(
				float(item_data.get("body_x", 0.0)),
				float(item_data.get("body_y", 0.0))
			),
			"size": body.get_size(), "layer": 3
		})
	pieces.sort_custom(func(a: Dictionary, b: Dictionary): return int(a.layer) < int(b.layer))
	var bounds: Rect2
	var first := true
	for piece in pieces:
		var piece_rect := Rect2(Vector2(piece.position), Vector2(piece.size))
		bounds = piece_rect if first else bounds.merge(piece_rect)
		first = false
	if first or bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
		return
	var padding := 8.0
	var available := Vector2(maxf(1.0, size.x - padding * 2.0), maxf(1.0, size.y - padding * 2.0))
	var scale_value := minf(available.x / bounds.size.x, available.y / bounds.size.y)
	var rendered_size := bounds.size * scale_value
	var origin := (size - rendered_size) * 0.5 - bounds.position * scale_value
	for piece in pieces:
		draw_texture_rect(
			piece.texture,
			Rect2(
				origin + Vector2(piece.position) * scale_value,
				Vector2(piece.size) * scale_value
			),
			false
		)


func _add_wheel_piece(
	pieces: Array[Dictionary],
	path_key: String,
	x_key: String,
	y_key: String,
	layer: int
) -> void:
	if not item_data.has(path_key):
		return
	var texture: Texture2D = _preview_texture(String(item_data[path_key]))
	if texture == null:
		return
	var texture_size := texture.get_size()
	var center := Vector2(
		float(item_data.get(x_key, 0.0)),
		float(item_data.get(y_key, 0.0))
	)
	pieces.append({
		"texture": texture,
		"position": center - texture_size * 0.5,
		"size": texture_size,
		"layer": layer
	})


func _preview_texture(path: String) -> Texture2D:
	if preview_texture_cache.has(path):
		return preview_texture_cache[path]
	var source: Texture2D = load(path)
	if source == null:
		return null
	if DisplayServer.get_name() == "headless":
		preview_texture_cache[path] = source
		return source
	# Nieaktywne modele bywają jeszcze skompresowane po stronie renderera.
	# Lokalny ImageTexture daje natychmiast poprawną alfę zamiast białej maski.
	var image := source.get_image()
	var texture: Texture2D = (
		ImageTexture.create_from_image(image)
		if image != null and not image.is_empty() else source
	)
	preview_texture_cache[path] = texture
	return texture


func _draw_bottle() -> void:
	var colors := {
		"wine": Color("#6d913d"),
		"spirit_wine": Color("#a33c55"),
		"vodka": Color("#b7d6de"),
		"moonshine": Color("#c6a266"),
		"spirit": Color("#d8e9ee")
	}
	var bottle_color: Color = colors.get(item_id, Color("#8a9d76"))
	var center_x := size.x * 0.5
	var top := size.y * 0.12
	var bottom := size.y * 0.88
	draw_rect(Rect2(center_x - 7.0, top, 14.0, size.y * 0.18), bottle_color.darkened(0.15))
	draw_colored_polygon(PackedVector2Array([
		Vector2(center_x - 7.0, top + size.y * 0.18),
		Vector2(center_x - 18.0, top + size.y * 0.28),
		Vector2(center_x - 21.0, bottom),
		Vector2(center_x + 21.0, bottom),
		Vector2(center_x + 18.0, top + size.y * 0.28),
		Vector2(center_x + 7.0, top + size.y * 0.18)
	]), bottle_color)
	draw_rect(
		Rect2(center_x - 19.0, size.y * 0.48, 38.0, size.y * 0.20),
		Color("#ead990")
	)
	draw_string(
		ThemeDB.fallback_font, Vector2(center_x - 17.0, size.y * 0.61),
		String(item_data.get("short", "")), HORIZONTAL_ALIGNMENT_CENTER,
		34.0, 11, Color("#31281c")
	)
