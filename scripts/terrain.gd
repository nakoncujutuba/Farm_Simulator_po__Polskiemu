extends Node2D
class_name RouteTerrain

const WORLD_WIDTH := 24000
const FLAT_START_END := 350
const ROAD_BASE_Y := 450.0
const DRAW_STEP := 8

var heights := PackedFloat32Array()
var slopes := PackedFloat32Array()
var world_seed := 330


func _ready() -> void:
	generate_world(world_seed)


func generate_world(seed_value: int) -> void:
	world_seed = seed_value
	heights.resize(WORLD_WIDTH)
	slopes.resize(WORLD_WIDTH)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 31 + 17
	var route_x: Array[int] = [FLAT_START_END]
	var route_y: Array[float] = [ROAD_BASE_Y]
	var roughness: Array[float] = []
	var current_x := FLAT_START_END
	var current_y := ROAD_BASE_Y

	while current_x < WORLD_WIDTH - 1:
		var choice := rng.randf()
		var length := 0
		var target_y := current_y
		var segment_roughness := 0.0
		if choice < 0.24:
			length = rng.randi_range(750, 1350)
			target_y = current_y + rng.randf_range(-6.0, 6.0)
			segment_roughness = 0.08
		elif choice < 0.52:
			length = rng.randi_range(500, 850)
			target_y = current_y + rng.randf_range(-55.0, 55.0)
			segment_roughness = 0.32
		elif choice < 0.74:
			length = rng.randi_range(700, 1050)
			target_y = rng.randf_range(325.0, 530.0)
			segment_roughness = 0.18
		elif choice < 0.92:
			length = rng.randi_range(400, 650)
			target_y = current_y + rng.randf_range(-25.0, 25.0)
			segment_roughness = 1.35
		else:
			length = rng.randi_range(300, 480)
			target_y = current_y + (72.0 if rng.randi_range(0, 1) == 1 else -72.0)
			segment_roughness = 0.48

		target_y = clampf(target_y, 325.0, 530.0)
		current_x = mini(WORLD_WIDTH - 1, current_x + length)
		current_y = target_y
		route_x.append(current_x)
		route_y.append(current_y)
		roughness.append(segment_roughness)

	for x in range(FLAT_START_END):
		heights[x] = ROAD_BASE_Y

	for segment in range(roughness.size()):
		var x0 := route_x[segment]
		var x1 := route_x[segment + 1]
		var y0 := route_y[segment]
		var y1 := route_y[segment + 1]
		for x in range(x0, x1 + 1):
			var t := float(x - x0) / float(maxi(1, x1 - x0))
			var smooth_t := t * t * (3.0 - 2.0 * t)
			var base_height := lerpf(y0, y1, smooth_t)
			var join_fade := sin(PI * t)
			var bumps := (
				sin(x * 0.029 + seed_value * 0.11) * 2.2
				+ sin(x * 0.013 + seed_value * 0.037) * 1.5
			) * roughness[segment] * join_fade
			heights[x] = base_height + bumps

	var buyer_blend_start := WORLD_WIDTH - 950
	var buyer_flat_start := WORLD_WIDTH - 520
	var buyer_start_y := heights[buyer_blend_start]
	for x in range(buyer_blend_start, buyer_flat_start):
		var t := float(x - buyer_blend_start) / float(buyer_flat_start - buyer_blend_start)
		var smooth_t := t * t * (3.0 - 2.0 * t)
		heights[x] = lerpf(buyer_start_y, ROAD_BASE_Y, smooth_t)
	for x in range(buyer_flat_start, WORLD_WIDTH):
		heights[x] = ROAD_BASE_Y

	var sale_x := WORLD_WIDTH - 100.0
	var route_length := sale_x - 70.0
	for shop_number in range(1, 4):
		_flatten_for_shop(70.0 + route_length * (float(shop_number) / 5.0))
	_flatten_for_shop(70.0 + route_length * 0.5)

	slopes[0] = 0.0
	slopes[WORLD_WIDTH - 1] = 0.0
	for x in range(1, WORLD_WIDTH - 1):
		slopes[x] = atan2(heights[x + 1] - heights[x - 1], 2.0)
	queue_redraw()


func _flatten_for_shop(shop_x: float) -> void:
	var center := clampi(int(round(shop_x)), 1, WORLD_WIDTH - 2)
	var level := heights[center]
	var flat_half_width := 145
	var blend_width := 100
	var left := maxi(1, center - flat_half_width - blend_width)
	var right := mini(WORLD_WIDTH - 2, center + flat_half_width + blend_width)
	for x in range(left, right + 1):
		var distance: int = absi(x - center)
		if distance <= flat_half_width:
			heights[x] = level
		else:
			var t := float(distance - flat_half_width) / float(blend_width)
			var smooth := t * t * (3.0 - 2.0 * t)
			heights[x] = level + (heights[x] - level) * smooth


func height_at(world_x: float) -> float:
	if heights.is_empty():
		return ROAD_BASE_Y
	var clamped_x := clampf(world_x, 0.0, WORLD_WIDTH - 1.0)
	var left := int(floor(clamped_x))
	var right := mini(WORLD_WIDTH - 1, left + 1)
	return lerpf(heights[left], heights[right], clamped_x - left)


func slope_at(world_x: float) -> float:
	if slopes.is_empty():
		return 0.0
	var clamped_x := clampf(world_x, 0.0, WORLD_WIDTH - 1.0)
	var left := int(floor(clamped_x))
	var right := mini(WORLD_WIDTH - 1, left + 1)
	return lerpf(slopes[left], slopes[right], clamped_x - left)


func _draw() -> void:
	if heights.is_empty():
		return

	_draw_distant_hills()
	var ground := PackedVector2Array()
	ground.append(Vector2(-900.0, 900.0))
	for x in range(-900, WORLD_WIDTH + 901, DRAW_STEP):
		ground.append(Vector2(x, height_at(float(x))))
	ground.append(Vector2(WORLD_WIDTH + 900.0, 900.0))
	draw_colored_polygon(ground, Color("#477a2f"))

	var road := PackedVector2Array()
	for x in range(-900, WORLD_WIDTH + 901, DRAW_STEP):
		road.append(Vector2(x, height_at(float(x)) + 3.0))
	for x in range(WORLD_WIDTH + 900, -901, -DRAW_STEP):
		road.append(Vector2(x, height_at(float(x)) + 20.0))
	draw_colored_polygon(road, Color("#719744"))

	for x in range(-900, WORLD_WIDTH + 901, 22):
		var y := height_at(float(x))
		var blade := 3.0 + float(posmod(x * 17 + world_seed, 5))
		draw_line(Vector2(x, y + 2.0), Vector2(x + 2.0, y - blade), Color("#315e27"), 1.4)


func _draw_distant_hills() -> void:
	var far_hills := PackedVector2Array([Vector2(-900.0, 620.0)])
	for x in range(-900, WORLD_WIDTH + 901, 36):
		var y := 355.0 + sin((x + world_seed * 11) * 0.0021) * 42.0
		y += sin((x - world_seed * 7) * 0.0053) * 18.0
		far_hills.append(Vector2(x, y))
	far_hills.append(Vector2(WORLD_WIDTH + 900.0, 620.0))
	draw_colored_polygon(far_hills, Color("#739855"))

	var near_hills := PackedVector2Array([Vector2(-900.0, 650.0)])
	for x in range(-900, WORLD_WIDTH + 901, 30):
		var y := 395.0 + sin((x + world_seed * 5) * 0.0034) * 31.0
		y += sin((x + 170.0) * 0.009) * 9.0
		near_hills.append(Vector2(x, y))
	near_hills.append(Vector2(WORLD_WIDTH + 900.0, 650.0))
	draw_colored_polygon(near_hills, Color("#5b8742"))
