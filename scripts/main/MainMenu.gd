extends Control

const GAME_SCENE := "res://scenes/main.tscn"

# Что показывать в окне управления: [описание, action из InputMap или готовый текст]
const CONTROLS := [
	["Move", ["move_up", "move_left", "move_down", "move_right"]],
	["Use / Shoot", "LMB"],
	["Harvest / Interact", "interact"],
	["Hotbar", "1-9 / Wheel"],
]

@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var controls_button: Button = %ControlsButton
@onready var quit_button: Button = %QuitButton
@onready var controls_panel: Control = %ControlsPanel
@onready var controls_list: GridContainer = %ControlsList
@onready var back_button: Button = %BackButton

func _ready() -> void:
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_play_button_click)
		button.mouse_entered.connect(_play_button_hover)
	# время не должно идти, пока игрок сидит в меню
	GameClock.isPaused = true

	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	controls_button.pressed.connect(_open_controls)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_close_controls)
	_fill_controls()
	controls_panel.hide()
	play_button.grab_focus() # Enter / пробел сразу запускают игру
	
func _play_button_click() -> void:
	Sfx.play(Sfx.UI_CLICK)

func _play_button_hover() -> void:
	Sfx.play(Sfx.UI_HOVER)



func _unhandled_input(event: InputEvent) -> void:
	if controls_panel.visible and event.is_action_pressed("ui_cancel"):
		_close_controls()
		get_viewport().set_input_as_handled()

func _on_play_pressed() -> void:
	GameClock.isPaused = false
	GameClock.light_modifier = null
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_settings_pressed() -> void:
	pass # TODO: настройки после нулевого билда

func _on_quit_pressed() -> void:
	get_tree().quit()

# ---------- Управление ----------

func _open_controls() -> void:
	controls_panel.show()
	back_button.grab_focus()

func _close_controls() -> void:
	controls_panel.hide()
	controls_button.grab_focus()

func _fill_controls() -> void:
	for child in controls_list.get_children():
		child.queue_free()
	for row in CONTROLS:
		_add_label(row[0], Color(1, 1, 1, 0.7), HORIZONTAL_ALIGNMENT_LEFT)
		_add_label(_keys_text(row[1]), Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)

func _add_label(text: String, color: Color, align: HorizontalAlignment) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", color)
	controls_list.add_child(label)

# Клавиши берутся из InputMap, так что при смене биндов текст обновится сам
func _keys_text(entry) -> String:
	if entry is Array:
		var keys := PackedStringArray()
		for action in entry:
			keys.append(_action_key(action))
		return " ".join(keys)
	if InputMap.has_action(entry):
		return _action_key(entry)
	return entry

func _action_key(action: String) -> String:
	if not InputMap.has_action(action):
		return "?"
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var code: Key = ev.keycode
			if code == KEY_NONE:
				code = DisplayServer.keyboard_get_keycode_from_physical(ev.physical_keycode)
			return OS.get_keycode_string(code)
		if ev is InputEventMouseButton:
			return "Mouse %d" % ev.button_index
	return "?"
