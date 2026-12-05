class_name InteriorRoom extends Node2D

@export var size_sprite: Sprite2D
@export var spawn_point: Marker2D
@export var exit_zone: Area2D
@export var action := &"interact"

@export_group("Walls")
@export var margin_left := 2.0
@export var margin_top := 4.0
@export var margin_right := 2.0
@export var margin_bottom := 2.0

const WALL_THICKNESS := 38.0

var _player_inside: Node2D = null

func _ready() -> void:
	exit_zone.body_entered.connect(_on_body_entered)
	exit_zone.body_exited.connect(_on_body_exited)
	_build_walls()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_inside = body

func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null

func _unhandled_input(event: InputEvent) -> void:
	if _player_inside and Rooms.current_room == self and event.is_action_pressed(action):
		get_viewport().set_input_as_handled()
		Rooms.exit(_player_inside)

func world_rect() -> Rect2:
	return size_sprite.global_transform * size_sprite.get_rect()

func walkable_rect() -> Rect2:
	var r := world_rect()
	return Rect2(
		r.position + Vector2(margin_left, margin_top),
		r.size - Vector2(margin_left + margin_right, margin_top + margin_bottom))

func _build_walls() -> void:
	var inner := walkable_rect()
	var t := WALL_THICKNESS
	var rects := [
		Rect2(inner.position.x - t, inner.position.y - t, inner.size.x + 2.0 * t, t),
		Rect2(inner.position.x - t, inner.end.y, inner.size.x + 2.0 * t, t),
		Rect2(inner.position.x - t, inner.position.y, t, inner.size.y),
		Rect2(inner.end.x, inner.position.y, t, inner.size.y),
	]
	var body := StaticBody2D.new()
	add_child(body)
	for r: Rect2 in rects:
		var shape := CollisionShape2D.new()
		var rect_shape := RectangleShape2D.new()
		rect_shape.size = r.size
		shape.shape = rect_shape
		body.add_child(shape)
		shape.global_position = r.get_center()
