class_name AnimationComponent extends Node

@export var body_sprite: AnimatedSprite2D
@export var hands_sprite: AnimatedSprite2D
@export var idle_animation := &"idle"
@export var walk_animation := &"walk"
@export var hands_offset := Vector2(10, -8)

@onready var body: Node2D = get_parent()

var _last := Vector2.ZERO
var _hands_base := Vector2.ZERO

func _ready() -> void:
	_last = body.global_position
	if hands_sprite:
		hands_sprite.offset = hands_offset
		_hands_base = hands_sprite.position
	_play(idle_animation)

func _physics_process(_delta: float) -> void:
	var move := body.global_position - _last
	_last = body.global_position

	var anim := walk_animation if move.length() > 0.1 else idle_animation
	if not body_sprite.sprite_frames.has_animation(anim):
		anim = idle_animation
	if body_sprite.animation != anim:
		_play(anim)

	if absf(move.x) > 0.1:
		var going_left := move.x < 0.0
		_set_flip(not going_left)

	_sync_hands()

func _play(anim: StringName) -> void:
	body_sprite.play(anim)
	if hands_sprite:
		hands_sprite.play(anim if hands_sprite.sprite_frames.has_animation(anim) else idle_animation)

func _set_flip(flip: bool) -> void:
	body_sprite.flip_h = flip
	if hands_sprite:
		hands_sprite.offset = Vector2.ZERO
		hands_sprite.flip_h = flip
		var off_x := -hands_offset.x if flip else hands_offset.x
		hands_sprite.position = _hands_base + Vector2(off_x, hands_offset.y)

func _sync_hands() -> void:
	if hands_sprite == null or hands_sprite.animation != body_sprite.animation:
		return
	var frames := body_sprite.sprite_frames.get_frame_count(body_sprite.animation)
	if frames == hands_sprite.sprite_frames.get_frame_count(hands_sprite.animation) \
			and hands_sprite.frame != body_sprite.frame:
		hands_sprite.set_frame_and_progress(body_sprite.frame, body_sprite.frame_progress)
