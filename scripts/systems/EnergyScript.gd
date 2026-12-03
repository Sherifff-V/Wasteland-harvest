class_name EnergySystem extends Node

signal energy_changed(current_energy: float)

@export var max_energy: float = 100.0
@export_range(0.0, 2.0, 0.01) var passive_drain_per_day_ratio: float = 0.3
var pdpdr_base : float = 0.3

var energy: float = 100.0

@onready var health_system: HealthSystem = get_parent().get_node_or_null("HealthSystem") as HealthSystem
@onready var hunger_system: HungerSystem = get_parent().get_node_or_null("HungerSystem") as HungerSystem

func _ready() -> void:
	max_energy = maxf(max_energy, 0.0)
	energy = max_energy
	energy_changed.emit(energy)


func _process(delta: float) -> void:
	if GameClock.isPaused or GameClock.time_length <= 0.0:
		return
	var sleep_system := get_parent().get_node_or_null("SleepSystem") as SleepSystem
	if sleep_system != null and sleep_system.is_sleeping:
		return
	if health_system != null and health_system.isDead:
		return
	if hunger_system == null or hunger_system.hunger > 0.0:
		return

	var drain_per_second: float = max_energy * passive_drain_per_day_ratio / GameClock.time_length
	_set_energy(energy - drain_per_second * delta)


func consume_energy(amount: float) -> bool:
	if amount <= 0.0 or amount > energy:
		return false
	if health_system != null and health_system.isDead:
		return false
	_set_energy(energy - amount)
	return true


func restore_energy(amount: float) -> void:
	if amount <= 0.0 or (health_system != null and health_system.isDead):
		return
	_set_energy(energy + amount)


func change_passive_drain(additional_daily_ratio: float) -> void:
	passive_drain_per_day_ratio += additional_daily_ratio
	
func set_passive_drain_to_default() -> void:
	passive_drain_per_day_ratio = pdpdr_base


func _set_energy(value: float) -> void:
	var new_energy := clampf(value, 0.0, max_energy)
	if new_energy == energy:
		return
	energy = new_energy
	energy_changed.emit(energy)
	if energy <= 0.0 and health_system != null:
		health_system.take_damage(health_system.maxhp)
