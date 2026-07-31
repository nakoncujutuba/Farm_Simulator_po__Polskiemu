extends Node2D
class_name TreeWind

var game
var terrain
var scenery
var foreground := false
var wind_phase := 0.0
var redraw_clock := 0.0


func configure(game_node, route_terrain, world_scenery, foreground_layer: bool) -> void:
	game = game_node
	terrain = route_terrain
	scenery = world_scenery
	foreground = foreground_layer


func _process(delta: float) -> void:
	wind_phase += delta
	redraw_clock += delta
	# Lekki wiatr nie potrzebuje odświeżania 60 razy na sekundę. Dziesięć
	# klatek animacji wystarcza, a nie obciąża wersji webowej.
	var redraw_interval := 0.20 if game != null and game.mobile_web_mode else 0.10
	if redraw_clock >= redraw_interval:
		redraw_clock = fmod(redraw_clock, redraw_interval)
		queue_redraw()


func _draw() -> void:
	if game == null or terrain == null or scenery == null or game.camera == null:
		return
	var visible_half_width := 760.0 / maxf(0.1, game.camera.zoom.x)
	var left_edge: float = game.camera.position.x - visible_half_width
	var right_edge: float = game.camera.position.x + visible_half_width
	for tree in scenery.tree_data:
		var is_foreground := int(tree.layer) == 2
		if is_foreground != foreground:
			continue
		var x := float(tree.x)
		if x < left_edge or x > right_edge:
			continue
		_draw_moving_leaves(tree)


func _draw_moving_leaves(tree: Dictionary) -> void:
	var x := float(tree.x)
	var width := float(tree.width)
	var height := float(tree.height)
	var layer := int(tree.layer)
	var layer_scale := 1.08 if foreground else 0.72 + layer * 0.18
	width *= layer_scale
	height *= layer_scale
	var ground: float = terrain.height_at(x)
	var kind := int(tree.kind)
	var sway := sin(wind_phase * 1.15 + x * 0.017) * (2.0 + width * 0.025)
	var leaf_color := Color("#315d2e") if kind != 3 else Color("#496b2f")

	if kind == 0:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x + sway, ground - height),
			Vector2(x - width * 0.18, ground - height * 0.69),
			Vector2(x + width * 0.18, ground - height * 0.69)
		]), leaf_color.lightened(0.025))
	elif kind in [1, 2]:
		draw_circle(
			Vector2(x + sway, ground - height * 0.75),
			width * 0.15, leaf_color.lightened(0.035)
		)
		draw_circle(
			Vector2(x + width * 0.20 + sway * 0.82, ground - height * 0.67),
			width * 0.10, leaf_color
		)
	elif kind == 3:
		for branch in range(-2, 3):
			var branch_x := x + branch * width * 0.12
			draw_line(
				Vector2(branch_x, ground - height * 0.68),
				Vector2(branch_x + sway, ground - height * 0.84),
				leaf_color.lightened(0.025), 3.0
			)
	elif kind == 4:
		draw_line(
			Vector2(x, ground - height * 0.64),
			Vector2(x + width * 0.35 + sway, ground - height * 0.93),
			Color("#5b422d"), 4.0
		)
	else:
		draw_circle(
			Vector2(x + width * 0.18 + sway, ground - height * 0.70),
			width * 0.13, leaf_color.lightened(0.04)
		)
