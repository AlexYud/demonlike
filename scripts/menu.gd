extends Control

func _ready() -> void:
	$VBoxContainer/Button.pressed.connect(func(): _select("Knight"))
	$VBoxContainer/Button2.pressed.connect(func(): _select("Rogue"))

func _select(name: String) -> void:
	Game.selected_character = name
	get_tree().change_scene_to_file("res://scenes/World.tscn")
