class_name ShootingComponent
extends Node

@onready var player: CharacterBody2D = get_parent()
@onready var input: InputComponent = player.get_node("InputComponent")
@onready var inventory_comp: InventoryComponent = player.get_node("InventoryComponent")
@onready var energy_system = player.get_node("EnergySystem")

@export var muzzle: Marker2D

const energy_consume := 0.1

var _weapon: WeaponData = null
var _cooldown_left := 0.0
var _trigger_held := false

func _ready() -> void:
	input.left_click_pressed.connect(_on_left_click)
	inventory_comp.selected_changed.connect(_on_selection_changed)
	inventory_comp.deselect.connect(_on_deselected)

func _on_selection_changed(_index: int) -> void:
	_refresh_weapon()

func _on_deselected(_index: int) -> void:
	_weapon = null
	_trigger_held = false

func _refresh_weapon() -> void:
	_weapon = null
	_trigger_held = false
	if inventory_comp.selected_index < 0:
		return
	var slot := inventory_comp.get_selected()
	if slot != null and slot.item is WeaponData:
		_weapon = slot.item as WeaponData

func _on_left_click(world_pos: Vector2) -> void:
	if _weapon == null:
		return
	_trigger_held = true
	_try_shoot(world_pos)

func _process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_trigger_held = false
	if _weapon != null and _weapon.auto and _trigger_held:
		_try_shoot(player.get_global_mouse_position())

func _try_shoot(aim_pos: Vector2) -> void:
	if _weapon == null or _cooldown_left > 0.0:
		return

	if _weapon.is_melee:
		_melee_attack()
		_cooldown_left = _weapon.cooldown
		return

	var ammo: ItemData = ItemDatabase.create_item(_weapon.ammo_id)
	if ammo == null:
		return

	if inventory_comp.inventory.count(ammo) < 1:
		print("Нет патронов")
		_cooldown_left = 0.35
		return

	if not energy_system.consume_energy(energy_consume):
		return
	if not inventory_comp.inventory.remove(ammo, 1):
		energy_system.restore_energy(energy_consume)
		return

	print("Выстрел из ", _weapon.display_name, " | Урон: ", _weapon.damage)
	Sfx.play(Sfx.SHOOTING)

	_cooldown_left = _weapon.cooldown
	var origin := muzzle.global_position if muzzle != null else player.global_position
	var nearest_enemy: Node2D = _find_nearest_enemy(origin, 500.0)
	var dir: Vector2

	if nearest_enemy != null:
		dir = (nearest_enemy.global_position - origin).normalized()
		print("  Цель: ", nearest_enemy.name)
	else:
		dir = (aim_pos - origin).normalized()

	for i in _weapon.pellets:
		var angle := deg_to_rad(randf_range(-_weapon.spread, _weapon.spread))
		var bullet := _weapon.bullet_scene.instantiate() as Bullet
		get_tree().current_scene.add_child(bullet)
		bullet.setup(origin + dir.rotated(angle) * 8.0, dir.rotated(angle), _weapon.damage, player)

func _melee_attack() -> void:
	var origin := player.global_position
	var range := _weapon.melee_range
	var damage := _weapon.damage

	var nearest_enemy: Node2D = _find_nearest_enemy(origin, range)

	if nearest_enemy == null:
		print("Удар лопатой — промах (нет врагов в радиусе ", range, ")")
		return

	print("Удар лопатой в ", nearest_enemy.name, " | Урон: ", damage)

	var space_state := player.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var circle_shape := CircleShape2D.new()
	circle_shape.radius = range
	query.shape = circle_shape
	query.transform = Transform2D(0, origin)
	query.collision_mask = 4

	var results := space_state.intersect_shape(query, 10)

	var hit_count := 0
	for result in results:
		var collider: Node2D = result.collider
		if collider == player or collider.is_in_group("player"):
			continue
		print("Лопата попала по: ", collider.name)
		if collider.has_method("take_damage"):
			collider.take_damage(damage)
			hit_count += 1

	#if hit_count > 0:
		#_reduce_durability()

func _reduce_durability() -> void:
	if _weapon.durability <= 0:
		return

	var chance := randf()
	if chance < 0.1:
		var loss := int(_weapon.durability * 0.05)
		_weapon.durability -= loss
		print("Лопата потеряла ", loss, " прочности. Осталось: ", _weapon.durability)

		if _weapon.durability <= 0:
			print("Лопата сломалась!")
			_break_shovel()

func _break_shovel() -> void:
	var inv := inventory_comp.inventory
	var slot_index := inventory_comp.selected_index

	if slot_index >= 0:
		var slot := inv.slots[slot_index]
		if slot.item != null and slot.item.id == &"shovel":
			slot.item = null
			slot.amount = 0
			inv.slot_changed.emit(slot_index)
			print("Лопата удалена из слота ", slot_index + 1)

	_weapon = null
	_trigger_held = false

func _find_nearest_enemy(origin: Vector2, max_range: float) -> Node2D:
	var space_state := player.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var circle_shape := CircleShape2D.new()
	circle_shape.radius = max_range
	query.shape = circle_shape
	query.transform = Transform2D(0, origin)
	query.collision_mask = 4

	var results := space_state.intersect_shape(query, 10)
	var nearest: Node2D = null
	var min_dist := max_range

	for result in results:
		var collider: Node2D = result.collider
		if collider == player or collider.is_in_group("player"):
			continue
		var dist := origin.distance_to(collider.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = collider

	return nearest
