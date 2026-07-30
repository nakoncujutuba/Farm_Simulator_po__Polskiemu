extends Control

const BACKGROUND_PATH := "res://assets/ui/dashboard/panel.png"
const NEEDLE_PATH := "res://assets/ui/dashboard/needles.png"

var vehicle_name := "Ursus C-330"
var speed_ratio := 0.0
var rpm_ratio := 0.18
var oil_temperature := 0.08
var clock := 0.0
var background: Texture2D
var needles: Texture2D

var definitions := {
	"Ursus C-330": _panel(0, 0, Rect2(54,130,542,288), [
		_g("speed",278,226,64,58,322.4,248.7,4.25),
		_g("rpm",142,226,46,47,170.4,256,3.70),
		_g("oil",449,224,46,50,477.1,255.3,2.0)]),
	"Ford 5000": _panel(0, 1, Rect2(0,115,635,350), [
		_g("rpm",80,255,80,78,132.8,278.7,4.30),
		_g("speed",363,255,80,78,416.5,278.9,4.30),
		_g("oil",510,210,50,52,539,241.3,2.10)]),
	"Ford TW-35": _panel(0, 2, Rect2(12,110,677,354), [
		_g("speed",298,238,74,70,347.8,259.5,4.30),
		_g("rpm",470,244,58,58,504.6,278.2,3.85)]),
	"John Deere 8R 410": _panel(0, 3, Rect2(140,115,452,397), [
		_g("speed",250,214,40,46,270.7,238.6,3.80),
		_g("rpm",333,210,38,50,349.6,235.1,3.80)]),
	"Lamborghini Lamborinetta": _panel(1, 0, Rect2(35,125,836,290), [
		_g("speed",265,248,76,74,314.3,270.1,4.30),
		_g("rpm",548,249,75,75,599.8,270.1,4.30),
		_g("oil",423,204,52,54,455.9,239.5,2.0),
		_g("ambient",150,257,50,52,181.6,291,0,0.4),
		_g("ambient",706,253,50,54,737.8,288.6,0,1.4)]),
	"John Deere 6120M": _panel(1, 3, Rect2(20,104,640,348), [
		_g("speed",118,260,95,78,186.6,284.4,4.35),
		_g("rpm",419,259,95,80,487.7,284.2,4.35)]),
	"Massey Ferguson 255": _panel(2, 0, Rect2(54,130,650,342), [
		_g("rpm",162,265,73,64,210.1,288.3,4.20),
		_g("speed",332,245,72,64,377.1,267.6,4.35),
		_g("oil",503,265,72,68,548.3,289.2,2.0)]),
	"Ursus C-360": _panel(2, 1, Rect2(60,128,644,345), [
		_g("speed",214,256,54,53,244.9,287.4,3.70),
		_g("rpm",338,258,76,74,387.3,283,4.30),
		_g("oil",499,255,54,54,530.4,287.4,2.0),
		_g("ambient",134,264,56,36,167.5,282,0,0.2),
		_g("ambient",594,265,58,36,616.7,283.2,0,1.2)]),
	"Zetor 25": _panel(2, 2, Rect2(55,138,630,310), [
		_g("speed",224,225,68,60,266.7,260.1,4.20),
		_g("rpm",116,236,52,50,146.6,265,3.70),
		_g("oil",448,237,52,50,480,266.9,2.0),
		_g("ambient",557,237,52,50,588.6,267,0,0.8)]),
	"Zetor 7245": _panel(2, 3, Rect2(28,130,642,360), [
		_g("speed",295,236,78,72,343.2,262.5,4.30),
		_g("rpm",173,200,52,54,204.8,233,3.80),
		_g("oil",453,199,52,54,484.8,232,2.0),
		_g("ambient",83,265,50,50,114.7,296.8,0,0.3),
		_g("ambient",546,268,52,52,577.5,300.4,0,1.1)])
}


static func _g(role: String, x: float, y: float, w: float, h: float, px: float, py: float, sweep: float, phase := 0.0) -> Dictionary:
	return {"role":role, "source":Rect2(x,y,w,h), "pivot":Vector2(px,py), "sweep":sweep, "phase":phase}


static func _panel(row: int, column: int, crop: Rect2, gauges: Array) -> Dictionary:
	return {"row":row, "column":column, "crop":crop, "gauges":gauges}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	background = load(BACKGROUND_PATH)
	needles = load(NEEDLE_PATH)
	custom_minimum_size = Vector2(350,190)


func set_vehicle(value: String) -> void:
	vehicle_name = value
	queue_redraw()


func update_state(delta: float, road_speed_ratio: float, throttle: bool, hill_load: float, slipping: bool) -> void:
	clock += delta
	var speed_target := clampf(road_speed_ratio, 0.0, 1.0) * (0.985 if slipping else 1.0)
	speed_ratio = lerpf(speed_ratio, speed_target, 1.0 - exp(-5.5 * delta))
	var rpm_target := 0.16 + road_speed_ratio * 0.56 + (0.13 if throttle else 0.0) + hill_load * 0.24
	if slipping:
		rpm_target += 0.24
	rpm_target = clampf(rpm_target, 0.14, 1.0)
	rpm_ratio = lerpf(rpm_ratio, rpm_target, 1.0 - exp(-(22.0 if slipping else 8.0) * delta))
	var heat := 0.00025 + road_speed_ratio * 0.00065 + hill_load * 0.018 + (0.004 if slipping else 0.0)
	oil_temperature = minf(1.0, oil_temperature + heat * delta)
	queue_redraw()


func reset_temperature() -> void:
	oil_temperature = 0.08


func _draw() -> void:
	if not definitions.has(vehicle_name) or background == null or needles == null:
		return
	var panel: Dictionary = definitions[vehicle_name]
	var crop: Rect2 = panel.crop
	var scale_value := minf(350.0 / crop.size.x, 190.0 / crop.size.y)
	var draw_size := crop.size * scale_value
	var panel_origin := Vector2(0.0, 190.0 - draw_size.y)
	var cell_origin := Vector2(float(panel.column) * 704.0, float(panel.row) * 512.0)
	draw_texture_rect_region(background, Rect2(panel_origin, draw_size), Rect2(cell_origin + crop.position, crop.size))
	var has_oil := false
	for gauge_value in panel.gauges:
		var gauge: Dictionary = gauge_value
		var role := String(gauge.role)
		if role == "oil":
			has_oil = true
		var ratio := 0.0
		if role == "speed":
			ratio = speed_ratio
		elif role == "rpm":
			ratio = rpm_ratio
		elif role == "oil":
			ratio = oil_temperature
		else:
			ratio = sin(clock * 4.6 + float(gauge.phase)) * deg_to_rad(2.6) / maxf(0.001, float(gauge.sweep))
		var rotation_value := ratio * float(gauge.sweep)
		var pivot: Vector2 = gauge.pivot
		var source: Rect2 = gauge.source
		var pivot_screen := panel_origin + (pivot - crop.position) * scale_value
		draw_set_transform(pivot_screen, rotation_value, Vector2.ONE)
		draw_texture_rect_region(
			needles,
			Rect2((source.position - pivot) * scale_value, source.size * scale_value),
			Rect2(cell_origin + source.position, source.size)
		)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not has_oil:
		var bar := Rect2(panel_origin.x + draw_size.x - 12.0, panel_origin.y + draw_size.y * 0.36, 7.0, draw_size.y * 0.28)
		draw_rect(bar, Color("#5c5f57"))
		var fill_height := bar.size.y * oil_temperature
		draw_rect(Rect2(bar.position + Vector2(1, bar.size.y - fill_height), Vector2(5, fill_height)), Color("#d57036"))
