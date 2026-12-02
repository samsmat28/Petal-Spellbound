extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")

@onready var player: CharacterBody2D = $Player
@onready var health_label: Label = $HUD/Health
@onready var score_label: Label = $HUD/Score
@onready var hint_label: Label = $HUD/Hint
@onready var game_over_label: Label = $HUD/GameOver

var wave: int = 1
var petals_collected: int = 0
var enemies_alive: int = 0
var game_over: bool = false


func _ready() -> void:
	randomize()
	player.connect("health_changed", Callable(self, "_on_player_health_changed"))
	player.connect("died", Callable(self, "_on_player_died"))
	_on_player_health_changed(int(player.get("health")), int(player.get("max_health")))
	_spawn_wave(5)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(960.0, 540.0)), Color("#17352f"))

	for x in range(24, 960, 48):
		for y in range(24, 540, 48):
			draw_circle(Vector2(x, y), 1.5, Color(0.76, 0.88, 0.69, 0.13))

	for index in range(14):
		var x := fposmod(float(index) * 157.0 + 43.0, 960.0)
		var y := fposmod(float(index) * 97.0 + 71.0, 540.0)
		draw_circle(Vector2(x, y), 3.0, Color(0.98, 0.79, 0.51, 0.22))


func _unhandled_input(event: InputEvent) -> void:
	if game_over and event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _spawn_wave(count: int) -> void:
	enemies_alive = count
	for index in range(count):
		var enemy := ENEMY_SCENE.instantiate() as Node2D
		enemy.connect("died", Callable(self, "_on_enemy_died"))
		enemy.global_position = _random_spawn_position()
		add_child(enemy)
	_update_score()


func _random_spawn_position() -> Vector2:
	var angle := randf_range(0.0, TAU)
	var distance := randf_range(280.0, 390.0)
	var spawn_position := player.global_position + Vector2.from_angle(angle) * distance
	return Vector2(
		clampf(spawn_position.x, 28.0, 932.0),
		clampf(spawn_position.y, 28.0, 512.0)
	)


func _on_player_health_changed(current: int, maximum: int) -> void:
	var hearts := ""
	for index in range(maximum):
		hearts += "♥ " if index < current else "♡ "
	health_label.text = "HEARTS  " + hearts.strip_edges()


func _on_player_died() -> void:
	game_over = true
	hint_label.visible = false
	game_over_label.visible = true


func _on_enemy_died() -> void:
	petals_collected += 1
	enemies_alive -= 1
	_update_score()
	if enemies_alive == 0 and not game_over:
		wave += 1
		_spawn_wave(mini(3 + wave, 8))


func _update_score() -> void:
	score_label.text = "WAVE %d   •   PETALS %d" % [wave, petals_collected]
