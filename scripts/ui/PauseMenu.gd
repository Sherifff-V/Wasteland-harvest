extends Control

# Меню паузы. По стилю повторяет DeathScreen (затемнение, заголовок, кнопки).
# Esc (ui_cancel) открывает/закрывает меню. Не открывается, если игра уже
# на паузе из-за диалога NPC, затемнения комнат или экрана смерти.

@export_file("*.tscn") var main_menu_scene := "res://scenes/main_menu.tscn"
@export var day_label: Label
@export var resume_button: Button
@export var restart_button: Button
@export var menu_button: Button

var fade_time := 0.2
var day_text := "DAY: {day}"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # должно работать, пока дерево на паузе
	hide()
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_play_button_click)
		button.mouse_entered.connect(_play_button_hover)

	if resume_button:
		resume_button.pressed.connect(_resume)
	if restart_button:
		restart_button.pressed.connect(_restart)
	if menu_button:
		menu_button.pressed.connect(_to_menu)

func _play_button_click() -> void:
	Sfx.play(Sfx.UI_CLICK)

func _play_button_hover() -> void:
	Sfx.play(Sfx.UI_HOVER)

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return

	if visible:
		_resume()
		get_viewport().set_input_as_handled()
		return

	# Любая другая пауза (диалог, смена комнаты, смерть) имеет приоритет
	if get_tree().paused or _dialog_open():
		return

	_open()
	get_viewport().set_input_as_handled()

func _dialog_open() -> bool:
	var dialog := get_parent().get_node_or_null("NpcDialog") as Control
	return dialog != null and dialog.visible

func _open() -> void:
	if day_label:
		day_label.text = day_text.replace("{day}", str(GameClock.day_count))

	modulate.a = 0.0
	show()
	create_tween().tween_property(self, "modulate:a", 1.0, fade_time)

	if resume_button:
		resume_button.grab_focus()

	get_tree().paused = true

func _resume() -> void:
	hide()
	get_tree().paused = false

func _restart() -> void:
	_reset()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _to_menu() -> void:
	_reset()
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene)

func _reset() -> void:
	GameClock.day_count = 1
	GameClock.global_time = 0.25
	hide()
