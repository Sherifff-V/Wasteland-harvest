extends Node

const UI_INVENTORY = preload("res://sfx/ui inventory.wav")
const UI_HOVER = preload("res://sfx/ui hover.wav")
const UI_CLICK = preload("res://sfx/ui click.wav")
const SLEEPING = preload("res://sfx/sleeping.wav")
const SHOOTING = preload("res://sfx/shooting.wav")
const EATING = preload("res://sfx/eating.wav")
const DOOR = preload("res://sfx/door openning.wav")
const INVALID = preload("res://sfx/invalid action.wav")
const PLANTING = [preload("res://sfx/seed planting1.wav"), preload("res://sfx/seed planting2.wav"), preload("res://sfx/seed planting3.wav"), preload("res://sfx/seed planting4.wav")]
const PLOWING = [preload("res://sfx/plowing1.wav"), preload("res://sfx/plowing2.wav"), preload("res://sfx/plowing3.wav"), preload("res://sfx/plowing4.wav")]
const PLAYER_DAMAGE = [preload("res://sfx/player damage1.wav"), preload("res://sfx/player damage2.wav"), preload("res://sfx/player damage3.wav"), preload("res://sfx/player damage4.wav")]
const ENEMY_DAMAGE = [preload("res://sfx/enemy damage1.wav"), preload("res://sfx/enemy damage2.wav"), preload("res://sfx/enemy damage3.wav"), preload("res://sfx/enemy damage4.wav")]
const ENEMY_DEATH = [preload("res://sfx/enemy death1.wav"), preload("res://sfx/enemy death2.wav"), preload("res://sfx/enemy death3.wav"), preload("res://sfx/enemy death4.wav")]

func play(sound: AudioStream) -> void:
	if sound == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = sound
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()

func play_variant(sounds: Array) -> void:
	if not sounds.is_empty():
		play(sounds[randi_range(0, sounds.size() - 1)])
