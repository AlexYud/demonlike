# autoload/Game.gd
extends Node

var selected_character: String = "Knight"

const CHARACTER_SCENES := {
	"Knight": "res://scenes/characters/Knight.tscn",
	"Rogue":  "res://scenes/characters/Rogue.tscn"
}

func get_selected_character_scene() -> PackedScene:
	return load(CHARACTER_SCENES[selected_character]) as PackedScene

const BASE_BUFFS := [
	{"id":"move_speed_10","label":"Velocidade +10%"},
	{"id":"damage_20","label":"Dano +20%"},
	{"id":"attack_speed_15","label":"Velocidade de ataque +15%"}
]

const KNIGHT_SKILL_BUFFS := [
	{"id":"k_whirlwind_power","label":"Redemoinho: poder +25%"},
	{"id":"k_whirlwind_radius","label":"Redemoinho: área +20%"},
	{"id":"k_whirlwind_cooldown","label":"Redemoinho: recarga -20%"},
	{"id":"k_hammer_power","label":"Martelo Sagrado: poder +25%"},
	{"id":"k_hammer_projectiles","label":"Martelo Sagrado: +2 projéteis"},
	{"id":"k_hammer_cooldown","label":"Martelo Sagrado: recarga -20%"}
]

const ROGUE_SKILL_BUFFS := [
	{"id":"r_boomerang_power","label":"Bumerangue: poder +25%"},
	{"id":"r_boomerang_count","label":"Bumerangue: +1 bumerangue"},
	{"id":"r_boomerang_cooldown","label":"Bumerangue: recarga -20%"},
	{"id":"r_lightning_power","label":"Raio em Cadeia: poder +25%"},
	{"id":"r_lightning_chains","label":"Raio em Cadeia: +2 alvos"},
	{"id":"r_lightning_cooldown","label":"Raio em Cadeia: recarga -20%"}
]

func draw_choices_for(player) -> Array:
	var pool: Array = BASE_BUFFS.duplicate()
	if "character_id" in player and player.character_id == "Knight":
		pool.append_array(KNIGHT_SKILL_BUFFS)
	elif "character_id" in player and player.character_id == "Rogue":
		pool.append_array(ROGUE_SKILL_BUFFS)
	pool.shuffle()
	return pool.slice(0, 3)
