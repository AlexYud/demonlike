extends Area2D

@export var value := 1

func _ready() -> void:
	add_to_group("xp_orb")
	body_entered.connect(func(b):
		if b.is_in_group("player") and b.has_method("gain_xp"):
			b.gain_xp(value)
			queue_free()
	)
