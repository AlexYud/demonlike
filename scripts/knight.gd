# scenes/characters/Knight.gd
extends BaseCharacter

var whirl_power: float = 1.0
var whirl_radius_mult: float = 1.0
var whirl_cd: float = 3.0
var hammer_power: float = 1.0
var hammer_count: int = 6
var hammer_cd: float = 2.2

var whirl_timer: Timer
var hammer_timer: Timer

func _ready() -> void:
	super._ready()
	character_id = "Knight"
	move_speed = 200.0
	damage = 14
	attack_cooldown = 0.7
	$AttackTimer.wait_time = attack_cooldown
	whirl_timer = Timer.new()
	whirl_timer.wait_time = whirl_cd
	whirl_timer.autostart = true
	whirl_timer.timeout.connect(_cast_whirlwind)
	add_child(whirl_timer)
	hammer_timer = Timer.new()
	hammer_timer.wait_time = hammer_cd
	hammer_timer.autostart = true
	hammer_timer.timeout.connect(_cast_hammer_nova)
	add_child(hammer_timer)

func apply_buff(id: String) -> void:
	super.apply_buff(id)
	match id:
		"k_whirlwind_power":
			whirl_power *= 1.25
		"k_whirlwind_radius":
			whirl_radius_mult *= 1.20
		"k_whirlwind_cooldown":
			whirl_cd = max(0.4, whirl_cd * 0.8)
			whirl_timer.wait_time = whirl_cd
		"k_hammer_power":
			hammer_power *= 1.25
		"k_hammer_projectiles":
			hammer_count += 2
		"k_hammer_cooldown":
			hammer_cd = max(0.35, hammer_cd * 0.8)
			hammer_timer.wait_time = hammer_cd
		_:
			pass

func _cast_whirlwind() -> void:
	var radius: float = 90.0 * whirl_radius_mult
	var duration: float = 2.0
	var tick: float = 0.15
	var ring := Line2D.new()
	ring.width = 8.0
	ring.closed = true
	var pts: Array[Vector2] = []
	for i in range(48):
		var t: float = float(i)/48.0 * TAU
		pts.append(Vector2(cos(t), sin(t)) * radius)
	ring.points = pts
	var grad := Gradient.new()
	grad.colors = [Color(1,1,1,0.0), Color(0,0.84,1,0.8), Color(0,0,1,0.0)]
	var tex := GradientTexture1D.new()
	tex.gradient = grad
	ring.texture = tex
	add_child(ring)
	var elapsed: float = 0.0
	var tick_timer := Timer.new()
	tick_timer.wait_time = tick
	tick_timer.autostart = true
	tick_timer.timeout.connect(func():
		var dmg: int = int(round(damage * 0.6 * whirl_power))
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is Node2D and global_position.distance_to(e.global_position) <= radius + 8.0:
				if e.has_method("take_damage"):
					e.take_damage(dmg)
	)
	add_child(tick_timer)
	var end_timer := Timer.new()
	end_timer.one_shot = true
	end_timer.wait_time = duration
	end_timer.timeout.connect(func():
		if is_instance_valid(ring):
			ring.queue_free()
		if is_instance_valid(tick_timer):
			tick_timer.queue_free()
	)
	add_child(end_timer)
	end_timer.start()

func _cast_hammer_nova() -> void:
	var count: int = hammer_count
	var base_angle: float = randf() * TAU
	for i in range(count):
		var a: float = base_angle + TAU * float(i) / float(count)
		var dir: Vector2 = Vector2.from_angle(a)
		var b = projectile_scene.instantiate()
		b.global_position = global_position
		b.direction = dir
		b.speed = projectile_speed * 0.8
		b.damage = int(round(damage * 1.25 * hammer_power))
		b.pierce = 3
		get_tree().current_scene.get_node("Entities").add_child(b)
