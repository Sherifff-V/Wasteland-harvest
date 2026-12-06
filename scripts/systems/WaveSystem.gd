class_name WaveSystem extends Node

@export var enemy_spawner: EnemySpawner
@export var sleep_system: SleepSystem

const wave_start := 16.0
const wave_end := 0.0
const mobs_count := 20
const mob_mult := 1.5
const spawn_ratio := 0.3

var wave_number := 0
var wave_active := false
var _wave_enemy_count := 0
var _spawned_enemy_count := 0
var _last_wave_day := -1


func _ready() -> void:
	if enemy_spawner == null or sleep_system == null:
		push_error("WaveSystem: assign EnemySpawner and SleepSystem in the scene.")
		set_process(false)


func _process(_delta: float) -> void:
	if GameClock.isPaused:
		return

	var hour : float = GameClock.get_hour()
	var day : int = GameClock.day_count

	if hour >= wave_start and day != _last_wave_day:
		_start_wave(day)
		Messages.post("Wave started!", Color.ORANGE_RED, 1.0)

	if not wave_active:
		return

	var elapsed_hours := hour - wave_start
	if hour < wave_end:
		elapsed_hours += 24.0
	var window_hours := 24.0 - wave_start + wave_end
	var spawn_window_hours := window_hours * spawn_ratio
	var progress := clampf(elapsed_hours / spawn_window_hours, 0.0, 1.0)
	var due_to_spawn := ceili(_wave_enemy_count * progress)

	while _spawned_enemy_count < due_to_spawn:
		if not enemy_spawner.spawn_enemy():
			break
		_spawned_enemy_count += 1

	if _spawned_enemy_count >= _wave_enemy_count and enemy_spawner.enemies_root.get_child_count() == 0:
		_end_wave()
		return

	if hour >= wave_end and hour < wave_start:
		_end_wave()


func _start_wave(day: int) -> void:
	_last_wave_day = day
	wave_number += 1
	_wave_enemy_count = ceili(
		mobs_count * pow(mob_mult, wave_number - 1)
	)
	_spawned_enemy_count = 0
	wave_active = true
	sleep_system.wake_for_wave()


func _end_wave() -> void:
	wave_active = false
	Messages.post("Wave ended!", Color.ORANGE_RED, 1.0)
