extends Node2D
class_name WorldScenery

const WORLD_WIDTH := 24000.0
const SILO_X := 70.0
const SALE_X := WORLD_WIDTH - 100.0
const SHOP_SCALE := 0.31 * 1.20
const SHOP_GROUND_SINK := 12.0
const STRIPCLUB_PATH := "res://assets/stripclub/outside.png"
const SHOP_PATHS: Array[String] = [
	"res://assets/shops/sklep_1.png",
	"res://assets/shops/sklep_2.png",
	"res://assets/shops/sklep_3.png"
]

var terrain
var world_seed := 330
var shop_positions: Array[float] = []
var shop_types: Array[int] = []
var stripclub_position := 0.0
var tree_data: Array[Dictionary] = []
var mushroom_data: Array[Dictionary] = []


func configure(route_terrain, seed_value: int) -> void:
	terrain = route_terrain
	world_seed = seed_value
	for child in get_children():
		if child.name.begins_with("RoadsideShop_") or child.name == "StripclubOutside":
			remove_child(child)
			child.queue_free()
	_generate_shops()
	_generate_trees()
	_generate_mushrooms()
	queue_redraw()


func _generate_shops() -> void:
	shop_positions.clear()
	shop_types = [0, 1, 2]
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 73 + 991
	for index in range(shop_types.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var held := shop_types[index]
		shop_types[index] = shop_types[swap_index]
		shop_types[swap_index] = held

	var route_length := SALE_X - SILO_X
	for position_index in range(3):
		var shop_x := SILO_X + route_length * ((position_index + 1.0) / 5.0)
		shop_positions.append(shop_x)
		_add_shop_interior(shop_x, shop_types[position_index], position_index)
		var sprite := Sprite2D.new()
		sprite.name = "RoadsideShop_%d" % (position_index + 1)
		sprite.texture = load(SHOP_PATHS[shop_types[position_index]])
		sprite.scale = Vector2.ONE * SHOP_SCALE
		sprite.position = Vector2(
			shop_x,
			terrain.height_at(shop_x) + 3.0 + SHOP_GROUND_SINK
				- sprite.texture.get_height() * SHOP_SCALE * 0.5
		)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.z_index = -2
		add_child(sprite)

	# Klub stoi dokładnie między drugim i trzecim sklepem na trasie.
	stripclub_position = (shop_positions[1] + shop_positions[2]) * 0.5
	var stripclub := Sprite2D.new()
	stripclub.name = "StripclubOutside"
	stripclub.texture = load(STRIPCLUB_PATH)
	stripclub.scale = Vector2.ONE * SHOP_SCALE
	stripclub.position = Vector2(
		stripclub_position,
		terrain.height_at(stripclub_position) + 3.0 + SHOP_GROUND_SINK
			- stripclub.texture.get_height() * SHOP_SCALE * 0.5
	)
	stripclub.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stripclub.z_index = -2
	add_child(stripclub)


func _add_shop_interior(shop_x: float, shop_type: int, position_index: int) -> void:
	# Dolne prawe okno jest przezroczyste. Wnętrze znajduje się za
	# ekspedientką, ekspedientka za elewacją, a elewacja przed nimi.
	var source_sizes := [Vector2(664,885), Vector2(664,885), Vector2(603,805)]
	var source_windows := [
		Rect2(405,596,190,130),
		Rect2(405,596,190,130),
		Rect2(376,538,166,136)
	]
	var source_size: Vector2 = source_sizes[shop_type]
	var source_window: Rect2 = source_windows[shop_type]
	var world_size := source_window.size * SHOP_SCALE
	var world_position := Vector2(
		shop_x + (source_window.position.x - source_size.x * 0.5) * SHOP_SCALE,
		terrain.height_at(shop_x) + 3.0 + SHOP_GROUND_SINK
			+ (source_window.position.y - source_size.y) * SHOP_SCALE
	)
	var interior := Polygon2D.new()
	interior.name = "RoadsideShopInterior_%d" % (position_index + 1)
	interior.position = world_position
	interior.polygon = PackedVector2Array([
		Vector2.ZERO, Vector2(world_size.x, 0),
		world_size, Vector2(0, world_size.y)
	])
	interior.color = Color("#211b16")
	interior.z_index = -4
	add_child(interior)
	for shelf_index in range(2):
		var shelf := Line2D.new()
		shelf.name = "ShopShelf_%d_%d" % [position_index + 1, shelf_index + 1]
		var shelf_y := world_position.y + world_size.y * (0.38 + shelf_index * 0.31)
		shelf.points = PackedVector2Array([
			Vector2(world_position.x + 3.0, shelf_y),
			Vector2(world_position.x + world_size.x - 3.0, shelf_y)
		])
		shelf.width = 3.0
		shelf.default_color = Color("#815738")
		shelf.z_index = -4
		add_child(shelf)


func _generate_trees() -> void:
	tree_data.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 97 + 4049
	var attempts := 0
	while tree_data.size() < 245 and attempts < 2600:
		attempts += 1
		var x := rng.randf_range(560.0, WORLD_WIDTH - 1050.0)
		if _near_shop(x, 330.0):
			continue
		var width := rng.randf_range(76.0, 138.0)
		var height := rng.randf_range(175.0, 285.0)
		var layer := rng.randi_range(0, 2)
		var shape_roll := rng.randi_range(0, 99)
		var kind := 0 if shape_roll < 25 else (1 if shape_roll < 58 else (2 if shape_roll < 69 else (3 if shape_roll < 81 else (4 if shape_roll < 90 else 5))))
		var trunk_width := maxf(5.0, width * (0.20 if kind != 0 else 0.16))
		var spacing_ok := true
		for existing in tree_data:
			var minimum_gap := trunk_width * 0.5 + float(existing.trunk_width) * 0.5 + 7.0
			if absf(x - float(existing.x)) < minimum_gap:
				spacing_ok = false
				break
		if not spacing_ok:
			continue
		tree_data.append({
			"x": x,
			"width": width,
			"height": height,
			"layer": layer,
			"kind": kind,
			"trunk_width": trunk_width,
			"tone": rng.randf_range(-0.08, 0.08)
		})


func _generate_mushrooms() -> void:
	mushroom_data.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 131 + 7331
	var attempts := 0
	while mushroom_data.size() < 90 and attempts < 450:
		attempts += 1
		var x := rng.randf_range(560.0, WORLD_WIDTH - 300.0)
		if _near_shop(x, 238.0):
			continue
		mushroom_data.append({"x": x, "size": rng.randf_range(3.0, 7.0)})


func _near_shop(x: float, radius: float) -> bool:
	for shop_x in shop_positions:
		if absf(x - shop_x) < radius:
			return true
	if stripclub_position > 0.0 and absf(x - stripclub_position) < radius:
		return true
	return false


func _draw() -> void:
	if terrain == null:
		return
	_draw_farmstead()
	_draw_grain_buyer()
	for tree in tree_data:
		if int(tree.layer) != 2:
			_draw_tree(tree)


func _draw_farmstead() -> void:
	var ground: float = terrain.height_at(0.0) - 4.0

	# Weathered concrete silo.
	draw_rect(Rect2(-225.0, ground - 202.0, 72.0, 205.0), Color("#808071"))
	for x in range(-213, -157, 14):
		draw_line(Vector2(x, ground - 185.0), Vector2(x, ground - 8.0), Color("#535349"), 1.0)
	draw_rect(Rect2(-217.0, ground - 116.0, 25.0, 47.0), Color("#904b2f"))
	draw_line(Vector2(-227.0, ground - 179.0), Vector2(-240.0, ground + 4.0), Color("#2f302b"), 4.0)

	# Farmhouse.
	draw_rect(Rect2(-105.0, ground - 91.0, 210.0, 91.0), Color("#b1a789"))
	for x in [-105.0, -57.0, -3.0, 51.0, 96.0]:
		draw_rect(Rect2(x, ground - 91.0, 7.0, 91.0), Color("#463a2b"))
	draw_rect(Rect2(-105.0, ground - 58.0, 210.0, 7.0), Color("#463a2b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-130.0, ground - 86.0), Vector2(-50.0, ground - 165.0),
		Vector2(139.0, ground - 92.0)
	]), Color("#684b39"))
	draw_rect(Rect2(-35.0, ground - 54.0, 30.0, 54.0), Color("#3c382e"))
	draw_rect(Rect2(-95.0, ground - 45.0, 29.0, 27.0), Color("#202423"))
	draw_rect(Rect2(12.0, ground - 47.0, 32.0, 30.0), Color("#202423"))

	# Timber barn and stone machinery shed.
	draw_rect(Rect2(82.0, ground - 105.0, 196.0, 105.0), Color("#523d2b"))
	for x in range(90, 278, 17):
		draw_rect(Rect2(float(x), ground - 103.0, 12.0, 103.0), Color("#684c31") if int(x / 17) % 2 == 0 else Color("#483a2d"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(56.0, ground - 101.0), Vector2(180.0, ground - 187.0),
		Vector2(306.0, ground - 111.0)
	]), Color("#302b27"))
	draw_rect(Rect2(144.0, ground - 99.0, 58.0, 99.0), Color("#1f2623"))
	draw_rect(Rect2(270.0, ground - 82.0, 168.0, 82.0), Color("#69695b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(257.0, ground - 79.0), Vector2(340.0, ground - 127.0),
		Vector2(453.0, ground - 76.0)
	]), Color("#302d28"))
	draw_rect(Rect2(288.0, ground - 52.0, 47.0, 52.0), Color("#1b1f1e"))
	draw_rect(Rect2(361.0, ground - 52.0, 49.0, 52.0), Color("#1b1f1e"))

	# Yard equipment and fence.
	draw_rect(Rect2(-151.0, ground - 28.0, 54.0, 20.0), Color("#7e341e"))
	draw_circle(Vector2(-136.0, ground - 6.0), 10.0, Color("#262722"))
	draw_circle(Vector2(-104.0, ground - 7.0), 8.0, Color("#262722"))
	for world_x in range(-272, 476, 34):
		draw_rect(Rect2(float(world_x), ground - 18.0, 4.0, 21.0), Color("#2f3427"))


func _draw_grain_buyer() -> void:
	var ground: float = terrain.height_at(SALE_X) - 4.0
	draw_rect(Rect2(SALE_X - 510.0, ground - 13.0, 690.0, 19.0), Color("#746953"))
	draw_rect(Rect2(SALE_X - 245.0, ground - 12.0, 158.0, 12.0), Color("#2b2f2c"))
	for x in range(int(SALE_X - 238.0), int(SALE_X - 90.0), 12):
		draw_line(Vector2(x, ground - 11.0), Vector2(x, ground - 2.0), Color("#767c71"), 1.0)

	var tower_x: float = SALE_X - 555.0
	draw_rect(Rect2(tower_x, ground - 244.0, 64.0, 244.0), Color("#74776d"))
	for x in range(int(tower_x + 8.0), int(tower_x + 63.0), 9):
		draw_line(Vector2(x, ground - 236.0), Vector2(x, ground - 6.0), Color("#555850"), 1.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(tower_x - 8.0, ground - 244.0), Vector2(tower_x + 32.0, ground - 273.0),
		Vector2(tower_x + 72.0, ground - 244.0)
	]), Color("#333330"))

	var hall_x: float = SALE_X - 480.0
	draw_rect(Rect2(hall_x, ground - 161.0, 275.0, 161.0), Color("#807462"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(hall_x - 11.0, ground - 159.0), Vector2(hall_x + 48.0, ground - 205.0),
		Vector2(hall_x + 93.0, ground - 163.0), Vector2(hall_x + 145.0, ground - 204.0),
		Vector2(hall_x + 192.0, ground - 162.0), Vector2(hall_x + 238.0, ground - 193.0),
		Vector2(hall_x + 287.0, ground - 157.0)
	]), Color("#3c3934"))
	for door_x in [hall_x + 31.0, hall_x + 111.0, hall_x + 206.0]:
		draw_rect(Rect2(door_x, ground - 65.0, 46.0, 65.0), Color("#252726"))

	for index in range(4):
		var silo_left: float = SALE_X - 180.0 + index * 63.0
		var silo_top: float = ground - 181.0 + (index % 2) * 13.0
		draw_rect(Rect2(silo_left, silo_top, 50.0, 125.0), Color("#938b78"))
		draw_ellipse(Vector2(silo_left + 25.0, silo_top), Vector2(25.0, 10.5), Color("#938b78"))
		for y in range(int(silo_top + 17.0), int(silo_top + 121.0), 18):
			draw_line(Vector2(silo_left + 2.0, y), Vector2(silo_left + 50.0, y), Color("#5b5449"), 1.0)
		draw_line(Vector2(silo_left + 8.0, silo_top + 122.0), Vector2(silo_left + 5.0, ground), Color("#5b5449"), 3.0)
		draw_line(Vector2(silo_left + 43.0, silo_top + 122.0), Vector2(silo_left + 47.0, ground), Color("#5b5449"), 3.0)

	draw_line(Vector2(tower_x + 49.0, ground - 224.0), Vector2(SALE_X + 54.0, ground - 182.0), Color("#303331"), 8.0)
	draw_line(Vector2(tower_x + 49.0, ground - 224.0), Vector2(SALE_X + 54.0, ground - 182.0), Color("#928b77"), 3.0)

	# Sign uses geometry here; its localized text is a separate label node.
	draw_rect(Rect2(SALE_X + 105.0, ground - 130.0, 145.0, 61.0), Color("#dacfaa"))
	draw_rect(Rect2(SALE_X + 117.0, ground - 69.0, 5.0, 69.0), Color("#41362a"))
	draw_rect(Rect2(SALE_X + 231.0, ground - 69.0, 5.0, 69.0), Color("#41362a"))


func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(25):
		var angle := TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)


func _draw_tree(tree: Dictionary) -> void:
	var x := float(tree.x)
	var width := float(tree.width)
	var height := float(tree.height)
	var ground: float = terrain.height_at(x)
	var kind := int(tree.kind)
	var layer := int(tree.layer)
	var layer_scale: float = 0.72 + layer * 0.18
	width *= layer_scale
	height *= layer_scale
	var trunk_color := Color("#5b422d")
	var leaf_color := Color("#315d2e") if kind != 3 else Color("#496b2f")

	draw_rect(Rect2(x - width * 0.09, ground - height * 0.62, width * 0.18, height * 0.62), trunk_color)
	if kind == 0:
		for level in range(4):
			var top: float = ground - height + level * height * 0.17
			var half_width: float = width * (0.23 + level * 0.10)
			draw_colored_polygon(PackedVector2Array([
				Vector2(x, top), Vector2(x - half_width, ground - height * (0.42 - level * 0.035)),
				Vector2(x + half_width, ground - height * (0.42 - level * 0.035))
			]), leaf_color)
	elif kind == 1:
		draw_circle(Vector2(x, ground - height * 0.72), width * 0.37, leaf_color)
		draw_circle(Vector2(x - width * 0.25, ground - height * 0.63), width * 0.30, leaf_color.darkened(0.06))
		draw_circle(Vector2(x + width * 0.24, ground - height * 0.62), width * 0.29, leaf_color.lightened(0.05))
	elif kind == 2:
		draw_circle(Vector2(x, ground - height * 0.72), width * 0.32, leaf_color)
		draw_line(Vector2(x, ground - height * 0.58), Vector2(x - width * 0.48, ground - height * 0.86), trunk_color, 4.0)
		draw_line(Vector2(x, ground - height * 0.64), Vector2(x + width * 0.46, ground - height * 0.88), trunk_color, 4.0)
	elif kind == 3:
		draw_circle(Vector2(x, ground - height * 0.70), width * 0.42, leaf_color)
		for branch in range(-3, 4):
			var branch_x := x + branch * width * 0.10
			draw_line(Vector2(branch_x, ground - height * 0.70), Vector2(branch_x - 4.0, ground - height * 0.38), leaf_color.darkened(0.08), 5.0)
	elif kind == 4:
		draw_line(Vector2(x, ground - height * 0.54), Vector2(x - width * 0.42, ground - height * 0.82), trunk_color, 6.0)
		draw_line(Vector2(x, ground - height * 0.68), Vector2(x + width * 0.39, ground - height * 0.92), trunk_color, 5.0)
		draw_line(Vector2(x - width * 0.18, ground - height * 0.70), Vector2(x - width * 0.33, ground - height * 0.96), trunk_color, 4.0)
	else:
		draw_circle(Vector2(x - width * 0.12, ground - height * 0.74), width * 0.35, leaf_color)
		draw_circle(Vector2(x + width * 0.20, ground - height * 0.64), width * 0.31, leaf_color.lightened(0.04))
		draw_line(Vector2(x, ground - height * 0.44), Vector2(x + width * 0.28, ground - height * 0.91), trunk_color, 7.0)
