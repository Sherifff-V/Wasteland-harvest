class_name HandSprite extends AnimatedSprite2D

enum Kind { IDLE, WALK, USE }

@export var idle_offset := Vector2.ZERO
@export var walk_offset := Vector2.ZERO
@export var use_offset := Vector2.ZERO

@export var use_animation := &"use"

var base_position := Vector2.ZERO
var kind := Kind.IDLE

func _enter_tree() -> void:
	base_position = position

func set_kind(new_kind: Kind) -> void:
	kind = new_kind
	apply_offset()

func apply_offset() -> void:
	var off := idle_offset
	match kind:
		Kind.WALK:
			off = walk_offset
		Kind.USE:
			off = use_offset
	position = base_position + Vector2(-off.x if flip_h else off.x, off.y)

func has_use() -> bool:
	return use_animation != &"" and sprite_frames != null and sprite_frames.has_animation(use_animation)
