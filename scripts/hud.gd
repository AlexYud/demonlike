extends CanvasLayer

@onready var xp_bar: Range = %XPBar
@onready var panel: Control = %LevelUpPanel
@onready var b1: Button = %Choice1
@onready var b2: Button = %Choice2
@onready var b3: Button = %Choice3

var _player

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	b1.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	b2.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	b3.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	if panel is Control:
		panel.mouse_filter = Control.MOUSE_FILTER_STOP

func set_player(p):
	_player = p
	if not _player.xp_changed.is_connected(_on_xp_changed):
		_player.xp_changed.connect(_on_xp_changed)
	if not _player.level_up.is_connected(_on_level_up):
		_player.level_up.connect(_on_level_up)
	_on_xp_changed(_player.xp, _player.next_xp)

func _on_xp_changed(current: int, next: int) -> void:
	xp_bar.max_value = max(1, next)
	xp_bar.value = current

func _on_level_up(choices: Array) -> void:
	# Mostra painel, conecta escolhas e só então pausa
	panel.visible = true
	_wire_choice(b1, choices[0])
	_wire_choice(b2, choices[1])
	_wire_choice(b3, choices[2])
	b1.grab_focus()
	get_tree().paused = true

func _wire_choice(btn: Button, data: Dictionary) -> void:
	btn.text = data.label
	# evita conexões antigas duplicadas
	for c in btn.pressed.get_connections():
		if c.callable.get_object() == self:
			btn.pressed.disconnect(c.callable)
	# conecta de modo "one shot" (auto-desconecta após 1 clique)
	btn.pressed.connect(_on_choice_pressed.bind(data.id), Object.CONNECT_ONE_SHOT)

func _on_choice_pressed(buff_id: String) -> void:
	panel.visible = false
	get_tree().paused = false
	_player.apply_buff(buff_id)
