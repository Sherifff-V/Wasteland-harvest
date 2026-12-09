extends Control

@export_file("*.tscn") var main_menu_scene := "res://scenes/main_menu.tscn"
@export var day_label: Label
@export var restart_button: Button
@export var menu_button: Button

var fade_time := 0.4
var day_text := "YOU LASTED UNTIL DAY {day}"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_play_button_click)
		button.mouse_entered.connect(_play_button_hover)
	
	if restart_button:
		restart_button.pressed.connect(_restart)
	if menu_button:
		menu_button.pressed.connect(_to_menu)

	var player := get_tree().get_first_node_in_group("player")
	
	if player == null:
		return
		
	for child in player.get_children():
		if child is HealthSystem:
			(child as HealthSystem).died.connect(_on_player_died)
			return

func _play_button_click() -> void:
	Sfx.play(Sfx.UI_CLICK)

func _play_button_hover() -> void:
	Sfx.play(Sfx.UI_HOVER)

func _exit_tree() -> void:
	var player := get_tree().get_first_node_in_group("player")
	
	if player == null:
		return
	for child in player.get_children():
		if child is HealthSystem:
			(child as HealthSystem).died.disconnect(_on_player_died)
			return

func _on_player_died() -> void:
	if not is_inside_tree():
		return
		
	visible = true
	
	if day_label:
		day_label.text = day_text.replace("{day}", str(GameClock.day_count))
		
	modulate.a = 0.0
	
	show()
	create_tween().tween_property(self, "modulate:a", 1.0, fade_time)
	
	if restart_button:
		restart_button.grab_focus()

	get_tree().paused = true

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
	visible = false
