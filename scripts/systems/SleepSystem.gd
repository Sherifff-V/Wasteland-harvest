class_name SleepSystem extends Node

@export var bed: Area2D
@export var sleep_prompt: Control
@export var sleep_fade: ColorRect
@export_range(0.1, 50.0, 0.1) var hunger_to_energy_per_second: float = 10.0
@export_range(1.0, 20.0, 1.0) var sleep_time_multiplier: float = 5.0

const eps := 0.05
const sleep_eps := 15

@onready var player: CharacterBody2D = get_parent() as CharacterBody2D
@onready var input_component: InputComponent = player.get_node("InputComponent") as InputComponent
@onready var hunger_system: HungerSystem = player.get_node("HungerSystem") as HungerSystem
@onready var energy_system: EnergySystem = player.get_node("EnergySystem") as EnergySystem
@onready var health_system: HealthSystem = player.get_node("HealthSystem") as HealthSystem
@onready var wave_system: WaveSystem = get_tree().current_scene.get_node("Systems/WaveSystem") as WaveSystem

var _near_bed := false
var is_sleeping := false
var _fade_target := 0.0
var _previous_time_scale := 1.0


func _ready() -> void:
	if bed == null:
		bed = get_tree().get_first_node_in_group("sleep_bed") as Area2D
	if bed == null or sleep_prompt == null or sleep_fade == null:
		push_error("SleepSystem: не найдены Bed (группа sleep_bed), SleepPrompt или SleepFade.")
		set_process(false)
		return

	sleep_prompt.hide()
	sleep_fade.color = Color.BLACK
	sleep_fade.modulate.a = 0.0
	sleep_fade.hide()

	bed.body_entered.connect(_on_bed_body_entered)
	bed.body_exited.connect(_on_bed_body_exited)
	input_component.interact_pressed.connect(try_sleep)
	_refresh_bed_presence.call_deferred()


func _input(_event: InputEvent) -> void:
	if is_sleeping:
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_update_fade(delta)
	if not is_sleeping:
		return

	if health_system.isDead:
		_wake_up()
		return

	var hunger_remaining: float = maxf(hunger_system.hunger, 0.0)
	var energy_missing: float = maxf(energy_system.max_energy - energy_system.energy, 0.0)
	if hunger_remaining <= eps:
		hunger_system.consume_hunger(hunger_remaining)
		_wake_up()
		return
	if energy_missing <= eps:
		energy_system.restore_energy(energy_missing)
		_wake_up()
		return

	var converted: float = minf(
		hunger_to_energy_per_second * delta,
		minf(hunger_remaining, energy_missing)
	)
	if converted > 0.0:
		hunger_system.consume_hunger(converted)
		energy_system.restore_energy(converted)

	if hunger_system.hunger <= eps:
		hunger_system.consume_hunger(hunger_system.hunger)
		_wake_up()
	elif energy_system.energy >= energy_system.max_energy - eps:
		energy_system.restore_energy(energy_system.max_energy - energy_system.energy)
		_wake_up()


func try_sleep() -> void:
	if is_sleeping:
		Messages.post("You're already sleeping", Color.ORANGE_RED, 1.0)
		return
	if health_system.isDead:
		Messages.post("You're dead", Color.ORANGE_RED, 1.0)
		return
	if not _near_bed:
		return
	if hunger_system.hunger <= 0.0:
		Messages.post("You're too hungry to sleep", Color.ORANGE_RED, 1.0)
		return
	if energy_system.energy >= (energy_system.max_energy - sleep_eps):
		Messages.post("You're not tired enough", Color.ORANGE_RED, 1.0)
		return
	if wave_system.wave_active == true:
		Messages.post("Cannot sleep while wave is active", Color.ORANGE_RED, 1.0)
		return

	is_sleeping = true
	Sfx.play(Sfx.SLEEPING)
	_previous_time_scale = GameClock.time_scale
	GameClock.time_scale = sleep_time_multiplier
	sleep_prompt.hide()
	_fade_target = 1.0
	sleep_fade.show()


func wake_for_wave() -> void:
	if not is_sleeping:
		return
	Messages.post("A monster wave has woken you up!", Color.ORANGE_RED, 1.0)
	_wake_up()


func _wake_up() -> void:
	is_sleeping = false
	GameClock.time_scale = _previous_time_scale
	_fade_target = 0.0
	if _near_bed and not health_system.isDead:
		sleep_prompt.show()


func _update_fade(delta: float) -> void:
	if not sleep_fade.visible:
		return
	sleep_fade.modulate.a = move_toward(sleep_fade.modulate.a, _fade_target, delta)
	if is_zero_approx(sleep_fade.modulate.a) and is_zero_approx(_fade_target):
		sleep_fade.hide()


func _on_bed_body_entered(body: Node2D) -> void:
	if body != player:
		return
	_near_bed = true
	if not is_sleeping and not health_system.isDead:
		sleep_prompt.show()


func _on_bed_body_exited(body: Node2D) -> void:
	if body != player:
		return
	_near_bed = false
	sleep_prompt.hide()


func _refresh_bed_presence() -> void:
	if not is_instance_valid(bed) or not is_instance_valid(player):
		return
	_near_bed = bed.get_overlapping_bodies().has(player)
	if _near_bed and not is_sleeping and not health_system.isDead:
		sleep_prompt.show()
