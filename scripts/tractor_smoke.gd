extends Node2D

var particles: Array[Dictionary] = []
var emission_clock := 0.0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.seed = 330


func update_smoke(delta: float, source: Vector2, direction_right: bool, speed_kmh: float, hill_load: float, enabled: bool) -> void:
	if enabled:
		var interval := lerpf(0.46, 0.075, clampf(speed_kmh / 35.0, 0.0, 1.0))
		interval /= 1.0 + hill_load * 1.8
		emission_clock -= delta
		if emission_clock <= 0.0:
			emission_clock = interval
			particles.append({
				"p": source,
				"v": Vector2(rng.randf_range(-3.0, 3.0), rng.randf_range(-22.0, -15.0)),
				"age": 0.0,
				"life": rng.randf_range(1.3, 2.0),
				"bend": -1.0 if direction_right else 1.0,
				"size": rng.randf_range(3.5, 5.5)
			})
	for particle in particles:
		particle.age = float(particle.age) + delta
		var bend_strength := 9.0 + speed_kmh * 0.38
		var velocity: Vector2 = particle.v
		velocity.x += float(particle.bend) * bend_strength * delta
		velocity.y -= 2.5 * delta
		particle.v = velocity
		particle.p = Vector2(particle.p) + velocity * delta
	for index in range(particles.size() - 1, -1, -1):
		if float(particles[index].age) >= float(particles[index].life):
			particles.remove_at(index)
	queue_redraw()


func _draw() -> void:
	for particle in particles:
		var ratio := float(particle.age) / float(particle.life)
		var alpha := 0.50 * (1.0 - ratio)
		var radius := float(particle.size) * (1.0 + ratio * 1.7)
		draw_circle(Vector2(particle.p), radius, Color(0.25, 0.27, 0.29, alpha))
