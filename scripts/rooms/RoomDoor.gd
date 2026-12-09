class_name RoomDoor extends Area2D

@export var room: InteriorRoom
@export var action := &"interact"

var _player: Node2D = null
@onready var hint: Control = get_node_or_null("Hint")

func _ready() -> void:
	if hint:
		hint.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player = body
		if hint:
			hint.show()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		if hint:
			hint.hide()

func _unhandled_input(event: InputEvent) -> void:
	if _player and event.is_action_pressed(action):
		get_viewport().set_input_as_handled()
		if room != null:
			Sfx.play(Sfx.DOOR)
			Rooms.enter(room, _player)
