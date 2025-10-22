# scenes/World.gd
extends Node2D

@onready var entities := $Entities
@onready var spawner  := $Spawner

var player: Node2D
var hud: Node

func _ready() -> void:
	# Instancia o player escolhido
	var p_scene := Game.get_selected_character_scene()
	player = p_scene.instantiate()
	entities.add_child(player)
	player.global_position = Vector2.ZERO

	# Instancia o HUD.tscn e adiciona como CanvasLayer
	var hud_scene: PackedScene = preload("res://scenes/ui/HUD.tscn")
	hud = hud_scene.instantiate()
	add_child(hud) # CanvasLayer fica no topo automaticamente
	hud.set_player(player)

	# Spawner precisa do player
	spawner.player = player
