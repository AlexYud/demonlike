extends Node

@export var enemy_scene: PackedScene = preload("res://scenes/enemies/Enemy.tscn")

@export var min_dist: float = 220.0
@export var max_dist: float = 520.0

@export var start_burst: int = 2
@export var base_spawn_rate: float = 2.0      # inimigos/seg inicial
@export var spawn_rate_per_min: float = 2.0   # + inimigos/seg por minuto
@export var max_spawn_rate: float = 20.0
@export var max_alive: int = 120               # limite simultâneos

@export var hp_growth_per_min: float = 0.5
@export var speed_growth_per_min: float = 0.05

var player: Node2D

var _elapsed: float = 0.0
var _spawn_budget: float = 0.0

func _ready() -> void:
	set_process(true)
	_spawn_budget += float(start_burst)  # burst inicial

func _process(delta: float) -> void:
	if player == null:
		return

	_elapsed += delta
	var minutes: float = _elapsed / 60.0

	# taxa atual (float) com função tipada
	var rate: float = clampf(base_spawn_rate + minutes * spawn_rate_per_min, 0.0, max_spawn_rate)
	_spawn_budget += rate * delta

	var alive: int = get_tree().get_nodes_in_group("enemies").size()
	var slots: int = maxi(0, max_alive - alive)

	while _spawn_budget >= 1.0 and slots > 0:
		_spawn_one_scaled()
		_spawn_budget -= 1.0
		slots -= 1

func _spawn_one_scaled() -> void:
	var pos: Vector2 = _pick_spawn_position()
	var enemy = enemy_scene.instantiate()
	get_parent().get_node("Entities").add_child(enemy)
	enemy.global_position = pos
	enemy.set("target", player)

	var minutes: float = _elapsed / 60.0
	# HP cresce exponencialmente pra sobreviverem mais
	enemy.hp = int(maxi(1, int(round(enemy.hp * pow(1.35, minutes) * 1.75))))
	enemy.speed *= (1.0 + minutes * speed_growth_per_min)

func _pick_spawn_position() -> Vector2:
	var angle: float = randf() * TAU
	var radius: float = randf_range(min_dist, max_dist)
	return player.global_position + Vector2.from_angle(angle) * radius
