# scenes/projectiles/Bullet.gd
extends Area2D

@export var speed: float = 700.0
@export var damage: int = 10
@export var pierce: int = 0
@export var is_boomerang: bool = false
@export var boomerang_out_time: float = 0.35
@export var boomerang_back_speed_mult: float = 1.1
var direction: Vector2 = Vector2.RIGHT
var return_to: Node2D
var _elapsed: float = 0.0
var _returning: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	$Life.timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	_elapsed += delta
	if is_boomerang and not _returning and _elapsed >= boomerang_out_time:
		_returning = true
	if _returning and return_to:
		var to: Vector2 = (return_to.global_position - global_position)
		if to.length() > 1.0:
			direction = to.normalized()
		else:
			call_deferred("queue_free")
	var v: float = speed * (boomerang_back_speed_mult if _returning else 1.0)
	global_position += direction * v * delta

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		if pierce > 0:
			pierce -= 1
		else:
			call_deferred("queue_free")
