class_name Npc extends CharacterBody2D

@export var data: NpcData

@onready var sprite: Sprite2D = $Sprite2D
@onready var zone: Area2D = $InteractZone
@onready var hint: Label = $Hint

var _player: Node2D = null

func _ready() -> void:
	sprite.texture = data.texture
	hint.hide()
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player = body
		hint.show()

func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		hint.hide()

func _unhandled_input(event: InputEvent) -> void:
	if _player and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		var dialog := get_tree().get_first_node_in_group("npc_dialog")
		if dialog:
			dialog.open(self, _player)
