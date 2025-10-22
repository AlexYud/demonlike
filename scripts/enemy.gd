# scenes/enemies/Enemy.gd
extends CharacterBody2D

@export var speed := 40.0
@export var hp := 20
@export var xp_drop := 3
var target: Node2D

const XP_ORB_SCENE := preload("res://scenes/pickups/XPOrb.tscn")

func _ready() -> void:
	add_to_group("enemies")

func _physics_process(_delta: float) -> void:
	if target:
		var dir := (target.global_position - global_position).normalized()
		velocity = dir * speed
		move_and_slide()

func take_damage(dmg: int) -> void:
	hp -= dmg
	if hp <= 0:
		_die()

func _die() -> void:
	var pos := global_position
	var value := xp_drop
	# adia alterações de física/criação de Area2D
	call_deferred("_spawn_xp_deferred", pos, value)
	call_deferred("queue_free")

func _spawn_xp_deferred(pos: Vector2, value: int) -> void:
	var orb := XP_ORB_SCENE.instantiate()
	orb.value = value
	var entities := get_tree().current_scene.get_node("Entities")
	entities.add_child(orb)
	orb.global_position = pos
