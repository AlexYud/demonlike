# scenes/characters/Rogue.gd
extends BaseCharacter

var boomerang_power: float = 1.0
var boomerang_count: int = 1
var boomerang_cd: float = 1.6
var lightning_power: float = 1.0
var lightning_chains: int = 4
var lightning_cd: float = 2.0

var boomerang_timer: Timer
var lightning_timer: Timer

func _ready() -> void:
	super._ready()
	character_id = "Rogue"
	move_speed = 260.0
	damage = 18
	attack_cooldown = 0.45
	$AttackTimer.wait_time = attack_cooldown
	boomerang_timer = Timer.new()
	boomerang_timer.wait_time = boomerang_cd
	boomerang_timer.autostart = true
	boomerang_timer.timeout.connect(_cast_boomerang)
	add_child(boomerang_timer)
	lightning_timer = Timer.new()
	lightning_timer.wait_time = lightning_cd
	lightning_timer.autostart = true
	lightning_timer.timeout.connect(_cast_chain_lightning)
	add_child(lightning_timer)

func apply_buff(id: String) -> void:
	super.apply_buff(id)
	match id:
		"r_boomerang_power":
			boomerang_power *= 1.25
		"r_boomerang_count":
			boomerang_count += 1
		"r_boomerang_cooldown":
			boomerang_cd = max(0.25, boomerang_cd * 0.8)
			boomerang_timer.wait_time = boomerang_cd
		"r_lightning_power":
			lightning_power *= 1.25
		"r_lightning_chains":
			lightning_chains += 2
		"r_lightning_cooldown":
			lightning_cd = max(0.3, lightning_cd * 0.8)
			lightning_timer.wait_time = lightning_cd
		_:
			pass

func _cast_boomerang() -> void:
	var n: int = boomerang_count
	var base_angle: float = randf() * TAU
	for i in range(n):
		var a: float = base_angle + TAU * float(i) / float(max(1,n))
		var dir: Vector2 = Vector2.from_angle(a)
		var b = projectile_scene.instantiate()
		b.global_position = global_position
		b.direction = dir
		b.speed = projectile_speed * 0.9
		b.damage = int(round(damage * 1.2 * boomerang_power))
		b.pierce = 4
		b.is_boomerang = true
		b.return_to = self
		b.boomerang_out_time = 0.45
		get_tree().current_scene.get_node("Entities").add_child(b)

func _cast_chain_lightning() -> void:
	var enemies: Array[Node2D] = []
	for e in get_tree().get_nodes_in_group("enemies"):
		if e is Node2D:
			enemies.append(e)
	if enemies.is_empty():
		return
	enemies.sort_custom(func(a,b): return global_position.distance_to(a.global_position) < global_position.distance_to(b.global_position))
	var chain_list: Array[Node2D] = []
	var used: Dictionary = {}
	var current_pos: Vector2 = global_position
	var chains: int = min(lightning_chains, enemies.size())
	for i in range(chains):
		var target: Node2D = _nearest_not_used(enemies, used, current_pos)
		if target == null:
			break
		used[target] = true
		chain_list.append(target)
		current_pos = target.global_position
	for t in chain_list:
		if t and t.has_method("take_damage"):
			t.take_damage(int(round(damage * 1.1 * lightning_power)))
	if chain_list.size() >= 1:
		_draw_lightning(chain_list)

func _nearest_not_used(list: Array[Node2D], used: Dictionary, from_pos: Vector2) -> Node2D:
	var best: Node2D = null
	var best_d: float = INF
	for e in list:
		if used.has(e):
			continue
		var d: float = from_pos.distance_to(e.global_position)
		if d < best_d:
			best_d = d
			best = e
	return best

func _draw_lightning(chain_list: Array[Node2D]) -> void:
	var bolt := Line2D.new()
	bolt.width = 4.0
	bolt.z_index = 4094
	bolt.default_color = Color(0.7, 0.95, 1.0, 1.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	bolt.material = mat
	var pts: Array[Vector2] = []
	pts.append(global_position)
	for t in chain_list:
		var start: Vector2 = pts.back()
		var endp: Vector2 = t.global_position
		var segs: int = 10
		for i in range(1, segs):
			var k: float = float(i)/float(segs)
			var p: Vector2 = start.lerp(endp, k)
			p += Vector2(randf_range(-16.0,16.0), randf_range(-16.0,16.0))
			pts.append(p)
		pts.append(endp)
	bolt.points = pts
	get_tree().current_scene.get_node("Entities").add_child(bolt)
	var life: float = 0.4
	var tw := create_tween()
	tw.tween_property(bolt, "modulate:a", 0.0, life).from(1.0)
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = life
	timer.timeout.connect(func():
		if is_instance_valid(bolt):
			bolt.queue_free()
	)
	add_child(timer)
	timer.start()
	for t in chain_list:
		var ring := Line2D.new()
		ring.width = 3.0
		ring.closed = true
		ring.z_index = 4094
		ring.default_color = Color(0.8, 0.95, 1.0, 0.9)
		var rpts: Array[Vector2] = []
		var r: float = 22.0
		for i in range(24):
			var ang: float = TAU * float(i)/24.0
			rpts.append(Vector2(cos(ang), sin(ang)) * r)
		ring.points = rpts
		ring.global_position = t.global_position
		var rmat := CanvasItemMaterial.new()
		rmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		ring.material = rmat
		get_tree().current_scene.get_node("Entities").add_child(ring)
		var rlife: float = 0.25
		var rtw := create_tween()
		rtw.tween_property(ring, "modulate:a", 0.0, rlife).from(1.0)
		var rt := Timer.new()
		rt.one_shot = true
		rt.wait_time = rlife
		rt.timeout.connect(func():
			if is_instance_valid(ring):
				ring.queue_free()
		)
		add_child(rt)
		rt.start()
