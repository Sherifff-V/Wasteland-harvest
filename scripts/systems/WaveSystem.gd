class_name WaveSystem extends Node

@export var enemy_spawner: EnemySpawner
@export var sleep_system: SleepSystem

const WAVE_START_HOUR := 16.0
const WAVE_END_HOUR := 0.0
const INITIAL_MONSTER_COUNT := 20
const WAVE_GROWTH_MULTIPLIER := 1.5
const SPAWN_DURATION_RATIO := 0.3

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

	if hour >= WAVE_START_HOUR and day != _last_wave_day:
		_start_wave(day)
		Messages.post("Was started!", Color.ORANGE_RED, 1.0)

	if not wave_active:
		return

	var elapsed_hours := hour - WAVE_START_HOUR
	if hour < WAVE_END_HOUR:
		elapsed_hours += 24.0
	var window_hours := 24.0 - WAVE_START_HOUR + WAVE_END_HOUR
	var spawn_window_hours := window_hours * SPAWN_DURATION_RATIO
	var progress := clampf(elapsed_hours / spawn_window_hours, 0.0, 1.0)
	var due_to_spawn := ceili(_wave_enemy_count * progress)

	while _spawned_enemy_count < due_to_spawn:
		if not enemy_spawner.spawn_enemy():
			break
		_spawned_enemy_count += 1

	if _spawned_enemy_count >= _wave_enemy_count and enemy_spawner.enemies_root.get_child_count() == 0:
		_end_wave()
		return

	if hour >= WAVE_END_HOUR and hour < WAVE_START_HOUR:
		_end_wave()


func _start_wave(day: int) -> void:
	_last_wave_day = day
	wave_number += 1
	_wave_enemy_count = ceili(
		INITIAL_MONSTER_COUNT * pow(WAVE_GROWTH_MULTIPLIER, wave_number - 1)
	)
	_spawned_enemy_count = 0
	wave_active = true
	sleep_system.wake_for_wave()


func _end_wave() -> void:
	wave_active = false
	Messages.post("Wave ended!", Color.ORANGE_RED, 1.0)
