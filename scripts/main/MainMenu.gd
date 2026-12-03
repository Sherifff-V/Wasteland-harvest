extends Control

const GAME_SCENE := "res://scenes/main.tscn"

@onready var play_button: Button = %PlayButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	# время не должно идти, пока игрок сидит в меню
	GameClock.isPaused = true

	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	play_button.grab_focus() # Enter / пробел сразу запускают игру

func _on_play_pressed() -> void:
	GameClock.isPaused = false
	GameClock.light_modifier = null # найдёт Ambient уже в игровой сцене
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_quit_pressed() -> void:
	get_tree().quit()
