class_name AnimationComponent extends Node

@export var body_sprite: AnimatedSprite2D
@export var head_sprite: AnimatedSprite2D
@export var left_hand: AnimatedSprite2D
@export var right_hand: AnimatedSprite2D

@export var start_direction := &"down"

@export var mirror_left_for_right := false

@export_group("Head offset")
@export var head_offset_down := Vector2(0, -1)
@export var head_offset_up := Vector2(0, -1)
@export var head_offset_left := Vector2(3, -1)
@export var head_offset_right := Vector2(-3, -1)

## draw order for each layer
const LAYER_ORDER := {
	&"down": [&"body", &"left_hand", &"right_hand", &"head"],
	&"up": [&"left_hand", &"right_hand", &"body", &"head"],
	&"left": [&"right_hand", &"body", &"left_hand", &"head"],
	&"right": [&"body", &"left_hand", &"right_hand", &"head"],
}

@onready var body: Node2D = get_parent()

var facing: StringName = &"down"

var _state: StringName = &"idle"
var _last := Vector2.ZERO
var _layers: Array[AnimatedSprite2D] = []
var _hands: Array[AnimatedSprite2D] = []
var _using := {}
var _applied_state: StringName = &""
var _applied_dir: StringName = &""
var _head_base := Vector2.ZERO

func _ready() -> void:
	_last = body.global_position
	facing = start_direction
	for s in [body_sprite, head_sprite, left_hand, right_hand]:
		if s:
			_layers.append(s)
	for h in [left_hand, right_hand]:
		if h:
			_hands.append(h)
			h.animation_finished.connect(_on_hand_finished.bind(h))
	if head_sprite:
		_head_base = head_sprite.position
	_apply_head_offset()
	_apply_layer_order.call_deferred()
	_refresh()

func _physics_process(_delta: float) -> void:
	var move := body.global_position - _last
	_last = body.global_position

	var moving := move.length() > 0.1
	if moving and _using.is_empty():
		_set_facing(_direction_of(move))
	_state = &"walk" if moving else &"idle"
	_refresh()


func use_item(target_pos: Vector2 = Vector2.INF) -> void:
	if target_pos.is_finite():
		var to_target := target_pos - body.global_position
		if to_target.length() > 1.0:
			_set_facing(_direction_of(to_target))
	_refresh()
	var use_anim := StringName("use_%s" % _view())
	for h in _hands:
		if h.sprite_frames and h.sprite_frames.has_animation(use_anim):
			_using[h] = true
			h.visible = true
			h.flip_h = _mirrored()
			h.sprite_frames.set_animation_loop(use_anim, false)
			h.play(use_anim)
			h.set_frame_and_progress(0, 0.0)

func _on_hand_finished(h: AnimatedSprite2D) -> void:
	if not _using.has(h) or not String(h.animation).begins_with("use_"):
		return
	_using.erase(h)
	_play(h, _state, false)
	# join the body's cycle again
	if h.visible and _frame_count(h) == _frame_count(body_sprite):
		h.set_frame_and_progress(body_sprite.frame, body_sprite.frame_progress)

func _direction_of(v: Vector2) -> StringName:
	if absf(v.x) > absf(v.y):
		return &"right" if v.x > 0.0 else &"left"
	if absf(v.y) > absf(v.x):
		return &"down" if v.y > 0.0 else &"up"
	return facing

func _mirrored() -> bool:
	return mirror_left_for_right and facing == &"right"

func _view() -> StringName:
	return &"left" if _mirrored() else facing

func _set_facing(dir: StringName) -> void:
	if dir == facing:
		return
	facing = dir
	_apply_head_offset()
	_apply_layer_order()

func _refresh() -> void:
	if _state == _applied_state and facing == _applied_dir:
		return
	var keep_frame := _state == _applied_state
	_applied_state = _state
	_applied_dir = facing
	for layer in _layers:
		if not _using.has(layer):
			_play(layer, _state, keep_frame)

func _play(layer: AnimatedSprite2D, state: StringName, keep_frame: bool) -> void:
	var frames := layer.sprite_frames
	if frames == null:
		return
	var view := _view()
	var anim := StringName("%s_%s" % [state, view])
	if not frames.has_animation(anim):
		anim = StringName("idle_%s" % view)
	layer.visible = frames.has_animation(anim)
	layer.flip_h = _mirrored()
	if not layer.visible:
		return
	if layer.animation == anim and layer.is_playing():
		return
	var old_count := _frame_count(layer)
	var f := layer.frame
	var p := layer.frame_progress
	layer.play(anim)
	if keep_frame and old_count == frames.get_frame_count(anim):
		layer.set_frame_and_progress(f, p)

func _frame_count(s: AnimatedSprite2D) -> int:
	if s == null or s.sprite_frames == null or not s.sprite_frames.has_animation(s.animation):
		return 0
	return s.sprite_frames.get_frame_count(s.animation)

func _apply_head_offset() -> void:
	if head_sprite == null:
		return
	var off := Vector2.ZERO
	match facing:
		&"down":
			off = head_offset_down
		&"up":
			off = head_offset_up
		&"left":
			off = head_offset_left
		&"right":
			off = head_offset_right
	head_sprite.position = _head_base + off

func _apply_layer_order() -> void:
	if body_sprite == null:
		return
	var parent := body_sprite.get_parent()
	var order: Array = LAYER_ORDER.get(_view(), LAYER_ORDER[&"down"])
	var base := parent.get_child_count()
	for l in _layers:
		base = mini(base, l.get_index())
	var i := 0
	for layer_name in order:
		var s := _layer_by_name(layer_name)
		if s:
			parent.move_child(s, base + i)
			i += 1

func _layer_by_name(layer_name: StringName) -> AnimatedSprite2D:
	match layer_name:
		&"body":
			return body_sprite
		&"head":
			return head_sprite
		&"left_hand":
			return left_hand
		&"right_hand":
			return right_hand
	return null
