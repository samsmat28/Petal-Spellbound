extends CharacterBody2D

signal died

@export var move_speed: float = 48.0
@export var max_health: int = 2
@export var attack_range: float = 29.0
@export var attack_cooldown: float = 1.0

var health: int
var attack_timer: float = 0.0
var flash_timer: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	health = max_health


func _physics_process(delta: float) -> void:
	attack_timer = maxf(attack_timer - delta, 0.0)
	flash_timer = maxf(flash_timer - delta, 0.0)
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return

	var player := players[0] as Node2D
	var to_player := player.global_position - global_position
	if to_player.length() > attack_range:
		velocity = to_player.normalized() * move_speed
	else:
		velocity = Vector2.ZERO
		if attack_timer == 0.0 and player.has_method("take_damage"):
			player.call("take_damage", 1)
			attack_timer = attack_cooldown

	move_and_slide()
	queue_redraw()


func take_damage(amount: int) -> void:
	health -= amount
	flash_timer = 0.12
	if health <= 0:
		died.emit()
		queue_free()


func _draw() -> void:
	var body_color := Color("#fff0d4") if flash_timer > 0.0 else Color("#a3c77a")
	draw_set_transform(Vector2(0.0, 5.0), 0.0, Vector2(1.0, 0.75))
	draw_circle(Vector2.ZERO, 14.0, Color("#71965f"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(Vector2.ZERO, 14.0, body_color)
	draw_circle(Vector2(-5.0, -2.0), 2.0, Color("#33483c"))
	draw_circle(Vector2(5.0, -2.0), 2.0, Color("#33483c"))
	draw_circle(Vector2(0.0, -12.0), 5.0, Color("#eaa1bd"))
	draw_circle(Vector2(-9.0, -9.0), 4.0, Color("#eaa1bd"))
	draw_circle(Vector2(9.0, -9.0), 4.0, Color("#eaa1bd"))
