extends Node

signal entered(room: InteriorRoom)
signal exited

var current_room: InteriorRoom = null
var in_room: bool:
	get:
		return current_room != null

var _return_position := Vector2.ZERO
var _saved_limits := [0, 0, 0, 0]
var _busy := false
var _fade: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # the fade must run while the game is paused
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	layer.add_child(_fade)

func enter(room: InteriorRoom, player: Node2D) -> void:
	if _busy or current_room != null or room == null:
		return
	_busy = true
	get_tree().paused = true
	await _fade_to(1.0)
	_return_position = player.global_position
	current_room = room
	player.global_position = room.spawn_point.global_position
	_apply_camera(room)
	entered.emit(room)
	await _fade_to(0.0)
	get_tree().paused = false
	_busy = false

func exit(player: Node2D) -> void:
	if _busy or current_room == null:
		return
	_busy = true
	get_tree().paused = true
	await _fade_to(1.0)
	current_room = null
	player.global_position = _return_position
	_restore_camera()
	exited.emit()
	await _fade_to(0.0)
	get_tree().paused = false
	_busy = false

func _fade_to(alpha: float) -> void:
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", alpha, 0.25)
	await t.finished

func _apply_camera(room: InteriorRoom) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	_saved_limits = [cam.limit_left, cam.limit_top, cam.limit_right, cam.limit_bottom]
	var view := get_viewport().get_visible_rect().size / cam.zoom
	var r := room.world_rect()
	var extra := (view - r.size).max(Vector2.ZERO) / 2.0
	r = r.grow_individual(extra.x, extra.y, extra.x, extra.y)
	cam.limit_left = int(r.position.x)
	cam.limit_top = int(r.position.y)
	cam.limit_right = int(r.end.x)
	cam.limit_bottom = int(r.end.y)
	cam.reset_smoothing()

func _restore_camera() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	cam.limit_left = _saved_limits[0]
	cam.limit_top = _saved_limits[1]
	cam.limit_right = _saved_limits[2]
	cam.limit_bottom = _saved_limits[3]
	cam.reset_smoothing()
