extends Node2D
class_name ForegroundScenery

var terrain
var scenery


func configure(route_terrain, world_scenery) -> void:
	terrain = route_terrain
	scenery = world_scenery
	queue_redraw()


func refresh() -> void:
	queue_redraw()


func _draw() -> void:
	if terrain == null or scenery == null:
		return
	for tree in scenery.tree_data:
		if int(tree.layer) == 2:
			_draw_tree(tree)
	for mushroom in scenery.mushroom_data:
		_draw_mushroom(mushroom)
	_draw_greenery()


func _draw_mushroom(data: Dictionary) -> void:
	var x := float(data.x)
	var size := float(data.size)
	var y: float = terrain.height_at(x)
	draw_rect(Rect2(x - 1.0, y - size, 2.0, size), Color("#f1e9db"))
	draw_ellipse(Vector2(x, y - size - size * 0.24), Vector2(size * 0.52, size * 0.28), Color("#d92f24"))
	draw_circle(Vector2(x - size * 0.20, y - size - size * 0.30), 0.7, Color.WHITE)
	draw_circle(Vector2(x + size * 0.20, y - size - size * 0.18), 0.6, Color.WHITE)


func _draw_tree(tree: Dictionary) -> void:
	var x := float(tree.x)
	var width := float(tree.width) * 1.08
	var height := float(tree.height) * 1.08
	var ground: float = terrain.height_at(x)
	var kind := int(tree.kind)
	var trunk_color := Color("#5b422d")
	var leaf_color := Color("#315d2e") if kind != 3 else Color("#496b2f")
	draw_rect(Rect2(x - width * 0.09, ground - height * 0.62, width * 0.18, height * 0.62), trunk_color)
	if kind == 0:
		for level in range(4):
			var top: float = ground - height + level * height * 0.17
			var half_width: float = width * (0.23 + level * 0.10)
			draw_colored_polygon(PackedVector2Array([
				Vector2(x, top),
				Vector2(x - half_width, ground - height * (0.42 - level * 0.035)),
				Vector2(x + half_width, ground - height * (0.42 - level * 0.035))
			]), leaf_color.darkened(float(level) * 0.025))
	elif kind == 1:
		draw_ellipse(Vector2(x, ground - height * 0.72), Vector2(width * 0.52, height * 0.23), leaf_color.darkened(0.10))
		draw_ellipse(Vector2(x - width * 0.18, ground - height * 0.77), Vector2(width * 0.37, height * 0.19), leaf_color)
		draw_ellipse(Vector2(x + width * 0.22, ground - height * 0.69), Vector2(width * 0.35, height * 0.18), leaf_color.lightened(0.05))
	elif kind == 2:
		draw_line(Vector2(x, ground - height * 0.47), Vector2(x, ground - height * 0.92), trunk_color, 5.0)
		draw_line(Vector2(x, ground - height * 0.66), Vector2(x - width * 0.52, ground - height * 0.82), trunk_color, 5.0)
		draw_line(Vector2(x, ground - height * 0.72), Vector2(x + width * 0.48, ground - height * 0.88), trunk_color, 5.0)
	elif kind == 3:
		draw_ellipse(Vector2(x, ground - height * 0.73), Vector2(width * 0.70, height * 0.17), leaf_color.darkened(0.10))
		draw_ellipse(Vector2(x, ground - height * 0.80), Vector2(width * 0.52, height * 0.14), leaf_color)
		for branch in range(-4, 5):
			var branch_x := x + branch * width * 0.11
			draw_line(Vector2(branch_x, ground - height * 0.72), Vector2(branch_x - 3.0, ground - height * (0.38 - 0.02 * abs(branch))), leaf_color.darkened(0.08), 3.0)
	elif kind == 4:
		draw_line(Vector2(x, ground - height * 0.54), Vector2(x - width * 0.42, ground - height * 0.82), trunk_color, 6.0)
		draw_line(Vector2(x, ground - height * 0.68), Vector2(x + width * 0.39, ground - height * 0.92), trunk_color, 5.0)
		draw_line(Vector2(x - width * 0.18, ground - height * 0.70), Vector2(x - width * 0.33, ground - height * 0.96), trunk_color, 4.0)
	else:
		draw_ellipse(Vector2(x - width * 0.12, ground - height * 0.74), Vector2(width * 0.47, height * 0.21), leaf_color.darkened(0.06))
		draw_ellipse(Vector2(x + width * 0.20, ground - height * 0.64), Vector2(width * 0.42, height * 0.19), leaf_color.lightened(0.04))
		draw_line(Vector2(x, ground - height * 0.44), Vector2(x + width * 0.28, ground - height * 0.91), trunk_color, 7.0)


func _draw_greenery() -> void:
	# Ciemniejsza, pełna krawędź maskuje łączenie opon i proceduralnej ziemi,
	# dokładnie jak końcowa warstwa zieleni w wersji Windows.
	for x in range(-900, 24901, 10):
		var y: float = terrain.height_at(float(x))
		var height := 5.0 + float(posmod(x * 13 + terrain.world_seed, 8))
		draw_line(Vector2(x, y + 3.0), Vector2(x - 2.0, y - height), Color("#315e27"), 2.0)
		draw_line(Vector2(x + 3.0, y + 3.0), Vector2(x + 5.0, y - height * 0.68), Color("#447832"), 1.3)


func draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(17):
		var angle := TAU * float(index) / 16.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)
