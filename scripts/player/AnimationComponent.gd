class_name AnimationComponent extends Node

@export var body_sprite: AnimatedSprite2D
@export var left_hand: HandSprite
@export var right_hand: HandSprite
@export var idle_animation := &"idle"
@export var walk_animation := &"walk"

@onready var body: Node2D = get_parent()

var _hands: Array[HandSprite] = []
var _using_hands := {}
var _normal_anim: StringName = &"idle"
var _last := Vector2.ZERO

func _ready() -> void:
	_last = body.global_position
	for h in [left_hand, right_hand]:
		if h:
			_hands.append(h)
	body_sprite.play(idle_animation)
	for h in _hands:
		h.animation_finished.connect(_on_hand_finished.bind(h))
		_play_hand(h, idle_animation)

func _physics_process(_delta: float) -> void:
	var move := body.global_position - _last
	_last = body.global_position

	var anim := walk_animation if move.length() > 0.1 else idle_animation
	if not body_sprite.sprite_frames.has_animation(anim):
		anim = idle_animation
	_normal_anim = anim
	if body_sprite.animation != anim:
		body_sprite.play(anim)
		for h in _hands:
			if not _using_hands.has(h):
				_play_hand(h, anim)

	if absf(move.x) > 0.1 and _using_hands.is_empty():
		_set_facing(move.x < 0.0)

	for h in _hands:
		_sync_hand(h)

## Call this when an item is used
func use_item(target_pos: Vector2 = Vector2.INF) -> void:
	var animated: Array[HandSprite] = []
	for h in _hands:
		if h.has_use():
			animated.append(h)
	if animated.is_empty():
		return
	if target_pos.is_finite():
		_set_facing(target_pos.x < body.global_position.x)
	for h in animated:
		_using_hands[h] = true
		h.sprite_frames.set_animation_loop(h.use_animation, false)
		h.play(h.use_animation)
		h.set_frame_and_progress(0, 0.0)
		h.set_kind(HandSprite.Kind.USE)

func _on_hand_finished(h: HandSprite) -> void:
	if not _using_hands.has(h) or h.animation != h.use_animation:
		return
	_using_hands.erase(h)
	_play_hand(h, _normal_anim)
	_sync_hand(h)

func _play_hand(h: HandSprite, anim: StringName) -> void:
	var played := anim if h.sprite_frames.has_animation(anim) else idle_animation
	h.play(played)
	h.set_kind(HandSprite.Kind.WALK if played == walk_animation else HandSprite.Kind.IDLE)

func _set_facing(going_left: bool) -> void:
	body_sprite.flip_h = not going_left
	for h in _hands:
		h.flip_h = body_sprite.flip_h
		h.apply_offset()

func _sync_hand(h: HandSprite) -> void:
	if _using_hands.has(h) or h.animation != body_sprite.animation:
		return
	var same_length := h.sprite_frames.get_frame_count(h.animation) \
		== body_sprite.sprite_frames.get_frame_count(body_sprite.animation)
	if same_length and h.frame != body_sprite.frame:
		h.set_frame_and_progress(body_sprite.frame, body_sprite.frame_progress)

# TEMPORARY test: Space or Enter plays the use animation
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		use_item()
