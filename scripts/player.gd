extends CharacterBody2D

signal health_changed(current: int, maximum: int)
signal died

@export var move_speed: float = 220.0
@export var max_health: int = 5
@export var petal_count: int = 6
@export var orbit_radius: float = 54.0
@export var petal_damage: int = 1
@export var petal_hit_cooldown: float = 0.38

var health: int
var orbit_angle: float = 0.0
var invulnerability_time: float = 0.0
var petal_cooldowns: Dictionary = {}


func _ready() -> void:
	add_to_group("player")
	health = max_health
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	if health <= 0:
		return

	invulnerability_time = maxf(invulnerability_time - delta, 0.0)
	orbit_angle = wrapf(orbit_angle + delta * 2.2, 0.0, TAU)
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()
	_damage_nearby_enemies(delta)
	queue_redraw()


func take_damage(amount: int) -> void:
	if health <= 0 or invulnerability_time > 0.0:
		return

	health = maxi(health - amount, 0)
	invulnerability_time = 0.85
	health_changed.emit(health, max_health)
	if health == 0:
		died.emit()


func _damage_nearby_enemies(delta: float) -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is Node2D or not node.has_method("take_damage"):
			continue

		var enemy := node as Node2D
		var instance_id := enemy.get_instance_id()
		var cooldown := float(petal_cooldowns.get(instance_id, 0.0))
		if cooldown > 0.0:
			petal_cooldowns[instance_id] = cooldown - delta
			continue

		for index in range(petal_count):
			var angle := orbit_angle + TAU * float(index) / float(petal_count)
			var petal_position := global_position + Vector2.from_angle(angle) * orbit_radius
			if petal_position.distance_to(enemy.global_position) <= 23.0:
				enemy.call("take_damage", petal_damage)
				petal_cooldowns[instance_id] = petal_hit_cooldown
				break


func _draw() -> void:
	var petal_alpha := 0.48 if invulnerability_time > 0.0 and int(invulnerability_time * 14.0) % 2 == 0 else 1.0
	for index in range(petal_count):
		var angle := orbit_angle + TAU * float(index) / float(petal_count)
		var position := Vector2.from_angle(angle) * orbit_radius
		draw_set_transform(position, angle, Vector2(0.72, 1.2))
		draw_circle(Vector2.ZERO, 10.0, Color(1.0, 0.48, 0.65, petal_alpha))
		draw_circle(Vector2.ZERO, 4.0, Color(1.0, 0.82, 0.69, petal_alpha))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(Vector2.ZERO, 15.0, Color("#f6d58a"))
	draw_circle(Vector2(-4.5, -2.0), 1.8, Color("#284239"))
	draw_circle(Vector2(4.5, -2.0), 1.8, Color("#284239"))
	draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 32, Color("#fff1c8"), 2.0)
