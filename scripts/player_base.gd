# scenes/characters/base_character.gd
extends CharacterBody2D
class_name BaseCharacter

signal xp_changed(current:int, next:int)
signal level_up(choices:Array)

@export var move_speed: float = 220.0
@export var damage: int = 10
@export var attack_cooldown: float = 0.6
@export var projectile_scene: PackedScene = preload("res://scenes/projectiles/Bullet.tscn")
@export var projectile_speed: float = 700.0

var xp: int = 0
var next_xp: int = 10
var level: int = 1
var character_id: String = ""

@onready var attack_timer: Timer = $AttackTimer

func _ready() -> void:
	add_to_group("player")
	attack_timer.wait_time = attack_cooldown
	attack_timer.timeout.connect(_auto_attack)

func _physics_process(_delta: float) -> void:
	var dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down")  - Input.get_action_strength("move_up")
	).normalized()
	velocity = dir * move_speed
	move_and_slide()

func _auto_attack() -> void:
	var enemy := _get_closest_enemy()
	if enemy == null:
		return
	var bullet = projectile_scene.instantiate()
	bullet.global_position = global_position
	bullet.look_at(enemy.global_position)
	bullet.direction = (enemy.global_position - global_position).normalized()
	bullet.speed = projectile_speed
	bullet.damage = damage
	get_tree().current_scene.get_node("Entities").add_child(bullet)

func _get_closest_enemy() -> Node2D:
	var min_d: float = INF
	var nearest: Node2D
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e is Node2D:
			continue
		var d: float = global_position.distance_to(e.global_position)
		if d < min_d:
			min_d = d
			nearest = e
	return nearest

func gain_xp(amount: int) -> void:
	xp += amount
	emit_signal("xp_changed", xp, next_xp)
	while xp >= next_xp:
		xp -= next_xp
		level += 1
		next_xp = int(ceil(next_xp * 1.4))
		emit_signal("xp_changed", xp, next_xp)
		emit_signal("level_up", Game.draw_choices_for(self))

func apply_buff(id: String) -> void:
	match id:
		"move_speed_10":
			move_speed *= 1.10
		"damage_20":
			damage = int(round(damage * 1.20))
		"attack_speed_15":
			attack_cooldown = max(0.05, attack_cooldown * 0.85)
			attack_timer.wait_time = attack_cooldown
		_:
			pass
