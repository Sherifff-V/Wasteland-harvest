class_name HungerSystem extends Node

signal hunger_changed(current_hunger: float)

@export var max_hunger: float = 100.0
@export_range(0.0, 2.0, 0.01) var passive_drain_per_day_ratio: float = 0.5

var hunger: float = 100.0

@onready var health_system: HealthSystem = get_parent().get_node_or_null("HealthSystem") as HealthSystem

func _ready() -> void:
	max_hunger = maxf(max_hunger, 0.0)
	hunger = max_hunger
	hunger_changed.emit(hunger)


func _process(delta: float) -> void:
	if GameClock.isPaused or GameClock.time_length <= 0.0:
		return
	var sleep_system := get_parent().get_node_or_null("SleepSystem") as SleepSystem
	if sleep_system != null and sleep_system.is_sleeping:
		return
	if health_system != null and health_system.isDead:
		return

	var drain_per_second: float = max_hunger * passive_drain_per_day_ratio / GameClock.time_length
	_set_hunger(hunger - drain_per_second * delta)


func satisfy_hunger(amount: float) -> void:
	if amount <= 0.0 or (health_system != null and health_system.isDead):
		return
	_set_hunger(hunger + amount)


func consume_hunger(amount: float) -> void:
	if amount <= 0.0 or (health_system != null and health_system.isDead):
		return
	_set_hunger(hunger - amount)


func _set_hunger(value: float) -> void:
	var new_hunger := clampf(value, 0.0, max_hunger)
	if new_hunger == hunger:
		return
	hunger = new_hunger
	hunger_changed.emit(hunger)
